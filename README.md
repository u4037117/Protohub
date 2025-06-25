# 🚀 Protohub - Protocol Indexing DAO

> 📋 Track, document, and govern emerging blockchain protocols through decentralized community collaboration

## 🌟 Overview

Protohub is a decentralized autonomous organization (DAO) built on Stacks that enables the community to discover, document, and verify emerging blockchain protocols. Users can submit protocols, vote on their validity, create governance proposals, and build reputation through meaningful contributions.

## ✨ Features

### 🔍 Protocol Discovery
- **Submit Protocols**: Add new blockchain protocols with detailed information
- **Categorization**: Organize protocols by category and tags
- **Community Verification**: Stake-weighted voting system for protocol validation

### 🗳️ Governance System
- **DAO Proposals**: Create and vote on governance proposals
- **Stake-based Voting**: Voting power proportional to staked STX tokens
- **Reputation System**: Earn reputation through quality contributions

### 📊 Community Features
- **Protocol Reviews**: Rate and review protocols (1-5 stars)
- **User Reputation**: Track contribution quality and activity
- **Staking Mechanism**: Stake STX tokens to participate in governance

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- STX tokens for staking and participation

### Installation

```bash
git clone <repository-url>
cd protohub
clarinet check
```

## 📖 Usage Guide

### 1. 💰 Stake Tokens
Before participating, you need to stake STX tokens:

```clarity
(contract-call? .protohub stake-tokens u1000000)
```

### 2. 📝 Submit a Protocol
Add a new protocol to the index:

```clarity
(contract-call? .protohub submit-protocol 
  "Awesome Protocol" 
  "A revolutionary DeFi protocol" 
  "DeFi" 
  "https://awesome-protocol.com" 
  "https://github.com/awesome-protocol"
  (list "defi" "yield" "staking")
)
```

### 3. 🗳️ Vote on Protocols
Vote to verify or reject submitted protocols:

```clarity
(contract-call? .protohub vote-protocol u1 true u500000)
```

### 4. 💡 Create Governance Proposals
Submit proposals for DAO governance:

```clarity
(contract-call? .protohub create-proposal 
  "Increase minimum stake requirement" 
  "Proposal to increase minimum stake to 2M STX for better governance" 
  "governance"
)
```

### 5. ⭐ Review Protocols
Add reviews and ratings for protocols:

```clarity
(contract-call? .protohub add-protocol-review 
  u1 
  u5 
  "Excellent protocol with innovative features and strong community"
)
```

## 🔧 Contract Functions

### Public Functions
- `stake-tokens` - Stake STX tokens to participate
- `submit-protocol` - Submit a new protocol
- `vote-protocol` - Vote on protocol verification
- `verify-protocol` - Admin function to verify protocols
- `create-proposal` - Create governance proposals
- `vote-proposal` - Vote on governance proposals
- `add-protocol-review` - Add protocol reviews
- `unstake-tokens` - Withdraw staked tokens

### Read-Only Functions
- `get-protocol` - Get protocol details
- `get-user-stake` - Check user's staked amount

