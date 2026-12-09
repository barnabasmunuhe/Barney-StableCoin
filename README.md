# Barney StableCoin — Overcollateralized Stablecoin Protocol

[![Solidity](https://img.shields.io/badge/Solidity-0.8.38-blue)](https://soliditylang.org/)
[![Framework](https://img.shields.io/badge/Framework-Foundry-orange)](https://book.getfoundry.sh/)
[![Oracle](https://img.shields.io/badge/Oracle-Chainlink-blue)](https://chain.link/)
[![Network](https://img.shields.io/badge/Network-Sepolia-purple)](https://sepolia.etherscan.io/)
[![Token Standard](https://img.shields.io/badge/Token-ERC--20-green)](https://ethereum.org/en/developers/docs/standards/tokens/erc-20/)

> **Experimental testnet protocol:** An overcollateralized, USD-pegged stablecoin system featuring multi-asset collateral, Chainlink price feeds, controlled token issuance, automated liquidation, protocol-owned reserve management and explicit bad-debt accounting.

Barney StableCoin (BSC) is a decentralized stablecoin protocol built with Solidity and Foundry. It enables users to mint a USD-pegged ERC-20 token against supported crypto collateral while enforcing collateralization requirements, debt accounting and liquidation mechanisms on-chain.

The protocol separates token functionality, collateral management and oracle operations through three core components:

- **BarneyStableCoin:** The ERC-20 stablecoin with capped supply, role-based access control, delayed default-admin transfer and granular emergency pause functionality.
- **CoinEngine:** The collateral management, borrowing, repayment, liquidation and accounting engine.
- **OracleLib:** Chainlink price-feed integration and validation.

The broader Barney ecosystem also envisions **Barney Guardian**, a governance and protocol safety layer inspired by established DeFi safety mechanisms.

**Network:** Ethereum Sepolia Testnet  
**Stablecoin:** BarneyStableCoin (BSC)  
**Chain ID:** 11155111

📄 **Technical Whitepaper:** [Barney StableCoin Technical Whitepaper](docs/whitepaper/Barney_StableCoin_Technical_Whitepaper_Polished.pdf)

---

## Table of Contents

- [Overview](#overview)
- [Why It Matters](#why-it-matters)
- [Protocol at a Glance](#protocol-at-a-glance)
- [Development and Production Status](#development-and-production-status)
- [Architecture](#architecture)
- [Core Components](#core-components)
- [Stablecoin Token Design](#stablecoin-token-design)
- [Functional Scope](#functional-scope)
- [Protocol Lifecycle](#protocol-lifecycle)
- [Core Financial Flows](#core-financial-flows)
- [Liquidation and Risk Management](#liquidation-and-risk-management)
- [Reserve and Bad-Debt Accounting](#reserve-and-bad-debt-accounting)
- [Oracle Integration and Price Safety](#oracle-integration-and-price-safety)
- [Security Architecture](#security-architecture)
- [Protocol Invariants](#protocol-invariants)
- [Getting Started](#getting-started)
- [Running Tests](#running-tests)
- [Deployment](#deployment)
- [Existing Sepolia Deployment](#existing-sepolia-deployment)
- [Barney Guardian](#barney-guardian)
- [Development Roadmap](#development-roadmap)
- [Production Hardening Checklist](#production-hardening-checklist)
- [Repository Structure](#repository-structure)
- [References](#references)
- [License](#license)

---

## Overview

Barney StableCoin implements an overcollateralized stablecoin system centered around an ERC-20 token and a dedicated collateral management engine.

The protocol is designed around the following engineering principles:

- Multi-asset crypto collateral.
- USD-denominated collateral valuation.
- Chainlink price-feed integration.
- Collateralized BSC issuance and repayment.
- Health-factor enforcement.
- Automated liquidation mechanisms.
- Protocol-owned reserve accounting.
- Explicit bad-debt recognition.
- Controlled token issuance and burning.
- Role-based access control.
- Emergency intervention capabilities.
- Stateful fuzz and invariant testing.

### Why It Matters

Stablecoin protocols must maintain consistency between collateral, outstanding debt, token supply and liquidation mechanisms.

This project explores three fundamental engineering concerns:

1. **Collateral solvency:** How does the protocol ensure issued stablecoins are adequately collateralized?
2. **Risk enforcement:** How are unhealthy positions identified and liquidated?
3. **Accounting integrity:** How are reserves and unrecovered debt tracked without silently losing accounting consistency?

It also addresses the security of token administration, privileged operations and emergency intervention.

The objective is to demonstrate practical stablecoin engineering, DeFi risk management and security-conscious smart-contract development.

## Protocol at a Glance

| Parameter | Configuration |
|---|---|
| Stablecoin | BarneyStableCoin (BSC) |
| Token standard | ERC-20 |
| Accounting currency | USD |
| Maximum token supply | 10,000,000 BSC |
| Collateral | WETH and BTC-like test mock |
| Oracle | Chainlink Price Feeds |
| Liquidation threshold | 55% |
| Liquidation bonus | 10% |
| Network | Ethereum Sepolia |
| Chain ID | 11155111 |
| Compiler | Solidity 0.8.38 |
| Framework | Foundry |
| BarneyStableCoin unit tests | 63 passing |
| Independent security audit | Not completed |

The parameters above describe the current documented design. They should not be interpreted as proof that every parameter has been independently validated or that the protocol is production-ready.

## Development and Production Status

Barney StableCoin is an experimental testnet engineering project undergoing security hardening.

### Implemented

- ERC-20 stablecoin implementation.
- Role-based token access control.
- Dedicated minting, burning and pausing roles.
- Maximum supply enforcement of 10 million BSC.
- Delayed, two-step default-admin transfer using `AccessControlDefaultAdminRules`.
- Emergency pause functionality using `Pausable` with a custom granular ERC-20 pause policy.
- During a pause, ordinary transfers and minting are blocked while authorized burner recovery transfers and burns remain permitted.
- Removal of allowance-based `burnFrom()` functionality.
- 63 passing BarneyStableCoin unit tests covering token access control, supply cap, transfers, burning, pause behavior, role revocation and administrative handover.
- Collateralized issuance and repayment architecture.
- Chainlink oracle integration.
- Liquidation and reserve accounting architecture.

### In Progress

- Finalization and testing of the administrative authority model and Timelock governance integration.
- Deployment and verification of governance and emergency multisigs.
- Final role handover and emergency-control permissions.
- CoinEngine integration with the new token roles.
- Borrow-cap implementation and risk configuration review.
- Deployment script and network configuration updates.
- Re-enabling and updating affected deployment and test contracts.
- Full regression, fuzz and invariant testing.
- Static analysis and adversarial security review.
- New Sepolia deployment and verification.

### Not Yet Completed

- Independent third-party security audit.
- Formal verification.
- Production mainnet deployment.
- Integrated Barney Guardian governance and Safety Module.

The existing Sepolia deployment represents an earlier version of the protocol. It does not automatically include the updated token architecture.

The new architecture must be fully integrated, tested and deployed separately.

The BTC-like collateral token is an eight-decimal test ERC-20 mock. It is not canonical WBTC and is not backed by Bitcoin.

---

## Architecture

The protocol separates token issuance, collateral management and oracle operations.

```mermaid
flowchart TD
    U[User] --> W[Wallet]
    W --> E[CoinEngine]

    C1[WETH] --> E
    C2[BTC Mock] --> E

    O1[ETH/USD Feed] --> L[OracleLib]
    O2[BTC/USD Feed] --> L
    L --> E

    E -->|Authorized Mint / Burn| B[BarneyStableCoin]
    E --> R[Reserve and Bad-Debt Accounting]

    A[Multisig Governance] --> T[Timelock Controller]
    T -.->|Administrative Authority| B
    P[Emergency Security Multisig] -.->|Emergency Pause| B

    G[Barney Guardian]
    G -.->|Proposed Future Integration| E
