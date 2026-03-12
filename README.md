
## Overview

SoilFi is a comprehensive smart contract platform built on Stacks that creates economic incentives for sustainable farming practices. The system allows farmers to register their land, have soil quality assessed by verified experts, earn rewards for good soil health, and participate in a carbon credit marketplace.

## 🎯 Key Features

### 🚜 Farm Registration & Management
- **Land Registration**: Farmers can register their farms with GPS coordinates and area details
- **Farm Profiles**: Track registration history, assessment data, and carbon credit earnings
- **Multi-Farm Support**: One farmer can own multiple registered farms

### 🔬 Soil Quality Assessment System
- **Scientific Metrics**: Comprehensive soil analysis including pH, organic matter, nitrogen, phosphorus, potassium, and carbon content
- **Quality Scoring**: Automated calculation of soil quality scores (0-100) based on optimal ranges
- **Verified Assessments**: Only registered verifiers can submit soil assessments
- **Time-Bounded Validity**: Assessments expire after 24 hours to ensure freshness

### 👨‍🔬 Verifier Network
- **Staked Verification**: Verifiers must stake SOIL tokens to participate
- **Reputation System**: Track verifier performance and build reputation scores
- **Decentralized Network**: Multiple independent verifiers ensure assessment integrity

### 🏆 Rewards & Incentives
- **Sustainability Rewards**: Earn SOIL tokens based on soil quality scores and farm area
- **Performance-Based**: Higher quality scores yield better rewards
- **Area Multiplier**: Larger sustainable farms earn proportionally more rewards

### 💚 Carbon Credit Marketplace
- **Automatic Generation**: Carbon credits generated based on soil quality and carbon content
- **Dynamic Pricing**: Farmers can set their own carbon credit prices
- **Tradeable Assets**: Carbon credits can be tracked and transferred
- **Environmental Impact**: Direct connection between soil health and carbon sequestration

### 💰 SOIL Token Economics
- **Native Token**: SOIL tokens power the entire ecosystem
- **Initial Distribution**: 1,000,000 SOIL tokens with 6 decimal places
- **Reward Pool**: 10% of total supply dedicated to sustainability rewards
- **Staking Mechanism**: Verifiers stake tokens to participate in the network

## 📊 Technical Specifications

### Smart Contract Architecture

**Core Data Structures:**
- **Farms**: GPS location, area, owner, assessment history, carbon credits earned
- **Assessments**: Complete soil analysis with scientific measurements and quality scores
- **Verifiers**: Staked participants with reputation tracking
- **Carbon Credits**: Marketplace data with pricing and availability
- **Token Balances**: Native SOIL token management

**Key Constants:**
- Minimum verifier stake: 10,000 SOIL tokens
- Assessment validity: 144 blocks (~24 hours)
- Base reward rate: 100 SOIL per quality point per hectare
- Carbon credit multiplier: 50x quality score and area

### Soil Quality Scoring Algorithm

The system uses a comprehensive scoring algorithm that evaluates:

1. **pH Level (20 points max)**: Optimal range 6.0-7.5
2. **Organic Matter (20 points max)**: Target >3%
3. **Nitrogen (20 points max)**: Optimal 20-50 PPM
4. **Phosphorus (20 points max)**: Optimal 15-40 PPM
5. **Potassium (10 points max)**: Optimal 150-300 PPM
6. **Carbon Content (10 points max)**: Target >2%

**Total Score**: 0-100 points determining reward eligibility

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm for testing
- Stacks wallet for mainnet deployment

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd soilfi

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Local Development

```bash
# Start Clarinet console
clarinet console

# Deploy contracts locally
::deploy_contracts

# Interact with contracts
(contract-call? .soil-quality-token register-farm 40123456 -74654321 u100)
```

## 📖 Usage Guide

### For Farmers

**1. Register Your Farm**
```clarity
(contract-call? .soil-quality-token register-farm 
    40123456    ;; Latitude * 1,000,000
    -74654321   ;; Longitude * 1,000,000
    u100        ;; Area in hectares
)
```

**2. Get Soil Assessment**
- Contact a registered verifier
- Provide soil samples following standard protocols
- Verifier submits assessment on-chain

**3. Claim Rewards**
```clarity
(contract-call? .soil-quality-token claim-sustainability-reward 
    u1   ;; Farm ID
    u1   ;; Assessment ID
)
```

**4. Manage Carbon Credits**
```clarity
(contract-call? .soil-quality-token set-carbon-credit-price 
    u1      ;; Farm ID
    u2000   ;; Price per credit in SOIL tokens
)
```

### For Verifiers

**1. Register as Verifier**
```clarity
(contract-call? .soil-quality-token register-verifier 
    u50000  ;; Stake amount (minimum 10,000 SOIL)
)
```

**2. Submit Soil Assessment**
```clarity
(contract-call? .soil-quality-token submit-soil-assessment 
    u1      ;; Farm ID
    u675    ;; pH level * 100 (6.75)
    u350    ;; Organic matter * 100 (3.5%)
    u30     ;; Nitrogen level PPM
    u25     ;; Phosphorus level PPM
    u200    ;; Potassium level PPM
    u250    ;; Carbon content * 100 (2.5%)
)
```

