# Barney StableCoin — Overcollateralized Stablecoin Protocol

[![Solidity](https://img.shields.io/badge/Solidity-0.8.38-blue)](https://soliditylang.org/)
[![Framework](https://img.shields.io/badge/Framework-Foundry-orange)](https://book.getfoundry.sh/)
[![Oracle](https://img.shields.io/badge/Oracle-Chainlink-blue)](https://chain.link/)
[![Network](https://img.shields.io/badge/Network-Sepolia-purple)](https://sepolia.etherscan.io/)
[![Token Standard](https://img.shields.io/badge/Token-ERC--20-green)](https://ethereum.org/en/developers/docs/standards/tokens/erc-20/)

> **Barney StableCoin is an overcollateralized, USD-denominated stablecoin protocol engineered around controlled token issuance, multi-asset collateral, oracle-driven valuation, automated liquidation and transparent debt accounting.**

Built with Solidity and Foundry, the protocol explores the engineering challenges behind collateralized stablecoin systems: maintaining financial invariants, enforcing borrowing constraints, managing liquidation risk, accounting for protocol reserves and securing privileged operations.

The architecture separates token functionality, collateral management and oracle operations into three core components:

- **BarneyStableCoin:** The ERC-20 stablecoin, featuring capped supply, role-based access control, delayed administrative transfers and granular emergency controls.
- **CoinEngine:** The protocol's collateral management, borrowing, repayment, liquidation and financial accounting engine.
- **OracleLib:** Chainlink price-feed integration, validation and collateral valuation support.

The wider Barney ecosystem also envisions **Barney Guardian**, a governance and protocol safety layer designed to explore additional mechanisms for protocol resilience.

The project is currently undergoing security hardening, contract integration and verification. It is not presented as an audited or production-ready financial system.

**Network:** Ethereum Sepolia Testnet  
**Stablecoin:** BarneyStableCoin (BSC)  
**Chain ID:** 11155111  
**Compiler:** Solidity 0.8.38  
**Framework:** Foundry

📄 **Technical Whitepaper:** [Barney StableCoin Technical Whitepaper](docs/whitepaper/Barney_StableCoin_Technical_Whitepaper_Polished.pdf)

---

## Table of Contents

- [Overview](#overview)
- [Design Objectives](#design-objectives)
- [Protocol at a Glance](#protocol-at-a-glance)
- [Development Status](#development-status)
- [Architecture](#architecture)
- [Core Components](#core-components)
- [Stablecoin Token Design](#stablecoin-token-design)
- [Protocol Functionality](#protocol-functionality)
- [Protocol Lifecycle](#protocol-lifecycle)
- [Core Financial Flows](#core-financial-flows)
- [Liquidation and Risk Management](#liquidation-and-risk-management)
- [Reserve and Bad-Debt Accounting](#reserve-and-bad-debt-accounting)
- [Oracle Integration and Price Safety](#oracle-integration-and-price-safety)
- [Security Architecture](#security-architecture)
- [Protocol Invariants](#protocol-invariants)
- [Getting Started](#getting-started)
- [Testing](#testing)
- [Deployment](#deployment)
- [Existing Sepolia Deployment](#existing-sepolia-deployment)
- [Barney Guardian](#barney-guardian)
- [Development Roadmap](#development-roadmap)
- [Production Readiness](#production-readiness)
- [Repository Structure](#repository-structure)
- [References](#references)
- [License](#license)

---

## Overview

Barney StableCoin implements an overcollateralized stablecoin architecture centered around an ERC-20 token and a dedicated collateral management engine.

Users are intended to deposit supported crypto assets as collateral and mint BSC against their collateralized positions, subject to protocol-defined borrowing limits and health-factor requirements.

The system is designed around several fundamental engineering principles:

- Multi-asset crypto collateral.
- USD-denominated collateral valuation.
- External price-feed integration.
- Collateralized token issuance and repayment.
- Health-factor enforcement.
- Liquidation of unhealthy positions.
- Protocol-owned reserve accounting.
- Explicit bad-debt recognition.
- Controlled token issuance and burning.
- Role-based access control.
- Emergency intervention capabilities.
- Stateful fuzz and invariant testing.

### Design Objectives

Stablecoin systems must maintain consistency between collateral, outstanding debt, token supply and liquidation mechanisms.

Barney StableCoin focuses on three fundamental engineering challenges:

**1. Collateral solvency**

How should the protocol determine whether a user's collateral sufficiently supports their outstanding debt?

**2. Risk enforcement**

How should unhealthy positions be identified, restricted and liquidated before losses become unrecoverable?

**3. Accounting integrity**

How should the system account for user collateral, protocol reserves, outstanding debt and residual bad debt without silently losing accounting consistency?

A fourth concern cuts across all three: **security of privileged operations.**

The project therefore emphasizes access-control boundaries, emergency intervention, oracle dependencies, adversarial execution and financial invariants.

The objective is to develop and verify a robust stablecoin architecture while documenting the engineering decisions and security trade-offs involved.

## Protocol at a Glance

| Parameter | Configuration |
|---|---|
| Protocol | Barney StableCoin |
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
| BarneyStableCoin unit tests | 63 reported passing |
| Independent security audit | Not completed |

These values describe the documented configuration and development design. They do not independently establish solvency, market stability or production readiness.

The BTC-like collateral token is an eight-decimal test ERC-20 mock. It is not canonical WBTC and is not backed by Bitcoin.

---

## Development Status

Barney StableCoin is undergoing continued development and security hardening.

The implementation status is deliberately separated from planned functionality so that the repository does not present proposed architecture as deployed or verified infrastructure.

### Implemented

- ERC-20 stablecoin implementation.
- Role-based token access control.
- Dedicated minting, burning and pausing roles.
- Maximum token supply enforcement of 10 million BSC.
- Emergency pause functionality using OpenZeppelin `Pausable` with a custom granular ERC-20 update policy.
- Pause behavior that blocks ordinary transfers and minting while permitting designated authorized burner recovery transfers and burns.
- Removal of allowance-based `burnFrom()` functionality.
- Delayed, two-step default-admin transfer using `AccessControlDefaultAdminRules`.
- Two-day default-admin transfer delay.
- `BarneyTimelock.sol`, extending OpenZeppelin `TimelockController`.
- Expanded BarneyStableCoin unit-test suite with 63 reported passing tests covering token behavior, role permissions, supply limits, pause controls and administrative handover.

### In Progress

- Reviewing and validating the expanded token test suite.
- Completing CoinEngine integration with the updated token permissions.
- Reviewing borrowing, repayment, liquidation and reserve-accounting behavior.
- Finalizing the administrative authority and Timelock integration model.
- Updating deployment scripts and network configuration.
- Completing protocol-wide regression testing.
- Re-running fuzz and invariant testing against the updated implementation.
- Performing static analysis and adversarial security review.
- Preparing a new Sepolia deployment.

### Not Yet Completed

- Final deployment of governance and emergency Safe multisigs.
- Final Timelock deployment and administrative integration.
- Complete protocol-wide integration verification.
- Independent third-party smart-contract security audit.
- Formal verification.
- Production mainnet deployment.
- Barney Guardian implementation and integration.

**Important:** The 63 passing tests refer specifically to the BarneyStableCoin unit-test suite. They do not establish that the entire protocol, CoinEngine integration, invariant suite or deployment architecture has passed verification.

The existing Sepolia deployment represents an earlier version of the protocol and does not automatically include the updated token architecture.

A new deployment is required after integration, configuration and verification are complete.

---

## Architecture

The protocol separates token issuance, collateral management, oracle operations and administrative authority.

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

    A[Governance Safe] --> T[BarneyTimelock]
    T -.->|Planned Administrative Authority| B
    P[Emergency Security Safe] -.->|Planned Emergency Authority| B

    G[Barney Guardian]
    G -.->|Future Integration| E
```

*The governance Safe, Timelock and emergency security Safe relationships represent the intended administrative architecture. They are not yet established as active deployed controls. Barney Guardian is a future integration.*

### Architecture Boundaries

| Component | Responsibility |
|---|---|
| BarneyStableCoin | Token issuance, burning, supply limits and emergency controls |
| CoinEngine | Collateral, debt, borrowing, repayment, liquidation and accounting |
| OracleLib | Price-feed reading, validation and valuation support |
| Chainlink | External collateral price observations |
| BarneyTimelock | Delayed governance execution |
| Governance Safe | Intended authorization of governance operations |
| Emergency Security Safe | Intended emergency pause and cancellation authority |
| Barney Guardian | Proposed governance and protocol safety layer |

The smart contracts are responsible for enforcing protocol permissions and maintaining on-chain collateral, debt and accounting state.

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

Security mechanisms include OpenZeppelin `ERC20Capped`, `AccessControlDefaultAdminRules` and `Pausable`, together with a custom granular pause policy.

### CoinEngine.sol

The core collateral and debt management contract.

Responsibilities:

- Collateral deposits and redemption.
- BSC issuance and repayment.
- USD collateral valuation.
- Health-factor calculations.
- Borrowing constraint enforcement.
- Liquidation execution.
- Reserve accounting.
- Bad-debt recognition.

CoinEngine integration with the updated token architecture and its associated security properties remain under development and verification.

### BarneyTimelock.sol

An extension of OpenZeppelin's `TimelockController`.

It supports:

- Configured proposers.
- Configured executors.
- Designated emergency cancellers.
- Timelocked governance execution.

The contract has been added to the repository. Its deployment, permission configuration and integration with the token's default administrator remain pending.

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

The deployment script is being updated to support the revised token constructor, role assignments and intended governance architecture.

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
| Access control | AccessControlDefaultAdminRules |
| Supply enforcement | ERC20Capped |
| Emergency pause primitive | Pausable with custom ERC-20 update policy |
| Default-admin transfer | Two-step transfer with a two-day delay |

### Role-Based Access Control

The token defines four distinct permission roles.

| Role | Responsibility |
|---|---|
| `DEFAULT_ADMIN_ROLE` | Administers token permissions and privileged role assignments |
| `MINTER_ROLE` | Authorizes token issuance |
| `BURNER_ROLE` | Authorizes token destruction and designated recovery operations |
| `PAUSER_ROLE` | Authorizes emergency pausing |

The intended permission assignments are:

- **CoinEngine:** `MINTER_ROLE` and `BURNER_ROLE`.
- **Emergency Security Safe:** `PAUSER_ROLE`.
- **Timelock Controller:** `DEFAULT_ADMIN_ROLE`.

These assignments must be established and verified during final deployment.

### Maximum Supply

The token enforces a hard maximum supply of:

**10,000,000 BSC**

The cap is enforced at the token-contract level using OpenZeppelin's `ERC20Capped`.

Even an authorized minter cannot issue tokens beyond the configured maximum supply.

The token supply cap is distinct from the CoinEngine borrowing cap:

- **Supply cap:** Maximum BSC that can exist.
- **Borrow cap:** Maximum amount the protocol permits users to borrow under its risk policy.

### Controlled Burning

Token burning is restricted to `BURNER_ROLE`.

The previous allowance-based `burnFrom()` mechanism has been removed.

The intended design is for CoinEngine to receive BSC during repayment or liquidation and invoke its authorized burn function.

This makes the protocol's burning authority explicit rather than relying on a general allowance-based burn mechanism.

### Emergency Pause

The token supports emergency pausing through `PAUSER_ROLE`, using OpenZeppelin's `Pausable` primitive and a custom `_update()` policy.

While paused:

- Ordinary ERC-20 transfers are blocked.
- Ordinary `transferFrom()` operations are blocked.
- Minting is blocked.
- An account with `BURNER_ROLE` may receive tokens through the designated recovery-transfer path.
- An account with `BURNER_ROLE` may burn tokens from its own balance.
- A burner cannot use the exception to transfer tokens to an unrelated third party.

This policy is intended to preserve critical repayment and liquidation burn paths while restricting ordinary token movement.

The exception is enforced through the `BURNER_ROLE` trust boundary. The token itself does not prove that a recovery transfer originated from a specific CoinEngine repayment or liquidation function.

Consequently, the burner role must be assigned only to trusted protocol infrastructure, and the CoinEngine integration must receive dedicated security review and integration testing.

---

## Protocol Functionality

The intended protocol functionality is summarized below.

| Capability | Description |
|---|---|
| Collateral deposits | Accepts supported ERC-20 collateral |
| Stablecoin issuance | Issues BSC against eligible collateral |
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

The functionality above describes the protocol's intended scope. Individual operations must be considered verified only after their implementation and associated tests have been reviewed.

## Protocol Lifecycle

The protocol follows a collateralized issuance lifecycle.

1. **Deposit:** Users deposit supported collateral into CoinEngine.
2. **Valuation:** Collateral is valued using configured Chainlink USD feeds.
3. **Risk assessment:** CoinEngine evaluates collateralization and borrowing constraints.
4. **Mint:** Eligible users mint BSC against their collateral positions.
5. **Repayment:** Users repay outstanding BSC through CoinEngine.
6. **Burn:** Authorized token burning reduces BSC supply.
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

The intended CoinEngine flow is:

1. Retrieve the user's collateral balances.
2. Calculate total collateral value.
3. Evaluate outstanding debt.
4. Calculate the resulting health factor.
5. Enforce applicable collateralization constraints.
6. Enforce borrowing limits.
7. Mint BSC when the position satisfies protocol requirements.

### Repayment and Burning

Users repay outstanding BSC debt through CoinEngine.

The intended repayment mechanism transfers BSC to CoinEngine, invokes its authorized burn function and updates outstanding debt and recognized bad-debt accounting.

Repayment should remain possible for underwater positions, subject to the final emergency-control policy.

### Collateral Redemption

Users can redeem eligible collateral when the resulting position satisfies the protocol's applicable risk constraints.

The engine must maintain accounting consistency across user collateral, outstanding debt and protocol reserves.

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

Liquidation is designed to allow eligible participants to repay outstanding debt in exchange for collateral and an incentive.

The mechanism aims to reduce protocol exposure to undercollateralized positions.

Liquidation safety depends on correct collateral valuation, debt accounting, incentive calculations, token transfers and execution constraints. These properties require protocol-level testing and adversarial review.

Borrow caps and collateral-specific risk parameters must be enforced independently of the token's maximum supply.

## Reserve and Bad-Debt Accounting

The protocol distinguishes between:

- User collateral.
- Protocol-owned reserve collateral.
- Outstanding debt.
- Recognized bad debt.

When collateral is exhausted and debt remains unrecovered, the engine is designed to record the residual amount as recognized bad debt.

Reserve balances and bad-debt records are tracked separately.

The protocol follows a retained protocol-owned reserve model for reserve and bad-debt accounting.

The configured treasury/bad-debt sink is not a governance mechanism and is not Barney Guardian.

The accounting model must preserve consistency between collateral custody, debt reduction, reserve balances and recognized bad debt across repayment and liquidation transitions.

---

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

Security is a central engineering priority for Barney StableCoin.

The protocol is being developed with explicit attention to privilege boundaries, financial invariants, external dependencies and adversarial execution.

### Security Controls

| Risk | Intended or Implemented Control |
|---|---|
| Unauthorized token issuance | `MINTER_ROLE` |
| Unauthorized token burning | `BURNER_ROLE` |
| Excessive token supply | 10 million BSC cap |
| Unauthorized emergency pause | `PAUSER_ROLE` |
| Privileged role administration | `DEFAULT_ADMIN_ROLE` with `AccessControlDefaultAdminRules` |
| Administrative compromise | Planned multisig and Timelock governance architecture |
| Reentrancy | Reentrancy protection on relevant entry points |
| Invalid collateral | Configured collateral support |
| Incorrect valuation | Chainlink price-feed integration |
| Decimal mismatch | Token decimal-aware valuation |
| Undercollateralized debt | Health-factor enforcement |
| Unrecoverable debt | Explicit bad-debt accounting |
| Accounting inconsistency | Stateful invariant testing |

The controls listed above represent a combination of implemented token protections and broader protocol design controls. They should not be interpreted as proof that every protocol-level risk has been eliminated.

### Administrative Security

The token uses OpenZeppelin's `AccessControlDefaultAdminRules` for delayed, two-step transfer of `DEFAULT_ADMIN_ROLE`.

The configured default-admin transfer delay is two days.

A `BarneyTimelock` contract extending OpenZeppelin's `TimelockController` has also been added.

The intended administrative architecture separates governance authorization, delayed execution and emergency intervention:

- A governance Safe is intended to hold proposer authority on the Timelock.
- The Timelock is intended to hold the token's `DEFAULT_ADMIN_ROLE`.
- A separate emergency security Safe is intended to hold `PAUSER_ROLE` and Timelock cancellation authority.
- CoinEngine is intended to receive only the token permissions required for issuance and burning.

The Safe multisigs have not yet been deployed, and the Timelock has not yet been integrated into a final deployment.

The proposer/executor configuration, Timelock minimum delay, bootstrap procedure, role handover and revocation of temporary deployment privileges must be reviewed and tested before deployment.

### Emergency Security Considerations

The token uses a granular pause policy rather than inheriting the blanket restrictions of `ERC20Pausable`.

During a pause, ordinary transfers and minting are blocked, while narrowly defined `BURNER_ROLE` recovery transfers and burns remain possible.

This design aims to prevent an emergency pause from inadvertently blocking critical repayment and liquidation burn paths.

It also introduces a privileged trust boundary: a compromised or incorrectly configured burner can still receive tokens during a pause.

That boundary must be assessed alongside CoinEngine's implementation, role assignment and integration tests.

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

---

## Protocol Invariants

Invariant testing is intended to evaluate important accounting properties across sequences of generated protocol actions.

The documented properties include:

- Physical collateral held by CoinEngine reconciles with user collateral and protocol reserves.
- Public getters remain callable.
- BSC total supply reconciles with outstanding debt across tracked handler actors.
- Aggregate recognized bad debt reconciles with tracked user-level bad debt.
- Recognized bad debt does not exceed tracked outstanding debt.

These properties are bounded by the invariant handler, tracked actors and generated actions.

They are not a universal proof of correctness.

### Invariant Testing Status

A previous invariant campaign recorded:

- 256 runs.
- 32,768 handler calls.

However, subsequent token and protocol refactoring requires the complete invariant suite to be rerun.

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

---

## Testing

The project uses Foundry for automated smart-contract testing.

The testing strategy is intended to progress from individual contract behavior to protocol-wide financial properties and adversarial scenarios.

### Testing Strategy

| Test Layer | Purpose |
|---|---|
| Unit testing | Validates contract functions, access control and accounting |
| Fuzz testing | Explores generated inputs and edge cases |
| Invariant testing | Evaluates accounting properties across generated action sequences |
| Fork testing | Exercises integration behavior against deployed network state |

### BarneyStableCoin Unit Tests

<badge color="success">63 reported passing</badge>

The current reported BarneyStableCoin unit-test suite contains 63 tests.

Coverage includes:

- Constructor configuration.
- Role assignment and authorization.
- Minting and burning.
- Maximum supply enforcement.
- ERC-20 transfers and allowances.
- Unauthorized operation rejection.
- Emergency pause and unpause behavior.
- Granular recovery-transfer exceptions.
- Role revocation.
- Delayed default-admin transfer.
- Administrative transfer cancellation.
- Administrative handover security.
- ERC-20 edge cases.

These results are specific to the token unit-test suite.

They do not establish that CoinEngine integration, the complete protocol suite, fuzz testing, invariant testing or fork testing currently pass.

The tests are also undergoing manual review to verify that their assertions establish the intended security properties rather than merely exercising code paths.

The complete test suite must be rerun after CoinEngine integration and deployment changes.

Fork tests require a valid Sepolia RPC endpoint.

---

## Deployment

The deployment process is being updated to support the revised token architecture and intended administrative model.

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

Barney Guardian remains a future development objective.

---

## Development Roadmap

### Phase 1 — Core Protocol Engineering

- [x] ERC-20 stablecoin implementation.
- [x] Collateral management architecture.
- [x] Chainlink oracle integration.
- [x] Liquidation mechanisms.
- [x] Reserve and bad-debt accounting architecture.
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
- [x] Expand BarneyStableCoin unit tests to 63 reported passing tests.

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

- [ ] Complete CoinEngine integration with the updated token roles.
- [ ] Verify authorized minting and burning.
- [ ] Implement and test borrowing caps.
- [ ] Review repayment and liquidation interactions.
- [ ] Verify collateral and debt accounting.
- [ ] Reconcile protocol reserves and bad-debt accounting.
- [ ] Verify financial invariants.

### Phase 5 — Deployment and Configuration

- [ ] Update `DeployBSC.s.sol`.
- [ ] Update `HelperConfig.s.sol`.
- [ ] Restore and update affected contracts and tests.
- [ ] Validate deployment configuration.
- [ ] Test administrative role assignment and revocation.

### Phase 6 — Protocol Verification

- [ ] Complete manual review of token unit tests.
- [ ] Run the complete unit-test suite.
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

---

## Production Readiness

Before considering production deployment, the protocol must undergo additional engineering, verification and operational preparation.

### Smart-Contract Security

- [ ] Complete independent smart-contract security audit.
- [ ] Review ownership and key-management architecture.
- [ ] Validate multisig and Timelock controls.
- [ ] Validate all oracle failure scenarios.
- [ ] Review liquidation and bad-debt accounting.
- [ ] Review emergency intervention and recovery procedures.
- [ ] Run and triage Slither and Aderyn findings.
- [ ] Resolve identified vulnerabilities and retest.

### Protocol Verification

- [ ] Complete manual Sepolia lifecycle testing.
- [ ] Expand fuzz and invariant testing.
- [ ] Validate all critical financial invariants.
- [ ] Verify deployed source code and constructor arguments.
- [ ] Test collateral, borrowing, repayment and liquidation under adversarial conditions.

### Operational Readiness

- [ ] Implement operational monitoring and alerting.
- [ ] Establish secure administrative key management.
- [ ] Define emergency response procedures.
- [ ] Validate governance and recovery procedures.
- [ ] Design and test Barney Guardian integration.

Mainnet deployment should remain out of scope until the protocol's critical security, accounting and operational requirements have been independently evaluated.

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
