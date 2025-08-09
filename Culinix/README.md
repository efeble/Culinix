# Culinix Smart Contract

A blockchain-based culinary education platform built on the Stacks blockchain using Clarity smart contract language. This contract enables chefs to enroll, track recipe mastery, earn certificates, and collect flavor tokens in a gamified learning environment.

## 🍳 Overview

The Culinary Academy Smart Contract creates a decentralized platform where:
- Aspiring chefs can enroll and create profiles
- Recipe mastery is tracked with difficulty levels and progression
- Certificates are awarded for skill achievements
- Flavor tokens serve as a reward mechanism
- Administrative controls ensure platform integrity

## 📋 Features

### Core Functionality
- **Chef Enrollment**: Register with a unique chef name and profile
- **Recipe Mastery Tracking**: Monitor progress across different recipes with difficulty scaling
- **Certificate System**: Award and track culinary achievements
- **Token Economy**: Mint and manage flavor tokens as rewards
- **Administrative Controls**: Head chef oversight and management tools

### Security Features
- Comprehensive input validation
- Principal-based authentication
- Error handling with descriptive constants
- Anti-duplicate protections
- Administrative authorization checks

## 🏗️ Contract Architecture

### Constants
```clarity
HEAD-CHEF: tx-sender          # Contract deployer with admin privileges
ERR-* constants               # Error codes for various failure scenarios
```

### Data Structures

#### Chef Profiles
```clarity
{
  chef-name: string-ascii 50,    # Chef's display name
  total-stars: uint,             # Accumulated star rating
  culinary-rank: uint,           # Current skill rank
  recipes-mastered: uint         # Number of recipes completed
}
```

#### Recipe Mastery
```clarity
{
  current-difficulty: uint,      # Recipe difficulty level (1-99)
  mastery-level: uint,          # Progress percentage (0-100)
  perfected: bool               # True when mastery-level reaches 100
}
```

#### Culinary Certificates
```clarity
{
  certificate-name: string-ascii 100,      # Certificate title
  skills-description: string-ascii 255,   # Detailed skill description
  star-value: uint,                       # Stars awarded for this certificate
  awarded-at: uint                        # Block height when awarded
}
```

## 🔧 Public Functions

### Chef Management

#### `enroll-chef`
```clarity
(enroll-chef (chef-name (string-ascii 50)))
```
**Purpose**: Register a new chef in the academy
**Validation**: 
- Name must be 3-50 characters
- Chef cannot already be enrolled
**Returns**: `(ok true)` on success

#### `update-recipe-mastery`
```clarity
(update-recipe-mastery (recipe-id uint) (current-difficulty uint) (mastery-level uint))
```
**Purpose**: Update progress on a specific recipe
**Validation**:
- Recipe ID must be < 1,000,000
- Difficulty must be 1-99
- Mastery level must be 0-100
**Effects**: Updates recipe progress and increments recipes mastered count

### Achievement System

#### `award-certificate`
```clarity
(award-certificate (certificate-id uint) (certificate-name (string-ascii 100)) 
                   (skills-description (string-ascii 255)) (star-value uint))
```
**Purpose**: Award a certificate to the calling chef
**Validation**:
- Certificate name: 1-100 characters
- Skills description: 1-255 characters
- Star value must be > 0
- Certificate ID must not already exist for this chef
**Effects**: Creates certificate record and adds stars to chef's total

### Token Management

#### `mint-flavor-tokens`
```clarity
(mint-flavor-tokens (amount uint))
```
**Purpose**: Create flavor tokens for the calling chef
**Validation**: Amount must be > 0
**Effects**: Adds tokens to chef's balance

### Administrative Functions

#### `admin-reset-chef-progress`
```clarity
(admin-reset-chef-progress (chef principal))
```
**Purpose**: Reset a chef's progress (HEAD-CHEF only)
**Authorization**: Only contract deployer can execute
**Effects**: Completely removes chef profile

## 📖 Read-Only Functions

### Data Retrieval

#### `get-chef-profile`
```clarity
(get-chef-profile (chef principal))
```
**Returns**: Complete chef profile or `none` if not enrolled

#### `get-recipe-progress`
```clarity
(get-recipe-progress (chef principal) (recipe-id uint))
```
**Returns**: Recipe mastery details for specific chef and recipe

#### `get-chef-certificates`
```clarity
(get-chef-certificates (chef principal))
```
**Returns**: List of up to 5 certificates (certificate IDs 1-5)

#### `get-flavor-token-balance`
```clarity
(get-flavor-token-balance (chef principal))
```
**Returns**: Current flavor token balance for specified chef

## ⚠️ Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u1 | ERR-NOT-AUTHORIZED | Caller lacks required permissions |
| u2 | ERR-INVALID-CHEF | Chef not found or invalid |
| u3 | ERR-INSUFFICIENT-STARS | Not enough stars for operation |
| u4 | ERR-RECIPE-NOT-FOUND | Specified recipe doesn't exist |
| u5 | ERR-CERTIFICATE-EXISTS | Certificate already awarded |
| u6 | ERR-CERTIFICATE-NOT-FOUND | Certificate doesn't exist |
| u7 | ERR-INVALID-INPUT | Input parameters are invalid |

## 🚀 Getting Started

### Prerequisites
- Stacks wallet with STX for transaction fees
- Access to a Stacks blockchain node or testnet

### Deployment
1. Deploy the contract to Stacks blockchain
2. The deploying address becomes the HEAD-CHEF
3. Contract is ready for chef enrollment

### Usage Flow
1. **Enrollment**: Call `enroll-chef` with your desired chef name
2. **Learning**: Use `update-recipe-mastery` to track recipe progress
3. **Achievement**: Award yourself certificates with `award-certificate`
4. **Rewards**: Mint flavor tokens with `mint-flavor-tokens`
5. **Tracking**: Use read-only functions to monitor progress

## 🛡️ Security Considerations

### Input Validation
- All string inputs have length constraints
- Numeric inputs have range validations
- Principal validation prevents unauthorized actions

### Access Control
- Administrative functions restricted to HEAD-CHEF
- Self-service model: chefs manage their own progress
- No external dependencies or oracle calls

### Data Integrity
- Duplicate prevention for certificates
- Immutable certificate records with block height timestamps
- Consistent state updates across related data structures

## 📊 Limitations

- Certificate retrieval limited to IDs 1-5
- Recipe IDs capped at < 1,000,000
- No built-in recipe definition system
- Self-reporting model (chefs update their own progress)
- No token transfer functionality between chefs

## 🔮 Future Enhancements

- **Recipe Registry**: On-chain recipe definitions and requirements
- **Peer Validation**: Chef-to-chef skill verification
- **Token Trading**: Transfer flavor tokens between participants
- **Advanced Certificates**: Multi-level certification paths
- **Leaderboards**: Ranking systems and competitions
- **Integration APIs**: External platform connectivity