## 🔍 Read-Only Functions

### Token Information
```clarity
;; Get token details
(contract-call? .soil-quality-token get-token-info)

;; Check balance
(contract-call? .soil-quality-token get-balance 'SP2C2YFP12AJZB4MABJBAJ55XECVS7E4PMMZ89YZR)
```

### Farm Data
```clarity
;; Get farm information
(contract-call? .soil-quality-token get-farm-info u1)

;; Get farm by owner
(contract-call? .soil-quality-token get-farm-by-owner 'SP2C2YFP12AJZB4MABJBAJ55XECVS7E4PMMZ89YZR)
```

### Assessment Data
```clarity
;; Get assessment details
(contract-call? .soil-quality-token get-assessment-info u1)

;; Check reward claim status
(contract-call? .soil-quality-token get-reward-claim-status u1 u1)
```

### System Statistics
```clarity
;; Get contract statistics
(contract-call? .soil-quality-token get-contract-stats)
```

## 📈 Economic Model

### Token Distribution
- **Total Supply**: 1,000,000 SOIL tokens
- **Reward Pool**: 100,000 SOIL (10%)
- **Initial Farmer Bonus**: 10,000 SOIL per registered farm
- **Contract Owner**: Remaining supply for ecosystem development

### Reward Calculation
```
Reward = Quality Score × Farm Area × Base Rate (100)
Carbon Credits = (Quality Score × Farm Area × 50) ÷ 100
```

### Example Scenarios

**High-Quality 10 Hectare Farm (Score: 85)**
- Sustainability Reward: 85 × 10 × 100 = 85,000 SOIL
- Carbon Credits Generated: (85 × 10 × 50) ÷ 100 = 425 credits

**Medium-Quality 5 Hectare Farm (Score: 60)**
- Sustainability Reward: 60 × 5 × 100 = 30,000 SOIL
- Carbon Credits Generated: (60 × 5 × 50) ÷ 100 = 150 credits

## 🛡️ Security Features

### Access Control
- Farm ownership verification for reward claims
- Verifier registration requirements with staking
- Time-bound assessment validity
- Double-claim prevention

### Data Integrity
- Immutable assessment records
- GPS coordinate validation
- Quality score bounds checking
- Reputation-based verifier system

### Economic Security
- Staked verifiers with reputation at risk
- Minimum stake requirements
- Reward pool management
- Token balance verification

## 📋 Error Handling

The contract includes comprehensive error handling:

- `ERR-UNAUTHORIZED (100)`: Access denied
- `ERR-INVALID-AMOUNT (101)`: Invalid quantity
- `ERR-INSUFFICIENT-BALANCE (102)`: Not enough tokens
- `ERR-ALREADY-REGISTERED (103)`: Duplicate registration
- `ERR-NOT-REGISTERED (104)`: Entity not found
- `ERR-INVALID-COORDINATES (105)`: GPS coordinates out of range
- `ERR-ASSESSMENT-NOT-FOUND (106)`: Assessment doesn't exist
- `ERR-ASSESSMENT-EXPIRED (107)`: Assessment too old
- `ERR-INVALID-SCORE (108)`: Quality score out of range
- `ERR-REWARD-ALREADY-CLAIMED (109)`: Reward already claimed
- `ERR-INSUFFICIENT-STAKE (110)`: Verifier stake too low

## 🔬 Testing

The project includes comprehensive test coverage:

```bash
# Run all tests
npm test

# Run specific test file
npx vitest tests/soil-quality-token.test.ts
```

## 🌍 Environmental Impact

SoilFi directly contributes to environmental sustainability by:

- **Incentivizing Soil Health**: Rewards farmers for maintaining healthy soil ecosystems
- **Carbon Sequestration**: Direct measurement and rewarding of carbon content in soil
- **Sustainable Practices**: Economic motivation for organic farming and regenerative agriculture
- **Data Collection**: Building a decentralized database of global soil health metrics
- **Market Mechanisms**: Creating liquid markets for environmental goods

## 📊 Roadmap

### Phase 1: Core Platform ✅
- Smart contract development
- Basic farm registration and assessment
- Token economics implementation

### Phase 2: Enhanced Features (Upcoming)
- Multi-verifier consensus mechanisms
- Advanced soil health metrics
- Integration with IoT sensors
- Mobile application for farmers

### Phase 3: Ecosystem Expansion (Future)
- Cross-chain integration
- Traditional carbon market bridges
- Insurance products for soil health
- Corporate sustainability partnerships

## 🤝 Contributing

We welcome contributions to improve SoilFi! Please:

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License. See LICENSE file for details.

## 📞 Contact & Support

- **GitHub**: [SoilFi Repository](https://github.com/soilfi)
- **Documentation**: [docs.soilfi.org](https://docs.soilfi.org)
- **Community**: [Discord](https://discord.gg/soilfi)
- **Email**: support@soilfi.org

---

**Built with 💚 for a sustainable future**

*SoilFi: Where healthy soil meets healthy economics*