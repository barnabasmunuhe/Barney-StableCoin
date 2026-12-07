// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Capped} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Capped.sol";
import {ERC20Pausable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Pausable.sol";
import {
    AccessControlDefaultAdminRules
} from "@openzeppelin/contracts/access/extensions/AccessControlDefaultAdminRules.sol";

/**
 * @title BarneyStableCoin
 * @author Barney StableCoin
 * @notice The protocol's collateral-backed stablecoin, BSC.
 * @dev Implements an ERC20 token with a fixed supply cap, role-based access
 * control, delayed default-admin transfers, and emergency pause functionality.
 *
 * Security architecture:
 * - DEFAULT_ADMIN_ROLE: Administers token permissions through delayed,
 *   two-step administration.
 * - MINTER_ROLE: Authorizes the CoinEngine to mint BSC.
 * - BURNER_ROLE: Authorizes the CoinEngine to burn BSC.
 * - PAUSER_ROLE: Authorizes the emergency security authority to pause the token.
 *
 * Emergency pause policy:
 * - Ordinary token transfers are blocked.
 * - Minting is blocked.
 * - Authorized protocol recovery operations remain available:
 *   1. A BURNER_ROLE holder can receive tokens through transferFrom.
 *   2. A BURNER_ROLE holder can burn tokens held by itself.
 *
 * This preserves repayment and liquidation burn operations while restricting
 * ordinary token activity during an emergency.
 */
contract BarneyStableCoin is ERC20, ERC20Capped, ERC20Pausable, AccessControlDefaultAdminRules {
    /*//////////////////////////////////////////////////////////////
                                ERRORS
    //////////////////////////////////////////////////////////////*/
    error BarneyStableCoin__MustBeMoreThanZero();
    error BarneyStableCoin__ZeroAddress();

    /*//////////////////////////////////////////////////////////////
                            ROLE CONSTANTS
    //////////////////////////////////////////////////////////////*/

    /// @notice Authorizes token issuance.
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");

    /// @notice Authorizes token burning.
    bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE");

    /// @notice Authorizes emergency pausing.
    bytes32 public constant PAUSER_ROLE = keccak256("PAUSER_ROLE");

    /// @notice Minimum delay for transferring default administration.
    uint48 public constant DEFAULT_ADMIN_TRANSFER_DELAY = 2 days;

    /*//////////////////////////////////////////////////////////////
                           TOKEN PARAMETERS
    //////////////////////////////////////////////////////////////*/

    /// @notice Maximum token supply: 10 million BSC (18 decimals).
    uint256 public constant MAX_SUPPLY = 10_000_000 ether;

    /*//////////////////////////////////////////////////////////////
                              CONSTRUCTOR
    //////////////////////////////////////////////////////////////*/
    /**
     * @notice Initializes the BarneyStableCoin token.
     * @dev The initial administrator receives DEFAULT_ADMIN_ROLE through
     * AccessControlDefaultAdminRules.
     *
     * The administrator transfer process is subject to a two-day delay
     * and requires the nominated administrator to accept the transfer.
     *
     * The emergency pauser receives PAUSER_ROLE but does not receive
     * administrative, minting, or burning permissions automatically.
     *
     * @param initialAdmin Address receiving initial default administration.
     * @param emergencyPauser Address authorized to pause the token.
     */
    constructor(address initialAdmin, address emergencyPauser)
        ERC20("BarneyStableCoin", "BSC")
        ERC20Capped(MAX_SUPPLY)
        AccessControlDefaultAdminRules(DEFAULT_ADMIN_TRANSFER_DELAY, initialAdmin)
    {
        if (initialAdmin == address(0) || emergencyPauser == address(0)) {
            revert BarneyStableCoin__ZeroAddress();
        }

        _grantRole(PAUSER_ROLE, emergencyPauser);
    }

    /*//////////////////////////////////////////////////////////////
                            MINTING
    //////////////////////////////////////////////////////////////*/
    /**
     * @notice Mints new BSC tokens to a specified recipient.
     * @dev Restricted to MINTER_ROLE.
     *
     * The ERC20Capped extension enforces MAX_SUPPLY.
     * The custom _update() implementation blocks minting while paused.
     *
     * @param to Address receiving the newly minted tokens.
     * @param amount Amount of BSC to mint.
     * @return bool True if minting succeeds.
     */
    function mint(address to, uint256 amount) external onlyRole(MINTER_ROLE) returns (bool) {
        if (to == address(0)) {
            revert BarneyStableCoin__ZeroAddress();
        }

        if (amount == 0) {
            revert BarneyStableCoin__MustBeMoreThanZero();
        }

        _mint(to, amount);

        return true;
    }

    /*//////////////////////////////////////////////////////////////
                             BURNING
    //////////////////////////////////////////////////////////////*/
    /**
     * @notice Burns BSC held by the authorized caller.
     * @dev Restricted to BURNER_ROLE.
     *
     * During an emergency pause, burning remains possible for authorized
     * protocol contracts holding their own BSC balance.
     *
     * @param amount Amount of BSC to burn.
     */
    function burn(uint256 amount) external onlyRole(BURNER_ROLE) {
        if (amount == 0) {
            revert BarneyStableCoin__MustBeMoreThanZero();
        }

        _burn(_msgSender(), amount);
    }

    /*//////////////////////////////////////////////////////////////
                         EMERGENCY CONTROLS
    //////////////////////////////////////////////////////////////*/
    /**
     * @notice Activates the emergency pause.
     * @dev Restricted to PAUSER_ROLE.
     *
     * Ordinary transfers and minting are blocked. Authorized protocol
     * repayment and liquidation burns remain available.
     */
    function pause() external onlyRole(PAUSER_ROLE) {
        _pause();
    }

    /**
     * @notice Restores normal token operations.
     * @dev Restricted to the protocol administrator.
     */
    function unpause() external onlyRole(DEFAULT_ADMIN_ROLE) {
        _unpause();
    }

    /*//////////////////////////////////////////////////////////////
                       INTERNAL TRANSFER LOGIC
    //////////////////////////////////////////////////////////////*/
    /**
     * @notice Applies ERC20 balance updates with supply-cap and pause checks.
     * @dev Overrides ERC20 and ERC20Capped update behavior.
     *
     * When the token is paused, only two recovery operations are permitted:
     *
     * 1. A BURNER_ROLE holder receives tokens from another account.
     *    This supports the CoinEngine's transferFrom-based repayment
     *    and liquidation burn workflow.
     *
     * 2. A BURNER_ROLE holder burns tokens from its own balance.
     *
     * All ordinary transfers and minting are rejected while paused.
     *
     * @param from Address sending tokens. address(0) indicates minting.
     * @param to Address receiving tokens. address(0) indicates burning.
     * @param value Amount of tokens being transferred, minted, or burned.
     */
    function _update(address from, address to, uint256 value) internal override(ERC20, ERC20Capped, ERC20Pausable) {
        if (paused()) {
            address caller = _msgSender();

            bool isAuthorizedRecoveryOperation = hasRole(BURNER_ROLE, caller)
                && ((from != address(0) && to == caller) || (from == caller && to == address(0)));

            if (!isAuthorizedRecoveryOperation) {
                revert EnforcedPause();
            }
        }

        super._update(from, to, value);
    }
}
