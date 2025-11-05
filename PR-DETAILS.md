## Overview

This PR introduces two smart contracts that model gym motivation dynamics and clothing freshness decay through mathematical modeling on the Stacks blockchain.

## Changes

### New Contracts

#### 1. `commute-to-cardio-falloff-curve.clar` (318 lines)

A smart contract that tracks and models the decay of gym motivation from office departure to gym entrance. This contract provides comprehensive motivation tracking with the following features:

**Key Functionality:**
- Records initial motivation levels when leaving the office
- Calculates time-based motivation decay using exponential falloff curves
- Tracks excuses and their impact on motivation levels
- Maintains historical statistics for pattern analysis
- Marks successful gym attendance

**Data Structures:**
- `motivation-records` - Stores individual motivation tracking sessions
- `user-latest-record` - Tracks users' most recent record IDs
- `excuse-tracker` - Records excuse types and their effectiveness
- `decay-statistics` - Maintains aggregate user statistics

**Public Functions:**
- `record-departure-motivation` - Initialize a new motivation tracking session
- `update-motivation-level` - Update motivation at checkpoints
- `add-excuse` - Record an excuse and reduce motivation
- `mark-gym-attended` - Mark successful gym visit

**Read-Only Functions:**
- `get-motivation-record` - Retrieve specific motivation records
- `get-user-statistics` - Access user's historical data
- `calculate-current-motivation` - Compute real-time motivation levels
- `get-global-statistics` - View platform-wide analytics

#### 2. `laundry-entropy-index.clar` (490 lines)

A smart contract that scores gym clothing freshness as it asymptotically approaches "decorative" status. This contract implements entropy tracking with sophisticated state management:

**Key Functionality:**
- Initializes gym bags with fresh contents
- Tracks individual clothing items and their freshness decay
- Performs sniff tests with verdicts (fresh/questionable/decorative)
- Monitors hallway residency duration and location
- Records laundry days and resets entropy

**Data Structures:**
- `gym-bag-contents` - Tracks bag state and entropy levels
- `clothing-items` - Individual item freshness tracking
- `sniff-test-results` - Historical sniff test records
- `hallway-residency` - Location and duration tracking
- `laundry-stats` - User laundry habits and statistics

**Public Functions:**
- `initialize-bag-contents` - Create new gym bag tracking
- `add-clothing-item` - Add items to tracked bag
- `calculate-daily-entropy` - Update entropy based on time elapsed
- `perform-sniff-test` - Conduct freshness assessment
- `move-to-hallway` - Record bag location changes
- `record-laundry-day` - Reset bag after laundry

**Read-Only Functions:**
- `get-bag-contents` - Retrieve bag state
- `get-clothing-item` - Access individual item data
- `calculate-bag-entropy` - Compute current entropy
- `get-laundry-statistics` - View user's laundry patterns
- `get-hallway-info` - Check bag location history

### Implementation Details

**Mathematical Models:**

Both contracts use time-based decay functions:

**Motivation Decay:**
```
M(t) = M₀ - (λ × t)
where λ = 5 (base decay rate)
```

**Entropy Increase:**
```
E(t) = E₀ + (k × t)
where k = 3 (daily decay rate)
```

**Technical Decisions:**

1. **No Cross-Contract Calls** - Each contract operates independently for simplicity and gas efficiency
2. **User-Specific State** - All data keyed by principal for privacy
3. **Composite Keys** - Using multi-field keys for efficient data retrieval
4. **Block Height Tracking** - Utilizing `stacks-block-height` for temporal measurements
5. **Threshold Constants** - Predefined values for freshness verdicts and entropy levels

**Constants:**

- Max motivation/entropy: 100
- Motivation decay rate: 5 per time unit
- Freshness decay rate: 3 per day
- Fresh threshold: 20
- Questionable threshold: 50
- Decorative threshold: 80

## Testing

All contracts pass `clarinet check` validation with warnings only for unchecked data (expected behavior for user inputs).

**Validation Results:**
```
✔ 2 contracts checked
```

## Configuration Updates

- Updated `Clarinet.toml` with both contract definitions
- Created test scaffolding for both contracts
- Project structure follows Clarinet best practices

## Lines of Code

- `commute-to-cardio-falloff-curve.clar`: 318 lines
- `laundry-entropy-index.clar`: 490 lines
- **Total new contract code: 808 lines**

## Breaking Changes

None - these are new contracts with no dependencies.

## Future Enhancements

Potential additions for future PRs:
- Analytics dashboard queries
- Batch operations for multiple items
- Reward mechanisms for successful gym visits
- Social features for shared motivation tracking
- NFT badges for laundry milestones

## Related Documentation

See README.md for:
- Complete usage examples
- Mathematical model explanations
- Deployment configurations
- Testing instructions
