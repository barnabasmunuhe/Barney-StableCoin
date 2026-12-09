// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {TimelockController} from "@openzeppelin/contracts/governance/TimelockController.sol";

/**
 * @title BarneyTimelock
 * @author Barney StableCoin
 * @notice Governance execution layer for the Barney StableCoin protocol.
 * @dev Extends OpenZeppelin's TimelockController to enforce delayed execution
 * of privileged protocol operations.
 *
 * Governance proposers schedule operations that can only be executed after
 * the minimum delay. An emergency security authority can cancel pending
 * operations but cannot propose or execute governance operations.
 *
 * The Timelock is self-administered. No external account receives the
 * TIMELOCK_ADMIN_ROLE, preventing a deployer or EOA from independently
 * controlling Timelock permissions.
 *
 * An executor role assigned to address(0) permits anyone to execute an
 * operation once it has been properly scheduled and its delay has elapsed.
 * The Timelock does not decide whether a proposal is good or bad.
 * It enforces the permissions and waiting period around its execution.
 */
contract BarneyTimelock is TimelockController {
    error BarneyTimelock__InvalidDelay();
    error BarneyTimelock__NoProposers();
    error BarneyTimelock__NoExecutors();
    error BarneyTimelock__NoEmergencyCancellers();
    error BarneyTimelock__ZeroAddress();

    /**
     * @notice Deploys the protocol Timelock and configures governance authorities.
     * @dev OpenZeppelin automatically grants:
     * - PROPOSER_ROLE and CANCELLER_ROLE to every proposer.
     * - EXECUTOR_ROLE to every configured executor.
     * - TIMELOCK_ADMIN_ROLE to the Timelock itself.
     *
     * The optional external admin is set to address(0), making the Timelock
     * self-administered.
     *
     * Emergency cancellers receive CANCELLER_ROLE without receiving
     * PROPOSER_ROLE or EXECUTOR_ROLE.
     *
     * @param minDelay Minimum waiting period before a scheduled operation
     * can be executed.
     * @param proposers Addresses authorized to schedule governance operations.
     * @param executors Addresses authorized to execute matured operations.
     * Use address(0) to permit permissionless execution.
     * @param emergencyCancellers Addresses authorized to cancel pending
     * governance operations during emergencies.
     */
    constructor(
        uint256 minDelay,
        address[] memory proposers,
        address[] memory executors,
        address[] memory emergencyCancellers
    ) TimelockController(minDelay, proposers, executors, address(0)) {
        if (minDelay == 0) {
            revert BarneyTimelock__InvalidDelay();
        }

        if (proposers.length == 0) {
            revert BarneyTimelock__NoProposers();
        }

        if (executors.length == 0) {
            revert BarneyTimelock__NoExecutors();
        }

        if (emergencyCancellers.length == 0) {
            revert BarneyTimelock__NoEmergencyCancellers();
        }

        for (uint256 i; i < proposers.length; ++i) {
            if (proposers[i] == address(0)) {
                revert BarneyTimelock__ZeroAddress();
            }
        }

        for (uint256 i; i < emergencyCancellers.length; ++i) {
            if (emergencyCancellers[i] == address(0)) {
                revert BarneyTimelock__ZeroAddress();
            }

            _grantRole(CANCELLER_ROLE, emergencyCancellers[i]);
        }
    }
}
