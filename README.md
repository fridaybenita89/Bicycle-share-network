# Bicycle Share Network

## Overview

The Bicycle Share Network is an urban mobility platform designed to manage bike-sharing stations, maintenance operations, pricing structures, and user memberships across city networks. This blockchain-based solution ensures transparent tracking of bike availability, station operations, and user interactions while maintaining data integrity and accountability.

## System Description

This platform serves as the backbone for urban bike-sharing operations, enabling cities and operators to efficiently manage their bicycle fleet across multiple stations. The system tracks real-time bike availability, coordinates maintenance schedules, processes rental transactions, manages dynamic pricing, and optimizes bike distribution across the network to ensure balanced availability.

Key stakeholders include:
- **City Operators**: Manage overall network operations and policy
- **Station Managers**: Oversee individual station operations and maintenance
- **Maintenance Teams**: Handle bike repairs and station upkeep
- **Members**: Registered users with subscription access
- **Casual Riders**: Pay-per-ride users

## Features

### Bike Management
- Track individual bike status (available, in-use, maintenance, retired)
- Monitor bike location and station assignment
- Record usage history and mileage
- Flag bikes requiring maintenance based on usage thresholds

### Station Operations
- Register and manage station locations
- Monitor real-time bike capacity and availability
- Track station status (operational, maintenance, full, empty)
- Coordinate bike rebalancing between stations

### Rental Processing
- Initiate and complete bike rentals
- Calculate rental duration and fees
- Process payments and deposits
- Handle rental extensions and early returns

### Membership Management
- Register new members with subscription plans
- Track membership expiration and renewals
- Manage member credits and payment history
- Support different membership tiers (daily, monthly, annual)

### Maintenance Coordination
- Schedule preventive maintenance
- Track repair history and costs
- Assign maintenance tasks to technicians
- Monitor maintenance completion status

### Pricing & Optimization
- Dynamic pricing based on demand
- Time-based rental calculations
- Surge pricing during peak hours
- Member discounts and promotional rates

## Smart Contract

The `bike-share-manager` contract implements:
- Bike inventory tracking and status management
- Station capacity monitoring and bike distribution
- Rental transaction processing with automated fee calculation
- Membership registration and validation
- Maintenance scheduling and coordination
- Price optimization algorithms

## Technical Architecture

Built on the Stacks blockchain using Clarity smart contracts, the system provides:
- **Immutable Records**: All transactions and state changes are permanently recorded
- **Transparent Operations**: Public visibility of station status and bike availability
- **Automated Processing**: Smart contract-based rental and payment handling
- **Data Integrity**: Cryptographic verification of all operations

## Use Cases

1. **Real-time Rental**: Users check bike availability, rent a bike, and return it at any station
2. **Fleet Rebalancing**: Operators redistribute bikes based on demand patterns
3. **Maintenance Workflows**: Automated flagging and tracking of bikes needing service
4. **Membership Management**: Subscription handling and access control
5. **Analytics & Reporting**: Usage patterns, revenue tracking, and operational metrics

## Getting Started

### Prerequisites
- Clarinet installed
- Stacks wallet for testing
- Node.js and npm

### Installation

```bash
# Clone the repository
git clone https://github.com/fridaybenita89/Bicycle-share-network.git
cd Bicycle-share-network

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Testing

```bash
# Run all tests
npm test

# Run specific test file
npm test -- tests/bike-share-manager_test.ts
```

### Deployment

```bash
# Deploy to devnet
clarinet integrate

# Deploy to testnet
clarinet deploy --testnet
```

## Project Structure

```
Bicycle-share-network/
├── contracts/
│   └── bike-share-manager.clar
├── tests/
│   └── bike-share-manager_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Contract Functions

### Public Functions
- `register-station`: Add new bike station to network
- `add-bike`: Register new bike in the system
- `start-rental`: Initiate bike rental transaction
- `end-rental`: Complete rental and process payment
- `register-member`: Create new membership account
- `schedule-maintenance`: Flag bike for maintenance
- `update-bike-location`: Move bike between stations

### Read-Only Functions
- `get-bike-info`: Retrieve bike details and status
- `get-station-info`: Get station capacity and availability
- `get-member-info`: Fetch membership details
- `get-rental-cost`: Calculate rental fee estimate
- `get-available-bikes`: List bikes available at station

## Security Considerations

- Only authorized operators can register stations and add bikes
- Members must be validated before rental transactions
- Deposits are held during rentals and refunded on completion
- Maintenance operations require technician authorization
- All financial transactions are logged immutably

## Future Enhancements

- Integration with IoT bike locks
- Mobile app connectivity
- Real-time GPS tracking
- Weather-based pricing adjustments
- Predictive maintenance using usage analytics
- Cross-city network interoperability

## Contributing

Contributions are welcome! Please follow these steps:
1. Fork the repository
2. Create a feature branch
3. Make your changes with tests
4. Submit a pull request

## License

MIT License - See LICENSE file for details

## Contact

For questions or support, please open an issue on GitHub.
