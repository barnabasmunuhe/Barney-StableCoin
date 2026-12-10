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
- Emergency pause functionality using `Pausable` with a custom granular ERC-20 pause policy.
- During a pause, ordinary transfers and minting are blocked while authorized burner recovery transfers and burns remain permitted.
- Removal of allowance-based `burnFrom()` functionality.
- Delayed, two-step default-admin transfer using `AccessControlDefaultAdminRules`.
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
```

*The multisig, timelock and emergency security relationships represent the intended administrative architecture. They must be implemented and verified before being treated as active protocol controls. Barney Guardian remains a future integration.*

### Architecture Boundaries

- **BarneyStableCoin:** ERC-20 token with controlled issuance, burning, supply limits and emergency controls.
- **CoinEngine:** Enforces collateral, debt, health-factor, borrowing, liquidation and accounting rules.
- **OracleLib:** Provides Chainlink price-feed reading and validation functionality.
- **Chainlink:** Supplies external collateral price observations.
- **BarneyTimelock:** An OpenZeppelin `TimelockController` extension for delayed governance execution; deployment and role integration remain pending.
- **Multisig:** Intended to authorize privileged governance operations.
- **Emergency Security Multisig:** Intended to exercise emergency pause authority.
- **Barney Guardian:** Proposed future governance and protocol safety layer.

The smart contracts are authoritative for collateral balances, debt and protocol state.

## Core Components

### BarneyStableCoin.sol

The protocol's ERC-20 stablecoin.

Responsibilities:

- ERC-20 token implementation.
- Controlled minting and burning.
- Role-based access control.
- Maximum supply enforcement.
- Emergency pause functionality.
- Integration with CoinEngine.

### CoinEngine.sol

The core collateral and debt management contract.

Responsibilities:

- Collateral deposits and redemption.
- BSC minting and repayment.
- USD collateral valuation.
- Health-factor calculations.
- Borrowing constraint enforcement.
- Liquidation execution.
- Reserve accounting.
- Bad-debt recognition.

### BarneyTimelock.sol

An extension of OpenZeppelin's `TimelockController`. It supports configured proposers and executors, and grants `CANCELLER_ROLE` to designated emergency cancellers. Its deployment and integration with the token's default administrator are still pending.

### OracleLib.sol

The Chainlink oracle integration library.

Responsibilities:

- Reading Chainlink price feeds.
- Oracle response validation.
- Price decimal normalization.
- Collateral valuation support.

### HelperConfig.s.sol

Provides network-specific deployment configuration, including collateral token addresses and corresponding price feeds.

### DeployBSC.s.sol

Responsible for deploying the protocol contracts and establishing their required permissions and administrative relationships.

The deployment script is being updated to support the new token constructor, role assignments and intended administrative architecture.

---

## Stablecoin Token Design

BarneyStableCoin uses OpenZeppelin's ERC-20 implementation and security extensions.

### Token Parameters

| Parameter | Value |
|---|---|
| Name | BarneyStableCoin |
| Symbol | BSC |
| Standard | ERC-20 |
| Decimals | 18 |
| Maximum supply | 10,000,000 BSC |
| Access control | OpenZeppelin AccessControlDefaultAdminRules |
| Supply enforcement | ERC20Capped |
| Emergency pause primitive | OpenZeppelin Pausable with custom ERC-20 update policy |
| Default-admin transfer | Two-step transfer with a 2-day delay |

### Role-Based Access Control

The token introduces four distinct permission roles.

| Role | Responsibility |
|---|---|
| `DEFAULT_ADMIN_ROLE` | Administers token permissions and privileged role assignments |
| `MINTER_ROLE` | Authorizes token issuance |
| `BURNER_ROLE` | Authorizes token destruction |
| `PAUSER_ROLE` | Authorizes emergency pausing |

The intended permission assignments are:

- **CoinEngine:** `MINTER_ROLE` and `BURNER_ROLE`.
- **Emergency Security Multisig:** `PAUSER_ROLE`.
- **Timelock Controller:** `DEFAULT_ADMIN_ROLE`.

These assignments must be established and verified through the final deployment process.

### Maximum Supply

The token enforces a hard maximum supply of:

**10,000,000 BSC**

The cap is enforced at the token-contract level using OpenZeppelin's `ERC20Capped`.

Even an authorized minter cannot mint beyond the configured maximum supply.

The token supply cap is distinct from the CoinEngine borrowing cap.

- **Supply cap:** Maximum BSC that can ever exist.
- **Borrow cap:** Maximum amount the protocol permits users to borrow under its risk policy.

### Controlled Burning

Token burning is restricted to `BURNER_ROLE`.

The previous allowance-based `burnFrom()` mechanism has been removed.

The intended design is for CoinEngine to receive BSC during repayment or liquidation and invoke the token's authorized burn function.

### Emergency Pause

The token supports emergency pausing through `PAUSER_ROLE`, using OpenZeppelin's `Pausable` primitive and a custom `_update()` policy.

While paused:

- Ordinary ERC-20 transfers are blocked.
- Ordinary `transferFrom()` operations are blocked.
- Minting is blocked.
- An account with `BURNER_ROLE` may receive tokens through the designated recovery-transfer path.
- An account with `BURNER_ROLE` may burn tokens from its own balance.
- A burner cannot use the exception to transfer tokens to an unrelated third party.

This policy is intended to preserve critical repayment and liquidation burn paths while restricting ordinary token movement. The token-level exception trusts the `BURNER_ROLE` holder; it does not independently prove that a transfer was initiated by a specific CoinEngine repayment or liquidation function. The CoinEngine integration and privileged burner trust boundary therefore require dedicated review and integration tests.

---

## Functional Scope

| Capability | Description |
|---|---|
| Collateral deposits | Accepts supported ERC-20 collateral |
| Stablecoin issuance | Mints BSC against eligible collateral |
| Debt repayment | Burns BSC and reduces outstanding debt |
| Collateral redemption | Withdraws eligible collateral |
| USD valuation | Uses Chainlink price feeds |
| Health factor | Evaluates collateralization risk |
| Borrow caps | Limits protocol borrowing exposure |
| Liquidation | Recovers collateral against eligible debt |
| Reserve accounting | Tracks protocol-owned collateral |
| Bad-debt recognition | Records unrecovered debt |
| Access control | Restricts privileged token operations |
| Emergency pause | Provides emergency intervention |
| Accounting views | Exposes collateral, debt and reserve data |

## Protocol Lifecycle

The protocol follows a collateralized issuance lifecycle.

1. **Deposit:** Users deposit supported collateral into CoinEngine.
2. **Valuation:** Collateral is valued using configured Chainlink USD feeds.
3. **Risk assessment:** CoinEngine evaluates collateralization and borrowing constraints.
4. **Mint:** Eligible users mint BSC against their collateral positions.
5. **Repayment:** Users repay outstanding debt through CoinEngine.
6. **Burn:** Authorized token burning reduces the corresponding BSC supply.
7. **Redemption:** Eligible collateral can be withdrawn subject to risk constraints.
8. **Liquidation:** Unhealthy positions can be liquidated to recover outstanding debt.
9. **Accounting:** Reserves and recognized bad debt are maintained separately.

## Core Financial Flows

### Collateral Deposit and Valuation

Users deposit supported ERC-20 assets into CoinEngine.

The engine records collateral balances and obtains USD-denominated values through OracleLib.

The protocol accounts for different token decimal configurations:

- WETH: 18 decimals.
- BTC mock: 8 decimals.

### Stablecoin Minting

Users request BSC issuance against deposited collateral.

CoinEngine:

1. Retrieves the user's collateral balances.
2. Calculates total collateral value.
3. Evaluates outstanding debt.
4. Calculates the resulting health factor.
5. Enforces applicable collateralization constraints.
6. Enforces borrowing limits.
7. Mints BSC when the position satisfies protocol requirements.

### Repayment and Burning

Users repay outstanding BSC debt through CoinEngine.

The intended repayment mechanism transfers BSC to CoinEngine, invokes its authorized burn function and updates outstanding debt and recognized bad-debt accounting.

Repayment should remain possible for underwater positions, subject to the final emergency-control policy.

### Collateral Redemption

Users can redeem eligible collateral when the resulting position satisfies the protocol's applicable risk constraints.

The engine maintains accounting consistency across user collateral and protocol reserves.

---

## Liquidation and Risk Management

The protocol uses a health-factor mechanism to evaluate collateralized positions.

Conceptually:

```text
Health Factor = Adjusted Collateral Value / Outstanding Debt
```

Positions crossing the configured liquidation boundary become eligible for liquidation.

| Parameter | Value |
|---|---:|
| Liquidation threshold | 55% |
| Liquidation bonus | 10% |

Liquidation allows eligible participants to repay outstanding debt in exchange for collateral and an incentive.

The mechanism is designed to reduce protocol exposure to undercollateralized positions.

Borrow caps and collateral-specific risk parameters must be enforced independently of the token's maximum supply.

## Reserve and Bad-Debt Accounting

The protocol distinguishes between:

- User collateral.
- Protocol-owned reserve collateral.
- Outstanding debt.
- Recognized bad debt.

When collateral is exhausted and debt remains unrecovered, the engine records the residual amount as recognized bad debt.

Reserve balances and bad-debt records are tracked separately.

The protocol follows a retained protocol-owned reserve model for reserve and bad-debt accounting.

The configured treasury/bad-debt sink is not a governance mechanism and is not Barney Guardian.

## Oracle Integration and Price Safety

The protocol uses Chainlink AggregatorV3 price feeds for collateral valuation.

### Sepolia Price Feeds

| Feed | Address |
|---|---|
| ETH/USD | `0x694AA1769357215DE4FAC081bf1f309aDC325306` |
| BTC/USD | `0x1b44F3514812d835EB1BDB0acB33d3fA3351Ee43` |

Oracle data is a critical dependency because collateral valuation directly influences issuance and liquidation decisions.

Oracle validation must account for:

- Invalid responses.
- Stale observations.
- Zero or negative answers.
- Feed decimal differences.
- Incorrect feed configuration.
- Oracle availability and failure conditions.

Reference: [Chainlink Data Feeds Documentation](https://docs.chain.link/data-feeds)

---

## Security Architecture

Security is a core engineering priority for Barney StableCoin.

The protocol is being developed with explicit attention to privilege boundaries, financial invariants, external dependencies and adversarial execution.

### Security Controls

| Risk | Intended or Implemented Control |
|---|---|
| Unauthorized token issuance | `MINTER_ROLE` |
| Unauthorized token burning | `BURNER_ROLE` |
| Excessive token supply | 10 million BSC cap |
| Unauthorized emergency pause | `PAUSER_ROLE` |
| Privileged role administration | `DEFAULT_ADMIN_ROLE` governed by `AccessControlDefaultAdminRules` |
| Administrative compromise | Planned multisig and Timelock governance architecture |
| Reentrancy | Reentrancy protection on relevant entry points |
| Invalid collateral | Configured collateral support |
| Incorrect valuation | Chainlink price-feed integration |
| Decimal mismatch | Token decimal-aware valuation |
| Undercollateralized debt | Health-factor enforcement |
| Unrecoverable debt | Explicit bad-debt accounting |
| Accounting inconsistency | Stateful invariant testing |

### Administrative Security

The token uses OpenZeppelin's `AccessControlDefaultAdminRules` for delayed, two-step transfer of `DEFAULT_ADMIN_ROLE`. The configured default-admin transfer delay is two days.

A `BarneyTimelock` contract extending OpenZeppelin's `TimelockController` has been added. The intended administrative architecture separates governance authorization, delayed execution and emergency intervention:

- A governance Safe is intended to hold proposer authority on the Timelock.
- The Timelock is intended to hold the token's `DEFAULT_ADMIN_ROLE`.
- A separate emergency security Safe is intended to hold `PAUSER_ROLE` and Timelock cancellation authority.
- CoinEngine is intended to receive only the token permissions required for issuance and burning.

The Safe multisigs have not yet been deployed, and the Timelock has not yet been integrated into a final deployment. The proposer/executor configuration, Timelock minimum delay, bootstrap procedure, role handover and revocation of temporary deployment privileges must be reviewed and tested before deployment.

### Emergency Security Considerations

The token now uses a granular pause policy rather than inheriting the blanket restrictions of `ERC20Pausable`. During a pause, ordinary transfers and minting are blocked, while narrowly defined `BURNER_ROLE` recovery transfers and burns remain possible.

This design reduces the risk that an emergency pause will itself prevent repayment or liquidation burns. It also creates a privileged trust boundary: a compromised or incorrectly configured burner can still receive tokens during a pause. That boundary must be assessed alongside CoinEngine's implementation, role assignment and integration tests.

### Security Assumptions

The protocol remains dependent on:

- Correct collateral and oracle configuration.
- Chainlink feed availability and correctness.
- Market liquidity for liquidation.
- Correct execution of collateral and debt transitions.
- Secure deployment and administrative key management.
- Correct role assignment and revocation.
- Safe integration between BarneyStableCoin and CoinEngine.

No independent third-party security audit or formal verification certification is claimed.

## Protocol Invariants

The invariant suite evaluates important accounting properties, including:

- Physical collateral held by CoinEngine reconciles with user collateral and protocol reserves.
- Public getters remain callable.
- BSC total supply reconciles with outstanding debt across tracked handler actors.
- Aggregate recognized bad debt reconciles with tracked user-level bad debt.
- Recognized bad debt does not exceed tracked outstanding debt.

These properties are bounded by the invariant handler, tracked actors and generated actions. They are not a universal proof of correctness.

### Invariant Testing Status

The project has previously recorded an invariant campaign of:

- 256 runs.
- 32,768 handler calls.

However, a subsequent token and protocol refactor requires the complete invariant suite to be rerun.

Previous passing results must not be treated as evidence that the current implementation passes.

---

## Getting Started

### Prerequisites

- [Git](https://git-scm.com/)
- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- [Solidity](https://soliditylang.org/)
- An Ethereum RPC endpoint for fork testing and deployment.

### Installation

```bash
git clone https://github.com/barnabasmunuhe/Barney-StableCoin.git

