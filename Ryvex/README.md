# Ryvex: Cosmic Energy Crystallization Protocol

## Overview

Ryvex is a sophisticated Stacks blockchain smart contract that implements a cosmic energy crystallization system. Players take on the role of space explorers who can chart star systems, harvest stellar energy, forge crystals, and participate in a galactic economy with taxation and governance features.

## Core Concepts

### Stellar Energy & Crystal Forging
- **Energy Harvesting**: Collect cosmic energy from charted star systems
- **Crystal Forging**: Convert stellar energy into valuable crystals
- **Energy Stability**: Maintain a minimum 150% energy-to-crystal ratio
- **Extraction**: Convert crystals back to energy with cooldown periods

### Galactic Governance
- **Cosmic Architect**: The contract creator with supreme authority
- **Fleet Commanders**: Authorized users who can manage protocol parameters
- **Astro-Navigators**: Authorized users who can update stellar sensor data

## Key Features

### 🌟 Star System Management
- Chart new star systems with custom energy precision
- Update stellar sensor readings with freshness validation
- Track total energy and crystals per system

### ⚡ Energy & Crystal Operations
- Forge crystals with configurable tax rates (default: 0.5%)
- Extract energy with cooldown periods (default: 10 blocks)
- Harvest additional energy for existing expeditions

### 🛡️ Safety Mechanisms
- Solar storm protocol for emergency shutdowns
- Energy stability ratio requirements (150% minimum)
- Hyperspace travel cooldowns
- Sensor data freshness validation (144 blocks)

### 💰 Economic Features
- Dynamic tax system with basis point precision
- Galactic treasury accumulation
- Separate tax rates for forging (0.5%) and extraction (0.25%)
- Solar flare penalties (5% default)

## Constants & Limits

```clarity
Min Crystal Forge: 1 STX (100,000,000 microSTX)
Max Crystal Forge: 100,000 STX (10,000,000,000,000 microSTX)
Min Energy Stability: 150%
Sensor Data Validity: 144 blocks (~24 hours)
Default Extraction Cooldown: 10 blocks (~100 minutes)
```

## User Roles

### 🏛️ Cosmic Architect (Contract Owner)
**Exclusive Powers:**
- Promote/demote fleet commanders
- Commission/decommission astro-navigators  
- Chart new star systems
- Withdraw galactic treasury funds

### 🚀 Fleet Commanders
**Authorized Functions:**
- Activate/deactivate solar storm protocols
- Update galactic tax rates
- Modify hyperspace cooldown periods

### 🧭 Astro-Navigators
**Authorized Functions:**
- Update stellar sensor data for charted systems
- Provide fresh energy level readings

### 🌌 Space Explorers (All Users)
**Available Functions:**
- Forge stellar crystals in charted systems
- Harvest additional energy for expeditions
- Extract cosmic energy from crystals
- View expedition and system statistics

## Core Functions

### Administrative Functions

#### `promote-commander (commander principal)`
Grants fleet command authorization to a principal.
- **Access**: Cosmic Architect only
- **Returns**: `(ok true)` on success

#### `commission-navigator (navigator principal)`
Authorizes a principal to update stellar sensor data.
- **Access**: Cosmic Architect only
- **Returns**: `(ok true)` on success

#### `chart-star-system (system-id string-ascii-10) (energy-precision uint)`
Creates a new navigable star system.
- **Access**: Cosmic Architect only
- **Parameters**: 
  - `system-id`: Unique system identifier (max 10 chars)
  - `energy-precision`: Base energy level for the system
- **Returns**: `(ok true)` on success

### Operational Functions

#### `update-stellar-sensors (system-id string-ascii-10) (energy-level uint)`
Updates energy readings for a star system.
- **Access**: Authorized Navigators only
- **Parameters**:
  - `system-id`: Target system identifier
  - `energy-level`: Current energy reading
- **Returns**: Energy level on success

#### `forge-stellar-crystals (system-id string-ascii-10) (energy-amount uint) (crystal-amount uint)`
Primary crystal forging function.
- **Access**: All users
- **Requirements**:
  - System must be charted
  - Solar storms must be inactive
  - Energy stability ratio ≥ 150%
  - Crystal amount within min/max bounds
  - Fresh sensor data available
- **Parameters**:
  - `system-id`: Target system
  - `energy-amount`: STX to invest (includes tax)
  - `crystal-amount`: Crystals to forge
- **Returns**: Crystal amount forged

#### `extract-cosmic-energy (system-id string-ascii-10) (crystal-amount uint)`
Extract energy by converting crystals back to STX.
- **Access**: All users (with existing expeditions)
- **Requirements**:
  - Must have active expedition
  - Cooldown period must be satisfied
  - Solar storms must be inactive
- **Parameters**:
  - `system-id`: Target system
  - `crystal-amount`: Crystals to extract
- **Returns**: Extraction details (crystals, energy, tax)

### Query Functions

#### `get-expedition (explorer principal) (system-id string-ascii-10)`
Retrieves expedition data for an explorer in a specific system.

