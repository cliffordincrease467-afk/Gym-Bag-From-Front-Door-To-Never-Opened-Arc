# Gym-Bag-From-Front-Door-To-Never-Opened-Arc

A blockchain-based smart contract system for tracking the lifecycle of a gym bag from packing to long-term hallway residency.

## Overview

This project uses Clarity smart contracts to model and track the motivation decay and entropy increase associated with gym bag usage patterns. The system consists of two interconnected contracts that provide a humorous yet mathematically rigorous approach to understanding gym motivation dynamics.

## Description

Tracks the lifecycle of a gym bag from packing to long-term hallway residency. This system captures the universal experience of good intentions meeting reality, where the distance between your office exit and gym entrance somehow becomes insurmountable, and gym clothes achieve a quantum state of being "technically clean enough to wear again."

## Contracts

### 1. commute-to-cardio-falloff-curve

Models motivation decay between office exit and gym entrance using mathematical decay functions. This contract tracks:

- Initial motivation levels at office departure
- Distance-based decay coefficients
- Time-based motivation degradation
- Environmental excuses (weather, traffic, etc.)
- Historical decay patterns for prediction

**Key Features:**
- Records motivation snapshots at decision points
- Calculates probability of gym attendance
- Tracks excuse frequency and effectiveness
- Provides decay rate analytics

### 2. laundry-entropy-index

Scores how clean gym clothes asymptotically approach 'decorative' status. This contract manages:

- Freshness ratings of gym apparel
- Sniff-test results over time
- Bag residency duration tracking
- Entropy acceleration metrics
- "Good enough" threshold calculations

**Key Features:**
- Time-decay algorithms for clothing freshness
- Proximity to "technically wearable" boundaries
- Hallway bag location tracking
- Laundry day prediction modeling

## Technical Stack

- **Language:** Clarity
- **Framework:** Clarinet
- **Blockchain:** Stacks

## Project Structure

```
Gym-Bag-From-Front-Door-To-Never-Opened-Arc/
├── contracts/
│   ├── commute-to-cardio-falloff-curve.clar
│   └── laundry-entropy-index.clar
├── tests/
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Git
- Node.js (for testing)

### Installation

```bash
# Clone the repository
git clone https://github.com/cliffordincrease467-afk/Gym-Bag-From-Front-Door-To-Never-Opened-Arc.git

# Navigate to project directory
cd Gym-Bag-From-Front-Door-To-Never-Opened-Arc

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

## Usage

### Recording Motivation Decay

The `commute-to-cardio-falloff-curve` contract allows users to record their motivation levels and track decay patterns:

```clarity
;; Record initial motivation at office exit
(contract-call? .commute-to-cardio-falloff-curve record-departure-motivation u100)

;; Update motivation at decision points
(contract-call? .commute-to-cardio-falloff-curve update-motivation-level u45)
```

### Tracking Laundry Entropy

The `laundry-entropy-index` contract tracks the freshness decay of gym apparel:

```clarity
;; Initialize gym bag with fresh clothes
(contract-call? .laundry-entropy-index initialize-bag-contents)

;; Update entropy after each passing day
(contract-call? .laundry-entropy-index calculate-daily-entropy)
```

## Contract Interactions

Both contracts operate independently without cross-contract calls, maintaining simple and clean state management. Each contract:

- Uses only native Clarity data types
- Implements read-only functions for queries
- Provides public functions for state updates
- Maintains user-specific tracking data

## Development

### Testing Contracts

```bash
# Validate syntax
clarinet check

# Run full test suite
clarinet test

# Console REPL for interactive testing
clarinet console
```

### Deployment

Deployment configurations are available for:
- **Devnet** - Local development
- **Testnet** - Testing environment
- **Mainnet** - Production deployment

Configuration files located in `settings/` directory.

## Mathematical Models

### Motivation Decay Formula

```
M(t) = M₀ × e^(-λt)
where:
M(t) = motivation at time t
M₀ = initial motivation
λ = decay constant
t = time since office exit
```

### Entropy Increase Formula

```
E(t) = E_max × (1 - e^(-kt))
where:
E(t) = entropy at time t
E_max = maximum entropy (fully decorative)
k = entropy acceleration constant
t = time in bag
```

## Contributing

Contributions welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## License

This project is open source and available under the MIT License.

## Acknowledgments

Built with Clarity on the Stacks blockchain. Inspired by universal gym-going experiences and the mathematical certainty of motivation decay.

---

**Note:** This is a demonstration project showcasing Clarity smart contract development. The mathematical models are for entertainment and educational purposes.
