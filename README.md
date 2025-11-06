# Hydration-Reminder-Excuse-Engine

> Evaluates the gap between water bottle capacity and human capacity for remembering.

## Overview

The Hydration-Reminder-Excuse-Engine is a satirical yet functional blockchain-based system that tracks and analyzes the perpetual struggle between hydration intentions and actual water consumption. Built with Clarity smart contracts on the Stacks blockchain, this project humorously quantifies the universal experience of forgetting to drink water despite having the best intentions.

## Concept

We've all been there: you fill up your water bottle with grand plans of staying hydrated, only to find it sitting untouched on your desk hours later, just out of arm's reach. Meanwhile, your desk plant gets watered religiously. This project explores that paradox through two interconnected smart contracts that measure the comedy of human forgetfulness.

## Smart Contracts

### 1. sip-intention-vs-mug-distance

This contract explores the relationship between hydration plans and the physical proximity of your water container.

**Key Features:**
- Tracks hydration intentions vs. actual consumption
- Measures the distance between you and your water source
- Calculates procrastination metrics
- Records excuse patterns for delayed hydration
- Generates humor-based analytics on water bottle neglect

**Core Functionality:**
- Register hydration goals
- Log actual sip events
- Calculate intention-reality gap
- Track mug/bottle displacement from optimal reach
- Generate excuse-based scores

### 2. plant-water-jealousy-index

This contract quantifies the disparity between how often you water your plants versus yourself.

**Key Features:**
- Compares plant watering frequency to personal hydration
- Tracks self-care vs. plant-care ratios
- Measures the jealousy index of your hydration habits
- Records botanical favoritism patterns
- Analyzes hydration equity distribution

**Core Functionality:**
- Log plant watering events
- Track personal water consumption
- Calculate jealousy metrics
- Monitor care allocation bias
- Generate comparative reports

## Technology Stack

- **Blockchain:** Stacks
- **Smart Contract Language:** Clarity
- **Development Framework:** Clarinet
- **Version Control:** Git/GitHub

## Project Structure

```
Hydration-Reminder-Excuse-Engine/
├── contracts/
│   ├── sip-intention-vs-mug-distance.clar
│   └── plant-water-jealousy-index.clar
├── tests/
├── settings/
│   ├── Mainnet.toml
│   ├── Testnet.toml
│   └── Devnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm
- Git

### Installation

```bash
git clone https://github.com/mohadmubarak770-byte/Hydration-Reminder-Excuse-Engine.git
cd Hydration-Reminder-Excuse-Engine
```

### Testing Contracts

```bash
clarinet check
```

### Running Tests

```bash
npm test
```

## Development Workflow

1. **Main Branch:** Contains stable releases and project initialization
2. **Development Branch:** Active development of smart contracts and features

## Use Cases

While humorous in concept, this project demonstrates:
- Smart contract data tracking
- Comparative metric calculations
- Event logging and analysis
- User behavior pattern recognition
- Blockchain-based accountability systems

## Contributing

This project was created as a demonstration of Clarity smart contract development. Feel free to fork and expand upon the concept!

## Philosophy

Sometimes the best way to highlight a problem is through humor. The Hydration-Reminder-Excuse-Engine takes the universal struggle of staying hydrated and turns it into a trackable, analyzable system. Because if we're going to forget to drink water anyway, we might as well have blockchain proof of our forgetfulness.

## License

MIT

## Acknowledgments

Dedicated to everyone who has ever walked past their water bottle to water their plants instead.

---

*Remember: Your plants can't remind you to drink water, but this smart contract can track how often you forget to.*