#### `get-stellar-energy (system-id string-ascii-10)`
Gets current energy levels with freshness validation.

#### `get-system-stats (system-id string-ascii-10)`
Returns total energy and crystals for a system.

#### `get-galactic-treasury ()`
Returns current accumulated tax amount.

## Economic Model

### Tax Structure
- **Crystal Forging Tax**: 0.5% (50 basis points) - paid on energy investment
- **Energy Extraction Tax**: 0.25% (25 basis points) - paid on energy returned
- **Solar Flare Penalty**: 5% (500 basis points) - emergency rate during solar storms

### Energy Stability Formula
```
Energy Stability Ratio = (Energy Amount × 100,000,000 × 100) / (Crystal Amount × Stellar Energy)
```

Minimum required ratio: 150% (ensures over-collateralization)

### Treasury Management
- All taxes accumulate in the galactic treasury
- Only the Cosmic Architect can withdraw treasury funds
- Treasury balance is publicly viewable

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u300 | err-architect-only | Action requires Cosmic Architect privileges |
| u301 | err-energy-depleted | Insufficient energy or funds |
| u302 | err-crystal-fragment | Crystal amount below minimum threshold |
| u303 | err-stellar-overflow | Crystal amount exceeds maximum threshold |
| u304 | err-unknown-constellation | Star system not charted |
| u305 | err-unstable-orbit | Energy stability ratio too low |
| u306 | err-void-detected | Expedition not found |
| u307 | err-access-restricted | Insufficient permissions |
| u308 | err-starlight-faded | Sensor data too old |
| u309 | err-warp-drive-failure | Generic operation failure |
| u310 | err-station-lockdown | System temporarily unavailable |
| u311 | err-invalid-coordinates | Invalid parameter values |
| u312 | err-command-deck-only | Requires Fleet Commander access |
| u313 | err-astro-navigator-only | Requires Navigator authorization |
| u314 | err-solar-storm | Operations suspended due to solar storms |
| u315 | err-hyperspace-cooldown | Extraction cooldown not satisfied |

## Safety Features

### Solar Storm Protocol
When activated by Fleet Commanders:
- Disables all energy and crystal operations
- Prevents new expeditions and extractions
- Can be toggled on/off as needed

### Cooldown Mechanisms
- **Extraction Cooldown**: Prevents rapid energy extraction (default: 10 blocks)
- **Sensor Freshness**: Requires recent energy readings (within 144 blocks)

### Energy Stability Requirements
- Enforces over-collateralization at 150% minimum
- Prevents under-collateralized crystal forging
- Protects against energy market volatility

## Getting Started

### For Cosmic Architects
1. Deploy the contract (you become the Cosmic Architect)
2. Chart initial star systems using `chart-star-system`
3. Promote Fleet Commanders and commission Navigators
4. Set initial tax rates if different from defaults

### For Fleet Commanders
1. Monitor galactic conditions
2. Adjust tax rates based on economic needs
3. Activate solar storm protocol during emergencies
4. Manage cooldown periods for optimal operations

### For Astro-Navigators
1. Regularly update stellar sensor data
2. Ensure energy readings are accurate and timely
3. Monitor multiple star systems as assigned

### For Space Explorers
1. Choose a charted star system
2. Check current energy levels and tax rates
3. Calculate required energy for desired crystals
4. Execute `forge-stellar-crystals` to begin expedition
5. Optionally add more energy with `harvest-more-energy`
6. Extract energy when ready (respect cooldown periods)

## Example Usage Flow

```clarity
;; 1. Cosmic Architect charts a new system
(contract-call? .starforge chart-star-system "Alpha-01" u1000000)

;; 2. Navigator updates energy readings
(contract-call? .starforge update-stellar-sensors "Alpha-01" u750000)

;; 3. Explorer forges crystals
(contract-call? .starforge forge-stellar-crystals "Alpha-01" u100000000 u50000000)

;; 4. Explorer extracts energy after cooldown
(contract-call? .starforge extract-cosmic-energy "Alpha-01" u25000000)
```

## Advanced Features

### Multi-System Operations
- Explorers can have expeditions in multiple systems simultaneously
- Each expedition is tracked independently
- System-specific energy readings and tax calculations

### Dynamic Tax Adjustment
- Fleet Commanders can adjust rates based on market conditions
- Separate rates for different operation types
- Emergency penalty rates during solar storms

### Comprehensive Tracking
- System-wide statistics (total energy, crystals)
- Individual expedition history
- Galactic treasury accumulation
- Authorization management

## Security Considerations

- **Access Control**: Multi-tiered authorization system
- **Reentrancy Protection**: Built-in STX transfer safety
- **Parameter Validation**: Comprehensive input checking
- **Emergency Stops**: Solar storm protocol for crisis management
- **Economic Safeguards**: Energy stability requirements

## Contract Deployment

The contract is designed for deployment on the Stacks blockchain and uses the native STX token for all economic operations. The deployer automatically becomes the Cosmic Architect with supreme administrative privileges.