# Transit Bus Stop Bench Maintenance & Repair

A blockchain-based platform for managing passenger amenities, specifically focused on inspecting benches, coordinating repairs, and maintaining rider comfort facilities at transit bus stops.

## Overview

This smart contract system provides a decentralized solution for transit authorities to track, manage, and maintain bus stop benches and passenger amenities. By leveraging blockchain technology, the platform ensures transparent maintenance records, efficient repair coordination, and improved rider comfort across transit networks.

## Features

### Core Functionality

- **Bench Inventory Management**: Register and track all bus stop benches across the transit network
- **Inspection Tracking**: Record regular inspections with detailed condition assessments
- **Repair Coordination**: Submit, track, and manage repair requests from identification to completion
- **Maintenance History**: Immutable records of all maintenance activities for each bench
- **Status Monitoring**: Real-time status updates for benches (operational, needs repair, under maintenance, etc.)
- **Priority Management**: Assign and track repair priorities based on safety and comfort impact
- **Cost Tracking**: Monitor repair and maintenance costs for budget management
- **Performance Analytics**: Track maintenance response times and facility uptime

## Smart Contract Architecture

### Data Structures

- **Bench Registry**: Unique identification and location data for each bench
- **Inspection Records**: Timestamped condition reports with severity ratings
- **Repair Requests**: Detailed repair tickets with status tracking
- **Maintenance Log**: Complete history of all maintenance activities
- **Vendor Registry**: Approved maintenance contractors and service providers

### Key Operations

1. **Register Bench**: Add new benches to the system with location and specification data
2. **Record Inspection**: Log inspection results with condition scores and photos
3. **Submit Repair Request**: Create maintenance tickets for damaged or worn facilities
4. **Assign Repair**: Allocate repair work to qualified vendors
5. **Update Status**: Track repair progress from submission to completion
6. **Close Ticket**: Mark repairs as complete with verification
7. **Generate Reports**: Access maintenance statistics and performance metrics

## Benefits

### For Transit Authorities

- Centralized maintenance tracking across all stops
- Data-driven decision making for resource allocation
- Transparent audit trail for compliance and reporting
- Improved preventive maintenance scheduling
- Better budget forecasting and cost control

### For Passengers

- Enhanced rider comfort through proactive maintenance
- Reduced downtime of passenger amenities
- Visible commitment to facility quality
- Safer and more pleasant waiting environments

### For Maintenance Contractors

- Clear work order management
- Transparent payment and verification process
- Performance tracking and reputation building
- Efficient job allocation and scheduling

## Technical Stack

- **Blockchain**: Stacks blockchain for smart contract deployment
- **Language**: Clarity smart contract language
- **Framework**: Clarinet for development and testing

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/adebayotestimony288/Transit-bus-stop-bench-maintenance-repair.git

# Navigate to project directory
cd Transit-bus-stop-bench-maintenance-repair

# Install dependencies
npm install

# Run contract checks
clarinet check
```

### Testing

```bash
# Run all tests
npm test

# Run specific test file
npm test tests/bench-maintenance-coordinator_test.ts
```

## Contract Details

### bench-maintenance-coordinator

The primary contract managing all bench maintenance operations including:
- Bench registration and inventory
- Inspection scheduling and recording
- Repair request lifecycle management
- Vendor coordination and assignment
- Maintenance cost tracking
- Historical data queries

## Usage Examples

### Register a New Bench

```clarity
(contract-call? .bench-maintenance-coordinator register-bench 
  "Stop-123-Bench-A" 
  "Main St & 5th Ave" 
  u2 
  "Standard transit bench with backrest")
```

### Record an Inspection

```clarity
(contract-call? .bench-maintenance-coordinator record-inspection 
  u1 
  u7 
  "Minor wear on seat surface, structure sound" 
  false)
```

### Submit a Repair Request

```clarity
(contract-call? .bench-maintenance-coordinator submit-repair-request 
  u1 
  "Broken backrest slat needs replacement" 
  u2 
  u150)
```

## Project Structure

```
Transit-bus-stop-bench-maintenance-repair/
├── contracts/
│   └── bench-maintenance-coordinator.clar
├── tests/
│   └── bench-maintenance-coordinator_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Roadmap

- **Phase 1**: Core bench registration and inspection tracking
- **Phase 2**: Repair request workflow and vendor management
- **Phase 3**: Automated notifications and scheduling
- **Phase 4**: Integration with IoT sensors for real-time monitoring
- **Phase 5**: Mobile app for field inspectors and maintenance crews
- **Phase 6**: Advanced analytics and predictive maintenance

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/improvement`)
3. Commit your changes (`git commit -am 'Add new feature'`)
4. Push to the branch (`git push origin feature/improvement`)
5. Create a Pull Request

## License

This project is licensed under the MIT License.

## Support

For issues, questions, or contributions, please open an issue on GitHub or contact the development team.

## Acknowledgments

Built for transit authorities committed to passenger comfort and facility excellence.