cd Barney-StableCoin

forge install
```

### Build

```bash
forge build
```

### Run Tests

```bash
forge test -vvv
```

### Format

```bash
forge fmt
```

## Running Tests

The project uses Foundry for automated smart-contract testing.

### Testing Strategy

| Test Layer | Purpose |
|---|---|
| Unit testing | Validates contract functions, access control and accounting |
| Fuzz testing | Explores generated inputs and edge cases |
| Invariant testing | Evaluates accounting properties across generated action sequences |
| Fork testing | Exercises integration behavior against Sepolia state |

### Latest Verified Token Test Result

| Test Category | Result |
|---|---:|
| BarneyStableCoin unit tests | 63 passing |

The reported token unit-test suite covers access control, unauthorized operations, supply-cap enforcement, transfers, burning, granular pause behavior, recovery operations, role revocation, delayed default-admin transfer, cancellation and administrative handover.

These are token unit-test results, not evidence that CoinEngine integration, the complete protocol suite, fuzzing, invariants or fork tests currently pass.

The complete test suite must be rerun after CoinEngine integration and deployment changes.

Do not interpret the token unit-test result as a passing result for the entire protocol.

Fork tests require a valid Sepolia RPC endpoint.

---

## Deployment

The deployment process is being updated to support the new token architecture.

### Environment Variables

Configure your `.env` file:

```bash
SEPOLIA_RPC_URL=
```

Use the configured Foundry deployment account and sender.

### Deployment Requirements

Before deploying the updated protocol:

1. Finalize the administrative authority model.
2. Configure the Timelock Controller and multisig permissions.
3. Configure the emergency security authority.
4. Deploy BarneyStableCoin with the correct administrative addresses.
5. Deploy CoinEngine.
6. Grant CoinEngine its required minting and burning roles.
7. Transfer administrative authority to the Timelock Controller.
8. Revoke temporary deployment privileges.
9. Verify all permissions and protocol configuration.
10. Run deployment and integration verification.

### Deployment Command

The deployment command will be finalized after the updated deployment script is complete.

Never commit private keys, RPC credentials or other secrets to the repository.

---

## Existing Sepolia Deployment

**Network:** Ethereum Sepolia  
**Chain ID:** 11155111  
**Deployment Date:** 23 November 2026

The following addresses belong to the earlier deployment architecture.

### Previously Deployed Contracts

| Contract | Address |
|---|---|
| BarneyStableCoin | `0xE028Ef489795CEE98DA4d66f97879bB3FcA55E64` |
| CoinEngine | `0x515f8eED4344B28458D69899217A51F9c495701d` |
| OracleLib | `0x3eD73A71300b5e1796551307cb618E2ff796a244` |

### Collateral Tokens

| Asset | Address |
|---|---|
| WETH | `0xdd13E55209Fd76AfE204dBda4007C227904f0a81` |
| BTC mock | `0x929Aae401dF8e284Cec97d099999C6d1d977A35D` |

### Treasury / Bad-Debt Sink

```text
0x8fEf6247BF77b91E4982757aCdB08610605388f7
```

### Deployment Status

This deployment reflects the earlier token architecture and must not be confused with the updated role-based token implementation.

A new deployment is required after the updated contracts, permissions and deployment scripts have been finalized.

[View Previous CoinEngine Deployment on Sepolia Etherscan](https://sepolia.etherscan.io/address/0x515f8eED4344B28458D69899217A51F9c495701d)

[View Previous BarneyStableCoin Deployment on Sepolia Etherscan](https://sepolia.etherscan.io/address/0xE028Ef489795CEE98DA4d66f97879bB3FcA55E64)

---

## Barney Guardian

Barney Guardian is a proposed complementary protocol within the Barney ecosystem.

Its planned architecture explores:

- Decentralized governance.
- A staking-based Safety Module inspired by Aave.
- Protocol risk oversight.
- Governance-authorized bad-debt settlement.
- Additional protocol resilience mechanisms.

**Integration status: Not currently implemented.**

CoinEngine does not currently communicate with Barney Guardian, and Guardian does not authorize or execute BSC bad-debt settlements.

This remains a future development objective.

## Development Roadmap

### Phase 1 — Core Protocol Engineering

- [x] ERC-20 stablecoin implementation.
- [x] Collateral management engine.
- [x] Chainlink oracle integration.
- [x] Liquidation mechanisms.
- [x] Reserve and bad-debt accounting.
- [x] Initial fuzz and invariant testing.

### Phase 2 — Token Security Hardening

- [x] Replace ownership-based token permissions with role-based access control.
- [x] Introduce `MINTER_ROLE`.
- [x] Introduce `BURNER_ROLE`.
- [x] Introduce `PAUSER_ROLE`.
- [x] Enforce a 10 million BSC supply cap.
- [x] Introduce emergency pause functionality using `Pausable`.
- [x] Implement granular pause behavior that preserves authorized burner recovery transfers and burns.
- [x] Add delayed, two-step default-admin transfer using `AccessControlDefaultAdminRules`.
- [x] Remove allowance-based `burnFrom()`.
- [x] Expand BarneyStableCoin unit tests to 63 passing tests covering the token's security controls.

### Phase 3 — Governance and Emergency Controls

- [x] Implement delayed, two-step `DEFAULT_ADMIN_ROLE` transfer.
- [x] Add the `BarneyTimelock` contract extending OpenZeppelin `TimelockController`.
- [x] Implement granular token emergency-pause behavior.
- [ ] Deploy governance and emergency Safe multisigs.
- [ ] Configure and verify Timelock proposer, executor and cancellation permissions.
- [ ] Integrate the Timelock as the token's default administrator.
- [ ] Secure initial deployment, role handover and revocation of temporary privileges.
- [ ] Complete end-to-end emergency pause and recovery testing.

### Phase 4 — CoinEngine Integration

- [ ] Integrate CoinEngine with the new token roles.
- [ ] Verify authorized minting and burning.
- [ ] Implement and test borrowing caps.
- [ ] Review repayment and liquidation interactions.
- [ ] Verify accounting and solvency invariants.

### Phase 5 — Deployment and Configuration

- [ ] Update `DeployBSC.s.sol`.
- [ ] Update `HelperConfig.s.sol`.
- [ ] Restore and update affected contracts and tests.
- [ ] Validate deployment configuration.
- [ ] Test administrative role assignment and revocation.

### Phase 6 — Protocol Verification

- [ ] Run the complete unit test suite.
- [ ] Run fuzz testing.
- [ ] Resolve invariant failures.
- [ ] Run Sepolia fork integration tests.
- [ ] Validate critical financial flows.

### Phase 7 — Security Analysis

- [ ] Run Slither static analysis.
- [ ] Run Aderyn static analysis.
- [ ] Review privilege boundaries and attack surfaces.
- [ ] Test oracle failure scenarios.
- [ ] Review liquidation and bad-debt edge cases.
- [ ] Review pause and recovery scenarios.
- [ ] Resolve security findings and retest.

### Phase 8 — New Sepolia Deployment

- [ ] Deploy the updated token and engine.
- [ ] Verify administrative permissions.
- [ ] Verify role assignments and revocations.
- [ ] Verify token supply cap.
- [ ] Verify minting, burning and repayment.
- [ ] Verify collateral deposits and withdrawals.
- [ ] Verify liquidation and reserve accounting.
- [ ] Verify deployed source code and constructor arguments.

These are development objectives, not claims that the listed work has already been completed.

## Production Hardening Checklist

Before considering production deployment:

- [ ] Complete independent smart-contract security audit.
- [ ] Review ownership and key-management architecture.
- [ ] Validate multisig and timelock controls.
- [ ] Validate all oracle failure scenarios.
- [ ] Complete manual Sepolia lifecycle testing.
- [ ] Expand fuzz and invariant testing.
- [ ] Run and triage Slither and Aderyn findings.
- [ ] Verify deployed source code and constructor arguments.
- [ ] Validate liquidation and bad-debt accounting.
- [ ] Review emergency intervention and recovery procedures.
- [ ] Implement operational monitoring and alerting.
- [ ] Design and test Barney Guardian integration.

---

## Repository Structure

```text
Barney-StableCoin/
│
├── src/
│   ├── BarneyStableCoin.sol
│   ├── BarneyTimelock.sol
│   ├── CoinEngine.sol
│   └── libraries/
│       └── OracleLib.sol
│
├── script/
│   ├── DeployBSC.s.sol
│   └── HelperConfig.s.sol
│
├── test/
│   ├── unit/
│   ├── fuzz/
│   ├── invariant/
│   ├── fork/
│   └── mocks/
│
├── lib/
│
├── docs/
│   └── whitepaper/
│       └── Barney_StableCoin_Technical_Whitepaper_Polished.pdf
│
├── foundry.toml
├── foundry.lock
├── README.md
└── .gitignore
```

## References

- [Solidity Documentation](https://docs.soliditylang.org/)
- [Foundry Documentation](https://book.getfoundry.sh/)
- [OpenZeppelin Contracts](https://docs.openzeppelin.com/contracts/)
- [OpenZeppelin Access Control](https://docs.openzeppelin.com/contracts/5.x/access-control)
- [OpenZeppelin ERC-20](https://docs.openzeppelin.com/contracts/5.x/erc20)
- [Chainlink Data Feeds](https://docs.chain.link/data-feeds)
- [Chainlink AggregatorV3Interface](https://docs.chain.link/data-feeds/api-reference)
- [Ethereum Sepolia](https://sepolia.etherscan.io/)
- [Aave Protocol](https://aave.com/)
- [MakerDAO](https://makerdao.com/)

## License

MIT License.

---

**Barney StableCoin** — Engineering overcollateralized stablecoin infrastructure through secure token issuance, oracle-driven valuation, liquidation mechanisms, reserve accounting and protocol resilience.

Built with Solidity, Foundry, Chainlink and OpenZeppelin.
