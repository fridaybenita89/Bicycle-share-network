;; Bike Share Manager Contract
;; Track bike availability, manage station inventory, process rentals, coordinate maintenance, and optimize bike distribution

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-bike-unavailable (err u105))
(define-constant err-station-full (err u106))
(define-constant err-insufficient-funds (err u107))
(define-constant err-rental-not-active (err u108))
(define-constant err-member-expired (err u109))
(define-constant err-invalid-params (err u110))

;; Bike status codes
(define-constant status-available u1)
(define-constant status-in-use u2)
(define-constant status-maintenance u3)
(define-constant status-retired u4)

;; Station status codes
(define-constant station-operational u1)
(define-constant station-maintenance u2)
(define-constant station-full u3)
(define-constant station-empty u4)

;; Membership tiers
(define-constant tier-daily u1)
(define-constant tier-monthly u2)
(define-constant tier-annual u3)

;; Pricing constants (in micro-STX)
(define-constant base-rate u10000) ;; 0.01 STX per minute
(define-constant deposit-amount u1000000) ;; 1 STX deposit
(define-constant maintenance-threshold u5000) ;; Maintenance after 5000 minutes

;; Data Variables
(define-data-var total-bikes uint u0)
(define-data-var total-stations uint u0)
(define-data-var total-members uint u0)
(define-data-var total-rentals uint u0)
(define-data-var network-revenue uint u0)

;; Data Maps

;; Bike information
(define-map bikes
  { bike-id: uint }
  {
    status: uint,
    station-id: uint,
    total-usage: uint,
    last-maintenance: uint,
    added-at: uint
  }
)

;; Station information
(define-map stations
  { station-id: uint }
  {
    name: (string-ascii 50),
    capacity: uint,
    current-bikes: uint,
    status: uint,
    location: (string-ascii 100),
    operator: principal
  }
)

;; Member information
(define-map members
  { member: principal }
  {
    tier: uint,
    expiration: uint,
    total-rides: uint,
    credits: uint,
    joined-at: uint
  }
)

;; Active rentals
(define-map rentals
  { rental-id: uint }
  {
    bike-id: uint,
    member: principal,
    start-station: uint,
    start-time: uint,
    deposit-held: uint,
    is-active: bool
  }
)

;; Maintenance records
(define-map maintenance-logs
  { bike-id: uint, log-id: uint }
  {
    scheduled-at: uint,
    completed-at: uint,
    technician: principal,
    cost: uint,
    notes: (string-ascii 200)
  }
)

;; Station bike tracking
(define-map station-bikes
  { station-id: uint, bike-id: uint }
  { present: bool }
)

;; Read-only functions

(define-read-only (get-bike-info (bike-id uint))
  (map-get? bikes { bike-id: bike-id })
)

(define-read-only (get-station-info (station-id uint))
  (map-get? stations { station-id: station-id })
)

(define-read-only (get-member-info (member principal))
  (map-get? members { member: member })
)

(define-read-only (get-rental-info (rental-id uint))
  (map-get? rentals { rental-id: rental-id })
)

(define-read-only (is-bike-at-station (station-id uint) (bike-id uint))
  (default-to false (get present (map-get? station-bikes { station-id: station-id, bike-id: bike-id })))
)

(define-read-only (get-network-stats)
  {
    total-bikes: (var-get total-bikes),
    total-stations: (var-get total-stations),
    total-members: (var-get total-members),
    total-rentals: (var-get total-rentals),
    network-revenue: (var-get network-revenue)
  }
)

(define-read-only (calculate-rental-cost (duration uint) (is-member bool))
  (let
    (
      (base-cost (* duration base-rate))
      (discount (if is-member u20 u0)) ;; 20% member discount
    )
    (- base-cost (/ (* base-cost discount) u100))
  )
)

(define-read-only (needs-maintenance (bike-id uint))
  (match (map-get? bikes { bike-id: bike-id })
    bike (>= (get total-usage bike) maintenance-threshold)
    false
  )
)

;; Public functions

