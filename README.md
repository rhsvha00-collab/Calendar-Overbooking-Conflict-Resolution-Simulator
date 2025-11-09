# Calendar Overbooking Conflict Resolution Simulator

## Overview

The Calendar Overbooking Conflict Resolution Simulator is a blockchain-based smart contract system that models and manages triple-booked calendar events and their resolution strategies. Built on the Stacks blockchain using Clarity, this system provides a transparent and immutable way to track overbooking scenarios, cancellation patterns, and the physics-defying assumptions people make about travel time.

## Concept

This project addresses the universal problem of calendar overbooking by creating a simulation framework that:

- **Tracks Multiple Bookings**: Records events that occupy the same time slots, creating conflict scenarios
- **Manages Cancellations**: Generates and tracks polite but vague cancellation templates
- **Analyzes Travel Time**: Quantifies unrealistic assumptions about commute times between back-to-back meetings

## Smart Contracts

### 1. Polite Cancel Template Orchestrator

This contract manages the generation and tracking of cancellation messages. It provides:

- Template creation for vague yet apologetic cancellations
- Usage tracking and statistics
- Customizable excuse categories (family emergency, sudden illness, double booking, etc.)
- Cancellation history and patterns

**Key Features:**
- Store multiple cancellation templates
- Track which templates are most frequently used
- Record cancellation reasons without revealing personal details
- Generate statistically optimal "sorry can't make it" messages

### 2. Travel Time Teleportation Assumption

This contract quantifies the impossible physics of back-to-back meeting planning:

- Calculate actual vs. assumed travel times
- Track teleportation assumptions (meetings 30 miles apart with 0 buffer time)
- Record patterns of optimistic scheduling
- Generate feasibility scores for meeting sequences

**Key Features:**
- Store location pairs and realistic travel times
- Compare planned schedules against physical constraints
- Flag impossible commutes
- Maintain a database of common location combinations

## Technical Details

### Technology Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet's built-in testing framework

### Contract Architecture

The system uses two independent contracts that operate without cross-contract calls:

1. **polite-cancel-template-orchestrator.clar**: Handles all cancellation logic
2. **travel-time-teleportation-assumption.clar**: Manages travel time calculations

Each contract maintains its own state and can be interacted with independently, allowing for modular usage depending on the user's needs.

## Use Cases

### Personal Calendar Management
- Track your own overbooking patterns
- Access pre-written cancellation templates
- Analyze your travel time assumptions

### Team Coordination
- Identify common scheduling conflicts
- Share realistic travel time data
- Improve meeting feasibility

### Research & Analysis
- Study calendar management patterns
- Analyze social dynamics of cancellations
- Research optimistic scheduling behaviors

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for deployment

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd Calendar-Overbooking-Conflict-Resolution-Simulator

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Contract Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Contract Interaction

### Creating a Cancellation Template

```clarity
(contract-call? .polite-cancel-template-orchestrator create-template 
  "So sorry, something came up!" 
  "vague-emergency")
```

### Recording Travel Time

```clarity
(contract-call? .travel-time-teleportation-assumption record-travel-time 
  "Office A" 
  "Office B" 
  45 
  5)
```

## Development

### Project Structure

```
Calendar-Overbooking-Conflict-Resolution-Simulator/
├── contracts/
│   ├── polite-cancel-template-orchestrator.clar
│   └── travel-time-teleportation-assumption.clar
├── tests/
│   ├── polite-cancel-template-orchestrator_test.ts
│   └── travel-time-teleportation-assumption_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

### Running Tests

```bash
clarinet test
```

### Checking Contract Syntax

```bash
clarinet check
```

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## License

This project is open source and available under the MIT License.

## Acknowledgments

This project was inspired by the universal experience of calendar chaos and the human tendency to assume we can teleport between meetings.

---

**Note**: This is a simulation/educational project. While the smart contracts are functional, they're designed to model and track overbooking scenarios rather than solve them in real-time calendar systems.
