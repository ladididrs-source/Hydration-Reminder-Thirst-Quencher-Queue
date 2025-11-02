## Overview

This PR introduces a blockchain-based hydration tracking system with two smart contracts that monitor water intake and provide competitive benchmarking against environmental standards (specifically, office plants).

## Changes

### New Smart Contracts

#### 1. Cup Proximity Sensor (`cup-proximity-sensor.clar`)
A comprehensive hydration tracking system that records drinking events and maintains user statistics.

**Features:**
- Event logging with timestamp, volume, and duration tracking
- User profile management with cumulative statistics
- Streak tracking with automatic calculation
- Daily hydration goals (2000ml) with progress monitoring
- Achievement system for gamification
- Hydration scoring algorithm based on events, streaks, and volume

**Data Structures:**
- `hydration-events` - Individual drinking event records
- `user-profiles` - Per-user aggregated statistics
- `user-daily-stats` - Daily breakdown of hydration metrics
- `achievements` - Configurable achievement definitions

**Key Functions:**
- `record-proximity-event` - Log a new hydration event (50-1000ml range)
- `get-user-profile` - Retrieve user statistics
- `calculate-hydration-score` - Generate performance score
- `award-achievement` - Grant achievements to users
- `create-achievement` - Define new achievements (owner-only)

#### 2. Plant Envy Metric Exporter (`plant-envy-metric-exporter.clar`)
A comparative analytics system that tracks plant watering schedules and benchmarks them against human hydration patterns.

**Features:**
- Plant registry with species and care tracking
- Watering event logs for plants
- Head-to-head comparisons between users and plants
- Shame scoring system when plants outperform users
- Motivation level calculation (1-5 scale)
- Leaderboard functionality
- Win/loss statistics tracking

**Data Structures:**
- `plants` - Plant profiles with watering history
- `plant-watering-log` - Individual watering events
- `user-vs-plant-stats` - Comparative performance metrics
- `comparison-history` - Historical comparison records
- `leaderboard` - Ranking system
- `motivation-messages` - Configurable motivational content

**Key Functions:**
- `register-plant` - Add a new plant to track (owner-only)
- `water-plant` - Record plant watering event
- `compare-hydration` - Run comparison between user and plant
- `calculate-plant-superiority` - Compute relative performance
- `get-win-stats` - Retrieve global win/loss statistics

## Technical Details

### Contract Specifications
- **Language:** Clarity 2.0
- **Total Lines:** 669 (300 + 369)
- **Error Handling:** Comprehensive with custom error codes
- **Validation:** Input validation on all public functions
- **Security:** Owner-only administrative functions

### Constants & Thresholds
- Minimum hydration event: 50ml
- Maximum hydration event: 1000ml
- Streak window: 24 hours
- Daily hydration goal: 2000ml
- Optimal plant watering: 300ml
- Plant watering frequency: 72 hours
- Shame threshold: 150% superiority

### Data Integrity
- Timestamps validated for all events
- Volume constraints enforced
- Safe arithmetic operations throughout
- No cross-contract dependencies

## Use Cases

1. **Personal Wellness:** Individuals track daily water intake with immutable blockchain records
2. **Office Challenges:** Teams compete in hydration competitions with transparent results
3. **Behavioral Research:** Aggregated data for studying hydration patterns
4. **Gamification:** Achievement-based motivation for consistent hydration

## Future Enhancements

- Integration with IoT water bottles via oracles
- NFT rewards for milestone achievements
- Multi-plant comparison support
- Time-based analytics and reporting
- Social features and group challenges
- Cross-chain achievement portability

## Testing

The contracts pass `clarinet check` with the following:
- ✅ All syntax validation passed
- ✅ Type checking successful
- ✅ No critical errors detected
- ⚠️ Minor warnings about unchecked data in owner-only functions (expected behavior)

## Configuration

Updated `Clarinet.toml` with both contract definitions and appropriate settings for local testing.

## Notes

- No trait implementations or cross-contract calls (per requirements)
- Simple, clean architecture focused on core functionality
- Owner-controlled administrative functions for system management
- Designed for easy integration with frontend applications

---

**Motivation:** Even the office ficus is more hydrated than most developers. This system aims to change that, one blockchain transaction at a time. 🌱💧
