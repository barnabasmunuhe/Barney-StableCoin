// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Capped} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Capped.sol";
import {ERC20Pausable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Pausable.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

/// @title  Barney StableCoin
/// @author Barnabas Munuhe
/// @notice Collateral: Exogenous (ETH and BTC)
/// @notice Minting and redeeming: Algorithmic
/// @notice Relative Stability: Pegged to USD
/// @dev    Meant to be governed by the coinEngine. This contract is just the ERC20 implementation of our stablecoin system.
contract BarneyStableCoin is ERC20, ERC20Capped, ERC20Pausable, AccessControl {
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

    /*//////////////////////////////////////////////////////////////
                           TOKEN PARAMETERS
    //////////////////////////////////////////////////////////////*/

    /// @notice Maximum token supply: 10 million BSC (18 decimals).
    uint256 public constant MAX_SUPPLY = 10_000_000 ether;

    /*//////////////////////////////////////////////////////////////
                              CONSTRUCTOR
    //////////////////////////////////////////////////////////////*/
    constructor(address initialAdmin, address emergencyPauser)
        ERC20("BarneyStableCoin", "BSC")
        ERC20Capped(MAX_SUPPLY)
    {
        if (initialAdmin == address(0) || emergencyPauser == address(0)) {
            revert BarneyStableCoin__ZeroAddress();
        }

        _grantRole(DEFAULT_ADMIN_ROLE, initialAdmin);
        _grantRole(PAUSER_ROLE, emergencyPauser);
    }

    /**
     * @notice Burns BSC held by the authorized burner.
     * @dev CoinEngine must first transfer the tokens into its own balance.
     */
    function burn(uint256 amount) external onlyRole(BURNER_ROLE) {
        if (amount == 0) {
            revert BarneyStableCoin__MustBeMoreThanZero();
        }

        _burn(msg.sender, amount);
    }

    /**
     * @notice Mints BSC to a recipient.
     * @dev Restricted to authorized monetary-policy controllers.
     *      ERC20Capped enforces MAX_SUPPLY.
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
                           EMERGENCY CONTROLS
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Pauses transfers, minting and burning.
     * @dev Restricted to the emergency pauser.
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
                       ERC20 INHERITANCE OVERRIDE
    //////////////////////////////////////////////////////////////*/

    /**
     * @dev Combines ERC20Capped and ERC20Pausable enforcement.
     *      Every transfer, mint and burn passes through this function.
     */
    function _update(address from, address to, uint256 value) internal override(ERC20, ERC20Capped, ERC20Pausable) {
        super._update(from, to, value);
    }
}
