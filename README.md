# Hydration-Reminder-Thirst-Quencher-Queue

**Pipelines water intake from 'should drink' to 'forgot again'.**

## Overview

The Hydration-Reminder-Thirst-Quencher-Queue is a blockchain-based hydration tracking system built on the Stacks blockchain using Clarity smart contracts. This decentralized application monitors and incentivizes proper water intake by tracking hydration events and comparing user performance against baseline metrics.

## Problem Statement

Dehydration is a common issue in modern work environments. People often forget to drink water throughout the day, leading to decreased productivity and health issues. Traditional reminder apps lack accountability and engagement mechanisms.

## Solution

This smart contract system creates an immutable, transparent record of hydration events while providing competitive metrics to encourage regular water intake. By leveraging blockchain technology, users can:

- Track their hydration habits with tamper-proof records
- Compare their performance against environmental standards (like office plants)
- Earn achievements and maintain accountability
- Participate in hydration challenges with verifiable outcomes

## Architecture

The system consists of two primary smart contracts:

### 1. Cup Proximity Sensor Contract
**Purpose**: Infers hydration events based on coffee mug sightings

This contract monitors and records potential drinking events by detecting when a cup is in proximity to the user. It maintains a log of:
- Timestamp of each proximity event
- Duration of cup proximity
- Estimated volume consumed
- User hydration streaks

**Key Features**:
- Automated event logging
- Streak tracking and rewards
- Daily/weekly hydration statistics
- Configurable proximity thresholds

### 2. Plant Envy Metric Exporter Contract
**Purpose**: Compares your watering cadence to the ficus; ficus wins

This contract creates a competitive benchmark by tracking office plant watering schedules and comparing them to user hydration patterns. It provides:
- Comparative analytics between user and plant hydration
- Shame/motivation metrics when plants are better hydrated
- Achievement unlocking system
- Leaderboard functionality

**Key Features**:
- Plant vs. human hydration comparisons
- Motivational scoring system
- Achievement NFTs for consistent hydration
- Historical trend analysis

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet test suite

## Smart Contract Features

### Data Structures
- User profiles with hydration history
- Event logs with timestamps and volumes
- Achievement tracking and NFT rewards
- Comparative metrics storage

### Functions
- Record hydration events
- Query user statistics
- Calculate streaks and achievements
- Compare metrics against baselines
- Update plant watering schedules
- Mint achievement tokens

### Security
- Owner-only administrative functions
- Input validation on all public functions
- Safe arithmetic operations
- Protected state modifications

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Git

### Installation

```bash
git clone <repository-url>
cd Hydration-Reminder-Thirst-Quencher-Queue
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
clarinet test

# Start local devnet
clarinet integrate
```

### Contract Deployment

Contracts are located in the `contracts/` directory:
- `cup-proximity-sensor.clar`
- `plant-envy-metric-exporter.clar`

## Use Cases

1. **Personal Health Tracking**: Individuals monitor their daily water intake with immutable records
2. **Office Wellness Programs**: Companies incentivize employee hydration with token rewards
3. **Health Challenges**: Groups compete in hydration challenges with transparent, verifiable results
4. **Research Data**: Aggregated anonymous data for hydration behavior studies

## Roadmap

- [ ] Basic hydration event tracking
- [ ] Achievement system implementation
- [ ] Plant comparison metrics
- [ ] Web3 frontend integration
- [ ] Mobile notifications via oracles
- [ ] Multi-user leaderboards
- [ ] Integration with IoT water bottles
- [ ] Cross-chain achievement NFTs

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## License

MIT License - See LICENSE file for details

## Acknowledgments

- Inspired by the overwatered office ficus that puts us all to shame
- Built with Clarity and Clarinet
- Powered by the Stacks blockchain

---

**Remember**: Stay hydrated! Even if you can't beat the plant, you can at least try. 🌱💧