;; Register a new station
(define-public (register-station (name (string-ascii 50)) (capacity uint) (location (string-ascii 100)))
  (let
    (
      (station-id (+ (var-get total-stations) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> capacity u0) err-invalid-params)
    
    (map-set stations
      { station-id: station-id }
      {
        name: name,
        capacity: capacity,
        current-bikes: u0,
        status: station-operational,
        location: location,
        operator: tx-sender
      }
    )
    (var-set total-stations station-id)
    (ok station-id)
  )
)

;; Add a new bike to the network
(define-public (add-bike (station-id uint))
  (let
    (
      (bike-id (+ (var-get total-bikes) u1))
      (station (unwrap! (map-get? stations { station-id: station-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (< (get current-bikes station) (get capacity station)) err-station-full)
    
    (map-set bikes
      { bike-id: bike-id }
      {
        status: status-available,
        station-id: station-id,
        total-usage: u0,
        last-maintenance: block-height,
        added-at: block-height
      }
    )
    
    (map-set station-bikes
      { station-id: station-id, bike-id: bike-id }
      { present: true }
    )
    
    (map-set stations
      { station-id: station-id }
      (merge station { current-bikes: (+ (get current-bikes station) u1) })
    )
    
    (var-set total-bikes bike-id)
    (ok bike-id)
  )
)

;; Register a new member
(define-public (register-member (tier uint) (duration uint))
  (let
    (
      (expiration (+ block-height duration))
    )
    (asserts! (is-none (map-get? members { member: tx-sender })) err-already-exists)
    (asserts! (or (is-eq tier tier-daily) (or (is-eq tier tier-monthly) (is-eq tier tier-annual))) err-invalid-params)
    
    (map-set members
      { member: tx-sender }
      {
        tier: tier,
        expiration: expiration,
        total-rides: u0,
        credits: u0,
        joined-at: block-height
      }
    )
    (var-set total-members (+ (var-get total-members) u1))
    (ok true)
  )
)

;; Start a bike rental
(define-public (start-rental (bike-id uint))
  (let
    (
      (bike (unwrap! (map-get? bikes { bike-id: bike-id }) err-not-found))
      (member-data (map-get? members { member: tx-sender }))
      (rental-id (+ (var-get total-rentals) u1))
    )
    (asserts! (is-eq (get status bike) status-available) err-bike-unavailable)
    
    ;; Check membership if exists
    (match member-data
      member-info (asserts! (>= (get expiration member-info) block-height) err-member-expired)
      true
    )
    
    ;; Hold deposit
    (try! (stx-transfer? deposit-amount tx-sender (as-contract tx-sender)))
    
    ;; Update bike status
    (map-set bikes
      { bike-id: bike-id }
      (merge bike { status: status-in-use })
    )
    
    ;; Create rental record
    (map-set rentals
      { rental-id: rental-id }
      {
        bike-id: bike-id,
        member: tx-sender,
        start-station: (get station-id bike),
        start-time: block-height,
        deposit-held: deposit-amount,
        is-active: true
      }
    )
    
    (var-set total-rentals rental-id)
    (ok rental-id)
  )
)

;; End a bike rental
(define-public (end-rental (rental-id uint) (end-station uint))
  (let
    (
      (rental (unwrap! (map-get? rentals { rental-id: rental-id }) err-not-found))
      (bike (unwrap! (map-get? bikes { bike-id: (get bike-id rental) }) err-not-found))
      (station (unwrap! (map-get? stations { station-id: end-station }) err-not-found))
      (duration (- block-height (get start-time rental)))
      (member-data (map-get? members { member: (get member rental) }))
      (is-member (is-some member-data))
      (rental-cost (calculate-rental-cost duration is-member))
    )
    (asserts! (is-eq tx-sender (get member rental)) err-unauthorized)
    (asserts! (get is-active rental) err-rental-not-active)
    (asserts! (< (get current-bikes station) (get capacity station)) err-station-full)
    (asserts! (>= (get deposit-held rental) rental-cost) err-insufficient-funds)
    
    ;; Process payment
    (try! (as-contract (stx-transfer? rental-cost tx-sender contract-owner)))
    (try! (as-contract (stx-transfer? (- (get deposit-held rental) rental-cost) tx-sender (get member rental))))
    
    ;; Update bike
    (map-set bikes
      { bike-id: (get bike-id rental) }
      {
        status: status-available,
        station-id: end-station,
        total-usage: (+ (get total-usage bike) duration),
        last-maintenance: (get last-maintenance bike),
        added-at: (get added-at bike)
      }
    )
    
    ;; Update station
    (map-set station-bikes
      { station-id: end-station, bike-id: (get bike-id rental) }
      { present: true }
    )
    
    (map-set stations
      { station-id: end-station }
      (merge station { current-bikes: (+ (get current-bikes station) u1) })
    )
    
    ;; Update rental
    (map-set rentals
      { rental-id: rental-id }
      (merge rental { is-active: false })
    )
    
    ;; Update member stats
    (match member-data
      member-info (map-set members
        { member: (get member rental) }
        (merge member-info { total-rides: (+ (get total-rides member-info) u1) })
      )
      true
    )
    
    (var-set network-revenue (+ (var-get network-revenue) rental-cost))
    (ok rental-cost)
  )
)

;; Schedule bike maintenance
(define-public (schedule-maintenance (bike-id uint) (notes (string-ascii 200)))
  (let
    (
      (bike (unwrap! (map-get? bikes { bike-id: bike-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get status bike) status-available) err-invalid-status)
    
    (map-set bikes
      { bike-id: bike-id }
      (merge bike { status: status-maintenance })
    )
    
    (ok true)
  )
)

;; Complete bike maintenance
(define-public (complete-maintenance (bike-id uint) (cost uint))
  (let
    (
      (bike (unwrap! (map-get? bikes { bike-id: bike-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get status bike) status-maintenance) err-invalid-status)
    
    (map-set bikes
      { bike-id: bike-id }
      (merge bike { 
        status: status-available,
        last-maintenance: block-height,
        total-usage: u0
      })
    )
    
    (ok true)
  )
)

;; Update station status
(define-public (update-station-status (station-id uint) (new-status uint))
  (let
    (
      (station (unwrap! (map-get? stations { station-id: station-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set stations
      { station-id: station-id }
      (merge station { status: new-status })
    )
    (ok true)
  )
)

