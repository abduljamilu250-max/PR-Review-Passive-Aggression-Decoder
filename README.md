# PR-Review-Passive-Aggression-Decoder

A smart contract system that decodes the hidden meanings behind code review comments and quantifies the quality of pull request reviews.

## Overview

The PR-Review-Passive-Aggression-Decoder is a blockchain-based analytics platform built on the Stacks blockchain using Clarity smart contracts. It provides transparent, immutable metrics for understanding code review dynamics in software development teams.

## Purpose

This system addresses two critical aspects of code review culture:

1. **Comment Quality Analysis**: Distinguishes between superficial nitpicking and substantive technical feedback
2. **Review Thoroughness Tracking**: Measures the actual effort behind approval decisions

## Smart Contracts

### 1. Nitpick-to-Actual-Issue-Ratio Contract

This contract analyzes and tracks the balance between trivial style comments (bikeshedding) and meaningful technical feedback in code reviews.

**Key Features:**
- Records individual review comments with categorization (nitpick vs. substantial issue)
- Calculates ratios for reviewers and pull requests
- Maintains historical metrics for trend analysis
- Provides reputation scoring based on review quality

### 2. LGTM-Rubber-Stamp-Guilt-Coefficient Contract

This contract measures review thoroughness by tracking the time and depth of code review before approval.

**Key Features:**
- Records review sessions with timestamps and metrics
- Tracks scroll depth, time spent, and files examined
- Calculates guilt coefficients for superficial approvals
- Maintains reviewer credibility scores

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet
- **Version Control**: Git/GitHub

## Project Structure

```
PR-Review-Passive-Aggression-Decoder/
├── contracts/
│   ├── nitpick-to-actual-issue-ratio.clar
│   └── lgtm-rubber-stamp-guilt-coefficient.clar
├── tests/
│   ├── nitpick-to-actual-issue-ratio_test.ts
│   └── lgtm-rubber-stamp-guilt-coefficient_test.ts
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

- [Clarinet](https://docs.hiro.so/clarinet) installed
- Node.js and npm (for testing)
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/abduljamilu250-max/PR-Review-Passive-Aggression-Decoder.git

# Navigate to project directory
cd PR-Review-Passive-Aggression-Decoder

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Development

```bash
# Check all contracts
clarinet check

# Run Clarinet console for interactive testing
clarinet console

# Deploy to devnet
clarinet integrate
```

## Contract Interactions

### Nitpick-to-Actual-Issue-Ratio

**Submit a review comment:**
```clarity
(contract-call? .nitpick-to-actual-issue-ratio submit-comment 
  "PR-123" 
  "Consider using const instead of let" 
  true)
```

**Get reviewer stats:**
```clarity
(contract-call? .nitpick-to-actual-issue-ratio get-reviewer-stats tx-sender)
```

### LGTM-Rubber-Stamp-Guilt-Coefficient

**Record a review session:**
```clarity
(contract-call? .lgtm-rubber-stamp-guilt-coefficient record-review 
  "PR-456" 
  u300 
  u75 
  u8)
```

**Check guilt coefficient:**
```clarity
(contract-call? .lgtm-rubber-stamp-guilt-coefficient calculate-guilt-score 
  "PR-456" 
  tx-sender)
```

## Use Cases

1. **Team Metrics**: Understand review culture and identify improvement areas
2. **Performance Reviews**: Objective data for evaluating reviewer contributions
3. **Process Improvement**: Identify patterns of superficial vs. thorough reviews
4. **Gamification**: Encourage high-quality reviews through transparent scoring
5. **Trust Scoring**: Build reputation systems for open-source contributors

## Data Privacy

All data is stored on-chain and publicly accessible. This system is designed for transparency in professional software development contexts. Consider privacy implications before deployment in sensitive environments.

## Contributing

This is an experimental project demonstrating blockchain-based code review analytics. Contributions, suggestions, and discussions are welcome.

## License

MIT License - See LICENSE file for details

## Acknowledgments

Inspired by the universal experience of code reviews that range from insightful to performative.

## Disclaimer

This project is for educational and experimental purposes. The metrics provided should supplement, not replace, human judgment in evaluating code review quality.

---

**Built with Clarity on Stacks** | **Powered by Clarinet**
