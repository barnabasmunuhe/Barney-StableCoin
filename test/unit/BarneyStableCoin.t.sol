// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {BarneyStableCoin} from "../../src/BarneyStableCoin.sol";

contract BSCTest is Test {
    BarneyStableCoin bsc;

    address admin = makeAddr("admin");
    address pauser = makeAddr("pauser");
    address attacker = makeAddr("attacker");
    address recipient = makeAddr("recipient");
    address proposedAdmin = makeAddr("proposedAdmin");

    uint256 constant INITIAL_MINT = 100e18;

    function setUp() public {
        bsc = new BarneyStableCoin(admin, pauser);

        vm.startPrank(admin);
        bsc.grantRole(bsc.MINTER_ROLE(), address(this));
        bsc.grantRole(bsc.BURNER_ROLE(), address(this));
        vm.stopPrank();
    }

    /*//////////////////////////////////////////////////////////////
                       CONSTRUCTOR / OWNER
    //////////////////////////////////////////////////////////////*/
    function test_constructorSetsNameAndSymbol() public view {
        assertEq(bsc.name(), "BarneyStableCoin");
        assertEq(bsc.symbol(), "BSC");
    }

    function test_constructorGrantsAdminRole() public view {
        assertTrue(bsc.hasRole(bsc.DEFAULT_ADMIN_ROLE(), admin));
    }

    function test_initialSupplyIsZero() public view {
        assertEq(bsc.totalSupply(), 0);
    }

    function test_constructorGrantsPauserRole() public view {
        assertTrue(bsc.hasRole(bsc.PAUSER_ROLE(), pauser));
    }

    function test_constructorRevertsOnZeroAdmin() public {
        vm.expectRevert(
            abi.encodeWithSelector(bytes4(keccak256("AccessControlInvalidDefaultAdmin(address)")), address(0))
        );

        new BarneyStableCoin(address(0), pauser);
    }

    function test_constructorRevertsOnZeroPauser() public {
        vm.expectRevert(BarneyStableCoin.BarneyStableCoin__ZeroAddress.selector);
        new BarneyStableCoin(admin, address(0));
    }

    /*//////////////////////////////////////////////////////////////
                       MINT TESTS
    //////////////////////////////////////////////////////////////*/
    function test_mintMintsToRecipient() public {
        bsc.mint(recipient, INITIAL_MINT);
        assertEq(bsc.balanceOf(recipient), INITIAL_MINT);
        assertEq(bsc.totalSupply(), INITIAL_MINT);
    }

    function test_mintReturnsTrue() public {
        assertTrue(bsc.mint(recipient, INITIAL_MINT));
    }

    function test_mintRevertsOnZeroAddress() public {
        vm.expectRevert(BarneyStableCoin.BarneyStableCoin__ZeroAddress.selector);
        bsc.mint(address(0), INITIAL_MINT);
    }

    function test_mintRevertsOnZeroAmount() public {
        vm.expectRevert(BarneyStableCoin.BarneyStableCoin__MustBeMoreThanZero.selector);
        bsc.mint(recipient, 0);
    }

    function test_mintRevertsForNonOwner() public {
        bytes32 minterRole = bsc.MINTER_ROLE();

        vm.prank(attacker);
        vm.expectRevert(
            abi.encodeWithSignature("AccessControlUnauthorizedAccount(address,bytes32)", attacker, minterRole)
        );
        bsc.mint(recipient, INITIAL_MINT);
    }

    function test_mintRevertsWhenMaximumSupplyExceeded() public {
        uint256 cap = bsc.cap();

        vm.expectRevert(abi.encodeWithSignature("ERC20ExceededCap(uint256,uint256)", cap + 1, cap));

        bsc.mint(recipient, cap + 1);
    }

    function test_mintAllowsExactlyMaximumSupply() public {
        bsc.mint(recipient, bsc.cap());

        assertEq(bsc.totalSupply(), bsc.cap());
    }

    function test_mintRevertsWhenSupplyAlreadyAtCap() public {
        bsc.mint(recipient, bsc.cap());

        vm.expectRevert(abi.encodeWithSignature("ERC20ExceededCap(uint256,uint256)", bsc.cap() + 1, bsc.cap()));

        bsc.mint(recipient, 1);
    }

    // /*//////////////////////////////////////////////////////////////
    //                    BURN TESTS
    // //////////////////////////////////////////////////////////////*/
    function test_burnReducesBalanceAndSupply() public {
        bsc.mint(address(this), INITIAL_MINT);
        uint256 supplyBefore = bsc.totalSupply();

        bsc.burn(40e18);

        assertEq(bsc.balanceOf(address(this)), 60e18);
        assertEq(bsc.totalSupply(), supplyBefore - 40e18);
    }

    function test_burnRevertsOnZeroAmount() public {
        vm.expectRevert(BarneyStableCoin.BarneyStableCoin__MustBeMoreThanZero.selector);
        bsc.burn(0);
    }

    function test_burnRevertsOnExcessAmount() public {
        bsc.mint(address(this), 100e18);

        vm.expectRevert(
            abi.encodeWithSignature("ERC20InsufficientBalance(address,uint256,uint256)", address(this), 100e18, 101e18)
        );

        bsc.burn(101e18);
    }

    function test_burnRevertsOnInsufficientBalance() public {
        vm.expectRevert(
            abi.encodeWithSignature("ERC20InsufficientBalance(address,uint256,uint256)", address(this), 0, 1)
        );

        bsc.burn(1);
    }

    function test_burnRevertsForUnauthorizedAccount() public {
        bsc.mint(attacker, INITIAL_MINT);

        vm.expectRevert(
            abi.encodeWithSignature("AccessControlUnauthorizedAccount(address,bytes32)", attacker, bsc.BURNER_ROLE())
        );

        vm.prank(attacker);
        bsc.burn(50e18);
    }

    // /*//////////////////////////////////////////////////////////////
    //                    ERC20 BEHAVIOR TESTS
    // //////////////////////////////////////////////////////////////*/
    function test_transferWorks() public {
        bsc.mint(address(this), INITIAL_MINT);

        bsc.transfer(recipient, 30e18);

        assertEq(bsc.balanceOf(recipient), 30e18);
        assertEq(bsc.balanceOf(address(this)), 70e18);
    }

    function test_approveAndTransferFromWorks() public {
        bsc.mint(address(this), INITIAL_MINT);

        bsc.approve(attacker, 50e18);

        vm.prank(attacker);
        bsc.transferFrom(address(this), recipient, 30e18);

        assertEq(bsc.balanceOf(recipient), 30e18);
        assertEq(bsc.allowance(address(this), attacker), 20e18);
    }

    /*//////////////////////////////////////////////////////////////
                             PAUSE TESTS
    //////////////////////////////////////////////////////////////*/

    function test_pauserCanPause() public {
        vm.prank(pauser);
        bsc.pause();

        assertTrue(bsc.paused());
    }

    function test_nonPauserCannotPause() public {
        vm.expectRevert(
            abi.encodeWithSignature("AccessControlUnauthorizedAccount(address,bytes32)", attacker, bsc.PAUSER_ROLE())
        );
        vm.prank(attacker);
        bsc.pause();
    }

    function test_pausedTokenCannotTransfer() public {
        bsc.mint(address(this), INITIAL_MINT);

        vm.prank(pauser);
        bsc.pause();

        vm.expectRevert(abi.encodeWithSignature("EnforcedPause()"));

        bsc.transfer(recipient, 10e18);
    }

    function test_pausedTokenCannotTransferFrom() public {
        bsc.mint(recipient, INITIAL_MINT);

        vm.prank(recipient);
        bsc.approve(address(this), 50e18);

        vm.prank(pauser);
        bsc.pause();

        vm.expectRevert(abi.encodeWithSignature("EnforcedPause()"));
        bsc.transferFrom(recipient, attacker, 50e18);
    }

    function test_pausedTokenCannotMint() public {
        vm.prank(pauser);
        bsc.pause();

        vm.expectRevert(abi.encodeWithSignature("EnforcedPause()"));

        bsc.mint(recipient, INITIAL_MINT);
    }

    /**
     * @notice Authorized protocol contract can receive approved tokens while paused.
     * @dev Simulates the CoinEngine transferFrom repayment/liquidation flow.
     */
    function test_pausedTokenAllowsAuthorizedBurnerTransferFrom() public {
        address authorizedBurner = makeAddr("authorizedBurner");

        // minting tokens to the recipient
        bsc.mint(recipient, INITIAL_MINT);
        // Approving authorizedBurner use the tokens
        vm.prank(recipient);
        bsc.approve(authorizedBurner, 50e18);

        vm.startPrank(admin);
        bsc.grantRole(bsc.BURNER_ROLE(), authorizedBurner);
        vm.stopPrank();

        vm.prank(pauser);
        bsc.pause();

        vm.prank(authorizedBurner);
        bsc.transferFrom(recipient, authorizedBurner, 50e18);

        assertEq(bsc.balanceOf(authorizedBurner), 50e18);
        assertEq(bsc.balanceOf(recipient), 50e18);
        assertEq(bsc.allowance(recipient, authorizedBurner), 0);
    }

    /**
     * @notice Authorized burner can burn its own balance while paused.
     */
    function test_pausedTokenAllowsAuthorizedBurnerToBurn() public {
        bsc.mint(address(this), INITIAL_MINT);

        vm.prank(pauser);
        bsc.pause();

        bsc.burn(40e18);

        assertEq(bsc.balanceOf(address(this)), 60e18);
        assertEq(bsc.totalSupply(), 60e18);
    }

    /**
     * @notice Burner cannot transfer tokens to an arbitrary third party while paused.
     */
    function test_pausedTokenBlocksBurnerTransferToThirdParty() public {
        bsc.mint(address(this), INITIAL_MINT);

        vm.prank(pauser);
        bsc.pause();

        vm.expectRevert(abi.encodeWithSignature("EnforcedPause()"));
        bsc.transfer(recipient, 10e18);
    }

    /**
     * @notice Burner cannot use transferFrom to send tokens to an arbitrary account.
     */
    function test_pausedTokenBlocksBurnerTransferFromToThirdParty() public {
        bsc.mint(recipient, INITIAL_MINT);

        vm.prank(recipient);
        bsc.approve(address(this), 50e18);

        vm.prank(pauser);
        bsc.pause();

        vm.expectRevert(abi.encodeWithSignature("EnforcedPause()"));
        bsc.transferFrom(recipient, attacker, 50e18);
    }

    /**
     * @notice An account without BURNER_ROLE cannot exploit the recovery exception.
     */
    function test_pausedTokenBlocksUnauthorizedRecoveryTransfer() public {
        bsc.mint(recipient, INITIAL_MINT);

        vm.prank(recipient);
        bsc.approve(attacker, 50e18);

        vm.prank(pauser);
        bsc.pause();

        vm.expectRevert(abi.encodeWithSignature("EnforcedPause()"));

        vm.prank(attacker);
        bsc.transferFrom(recipient, attacker, 50e18);
    }

    /**
     * @notice An unauthorized account cannot burn while paused.
     */
    function test_pausedTokenBlocksUnauthorizedBurn() public {
        bsc.mint(attacker, INITIAL_MINT);

        vm.prank(pauser);
        bsc.pause();

        vm.expectRevert(
            abi.encodeWithSignature("AccessControlUnauthorizedAccount(address,bytes32)", attacker, bsc.BURNER_ROLE())
        );

        vm.prank(attacker);
        bsc.burn(10e18);
    }

    /**
     * @notice Authorized burner cannot burn more than its balance while paused.
     */
    function test_pausedTokenBurnRevertsOnInsufficientBalance() public {
        bsc.mint(address(this), INITIAL_MINT);

        vm.prank(pauser);
        bsc.pause();

        vm.expectRevert(
            abi.encodeWithSignature(
                "ERC20InsufficientBalance(address,uint256,uint256)", address(this), INITIAL_MINT, INITIAL_MINT + 1
            )
        );
        bsc.burn(INITIAL_MINT + 1);
    }

    function test_adminCanUnpause() public {
        vm.prank(pauser);
        bsc.pause();

        vm.prank(admin);
        bsc.unpause();

        assertFalse(bsc.paused());
    }

    function test_nonAdminCannotUnpause() public {
        vm.prank(pauser);
        bsc.pause();

        vm.expectRevert(
            abi.encodeWithSignature(
                "AccessControlUnauthorizedAccount(address,bytes32)", attacker, bsc.DEFAULT_ADMIN_ROLE()
            )
        );

        vm.prank(attacker);
        bsc.unpause();
    }

    function test_cannotPauseTwice() public {
        vm.prank(pauser);
        bsc.pause();

        vm.expectRevert(abi.encodeWithSignature("EnforcedPause()"));

        vm.prank(pauser);
        bsc.pause();
    }

    function test_cannotUnpauseWhenNotPaused() public {
        vm.expectRevert(abi.encodeWithSignature("ExpectedPause()"));

        vm.prank(admin);
        bsc.unpause();
    }

    /*//////////////////////////////////////////////////////////////
                          ROLE MANAGEMENT
    //////////////////////////////////////////////////////////////*/

    function test_adminCanGrantMinterRole() public {
        bytes32 role = bsc.MINTER_ROLE();

        vm.prank(admin);
        bsc.grantRole(role, attacker);

        assertTrue(bsc.hasRole(role, attacker));
    }

    function test_adminCanRevokeMinterRole() public {
        bytes32 role = bsc.MINTER_ROLE();

        vm.prank(admin);
        bsc.revokeRole(role, address(this));

        assertFalse(bsc.hasRole(role, address(this)));
    }

    function test_nonAdminCannotGrantRoles() public {
        bytes32 role = bsc.MINTER_ROLE();

        vm.expectRevert(
            abi.encodeWithSignature(
                "AccessControlUnauthorizedAccount(address,bytes32)", attacker, bsc.DEFAULT_ADMIN_ROLE()
            )
        );

        vm.prank(attacker);
        bsc.grantRole(role, attacker);
    }

    /*//////////////////////////////////////////////////////////////
                      DEFAULT ADMIN TRANSFER TESTS
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Only the current default admin can initiate an admin transfer.
     */
    function test_adminCanBeginDefaultAdminTransfer() public {
        vm.prank(admin);
        bsc.beginDefaultAdminTransfer(proposedAdmin);

        (address pendingAdmin,) = bsc.pendingDefaultAdmin();

        assertEq(pendingAdmin, proposedAdmin);
    }

    /**
     * @notice Unauthorized account cannot initiate admin transfer.
     */
    function test_nonAdminCannotBeginDefaultAdminTransfer() public {
        vm.expectRevert(
            abi.encodeWithSignature(
                "AccessControlUnauthorizedAccount(address,bytes32)", attacker, bsc.DEFAULT_ADMIN_ROLE()
            )
        );

        vm.prank(attacker);
        bsc.beginDefaultAdminTransfer(proposedAdmin);
    }

    /**
     * @notice Current admin remains administrator until transfer acceptance.
     */
    function test_adminRemainsUnchangedBeforeAcceptance() public {
        vm.prank(admin);
        bsc.beginDefaultAdminTransfer(proposedAdmin);

        assertTrue(bsc.hasRole(bsc.DEFAULT_ADMIN_ROLE(), admin));
        assertFalse(bsc.hasRole(bsc.DEFAULT_ADMIN_ROLE(), proposedAdmin));
    }

    /**
     * @notice Proposed admin cannot accept before the delay expires.
     */
    function test_proposedAdminCannotAcceptBeforeDelay() public {
        vm.prank(admin);
        bsc.beginDefaultAdminTransfer(proposedAdmin);

        vm.expectRevert();

        vm.prank(proposedAdmin);
        bsc.acceptDefaultAdminTransfer();
    }

    /**
     * @notice Only the nominated administrator can accept the transfer.
     */
    function test_unauthorizedAccountCannotAcceptAdminTransfer() public {
        vm.prank(admin);
        bsc.beginDefaultAdminTransfer(proposedAdmin);

        vm.warp(block.timestamp + bsc.defaultAdminDelay() + 1);

        vm.expectRevert();

        vm.prank(attacker);
        bsc.acceptDefaultAdminTransfer();
    }

    // /**
    //  * @notice Proposed admin can accept after the required delay.(Not at exact delay or before delay)
    //  */
    function test_proposedAdminCanAcceptAfterDelay() public {
        vm.prank(admin);
        bsc.beginDefaultAdminTransfer(proposedAdmin);

        vm.warp(block.timestamp + bsc.defaultAdminDelay() + 1);

        vm.prank(proposedAdmin);
        bsc.acceptDefaultAdminTransfer();

        assertTrue(bsc.hasRole(bsc.DEFAULT_ADMIN_ROLE(), proposedAdmin));
        assertFalse(bsc.hasRole(bsc.DEFAULT_ADMIN_ROLE(), admin));
    }

    /*//////////////////////////////////////////////////////////////
                     ADMIN TRANSFER HELPER
    //////////////////////////////////////////////////////////////*/
    function _completeAdminTransfer() internal {
        vm.prank(admin);
        bsc.beginDefaultAdminTransfer(proposedAdmin);

        vm.warp(block.timestamp + bsc.defaultAdminDelay() + 1);

        vm.prank(proposedAdmin);
        bsc.acceptDefaultAdminTransfer();
    }

    /*//////////////////////////////////////////////////////////////
                     ADMIN TRANSFER CANCELLATION
    //////////////////////////////////////////////////////////////*/

    function test_adminCanCancelDefaultAdminTransfer() public {
        vm.prank(admin);
        bsc.beginDefaultAdminTransfer(proposedAdmin);

        vm.prank(admin);
        bsc.cancelDefaultAdminTransfer();

        (address pendingAdmin, uint48 schedule) = bsc.pendingDefaultAdmin();

        assertEq(pendingAdmin, address(0));
        assertEq(schedule, 0);
    }

    function test_nonAdminCannotCancelDefaultAdminTransfer() public {
        vm.prank(admin);
        bsc.beginDefaultAdminTransfer(proposedAdmin);

        vm.expectRevert(
            abi.encodeWithSignature(
                "AccessControlUnauthorizedAccount(address,bytes32)", attacker, bsc.DEFAULT_ADMIN_ROLE()
            )
        );

        vm.prank(attacker);
        bsc.cancelDefaultAdminTransfer();
    }

    function test_proposedAdminCannotAcceptAfterCancellation() public {
        vm.prank(admin);
        bsc.beginDefaultAdminTransfer(proposedAdmin);

        vm.prank(admin);
        bsc.cancelDefaultAdminTransfer();

        vm.warp(block.timestamp + bsc.defaultAdminDelay() + 1);

        vm.expectRevert();

        vm.prank(proposedAdmin);
        bsc.acceptDefaultAdminTransfer();
    }

    function test_adminCanInitiateNewTransferAfterCancellation() public {
        address secondProposedAdmin = makeAddr("secondProposedAdmin");

        vm.prank(admin);
        bsc.beginDefaultAdminTransfer(proposedAdmin);

        vm.prank(admin);
        bsc.cancelDefaultAdminTransfer();

        vm.prank(admin);
        bsc.beginDefaultAdminTransfer(secondProposedAdmin);

        (address pendingAdmin,) = bsc.pendingDefaultAdmin();

        assertEq(pendingAdmin, secondProposedAdmin);
    }

    /*//////////////////////////////////////////////////////////////
                      ADMIN HANDOVER SECURITY
    //////////////////////////////////////////////////////////////*/

    function test_oldAdminCannotGrantRolesAfterHandover() public {
        _completeAdminTransfer();

        bytes32 role = bsc.MINTER_ROLE();

        vm.expectRevert(
            abi.encodeWithSignature(
                "AccessControlUnauthorizedAccount(address,bytes32)", admin, bsc.DEFAULT_ADMIN_ROLE()
            )
        );

        vm.prank(admin);
        bsc.grantRole(role, attacker);
    }

    function test_newAdminCanGrantRolesAfterHandover() public {
        _completeAdminTransfer();

        bytes32 role = bsc.MINTER_ROLE();

        vm.prank(proposedAdmin);
        bsc.grantRole(role, attacker);

        assertTrue(bsc.hasRole(role, attacker));
    }

    function test_oldAdminCannotUnpauseAfterHandover() public {
        vm.prank(pauser);
        bsc.pause();

        _completeAdminTransfer();

        vm.expectRevert(
            abi.encodeWithSignature(
                "AccessControlUnauthorizedAccount(address,bytes32)", admin, bsc.DEFAULT_ADMIN_ROLE()
            )
        );

        vm.prank(admin);
        bsc.unpause();

        assertTrue(bsc.paused());
    }

    function test_newAdminCanUnpauseAfterHandover() public {
        vm.prank(pauser);
        bsc.pause();

        _completeAdminTransfer();

        vm.prank(proposedAdmin);
        bsc.unpause();

        assertFalse(bsc.paused());
    }

    function test_adminCannotRenounceDefaultAdminDirectly() public {
        bytes32 defaultAdminRole = bsc.DEFAULT_ADMIN_ROLE();

        vm.expectRevert();

        vm.prank(admin);
        bsc.renounceRole(defaultAdminRole, admin);

        assertTrue(bsc.hasRole(defaultAdminRole, admin));
    }

    /*//////////////////////////////////////////////////////////////
                        ROLE REVOCATION SECURITY
    //////////////////////////////////////////////////////////////*/

    function test_revokedMinterCannotMint() public {
        bytes32 minterRole = bsc.MINTER_ROLE();

        vm.prank(admin);
        bsc.revokeRole(minterRole, address(this));

        vm.expectRevert(
            abi.encodeWithSignature("AccessControlUnauthorizedAccount(address,bytes32)", address(this), minterRole)
        );

        bsc.mint(recipient, INITIAL_MINT);
    }

    function test_revokedBurnerCannotBurn() public {
        bytes32 burnerRole = bsc.BURNER_ROLE();

        bsc.mint(address(this), INITIAL_MINT);

        vm.prank(admin);
        bsc.revokeRole(burnerRole, address(this));

        vm.expectRevert(
            abi.encodeWithSignature("AccessControlUnauthorizedAccount(address,bytes32)", address(this), burnerRole)
        );

        bsc.burn(10e18);
    }

    function test_revokedBurnerCannotUseRecoveryTransferWhilePaused() public {
        address authorizedBurner = makeAddr("authorizedBurner");

        bytes32 burnerRole = bsc.BURNER_ROLE();

        bsc.mint(recipient, INITIAL_MINT);

        vm.prank(recipient);
        bsc.approve(authorizedBurner, 50e18);

        vm.startPrank(admin);
        bsc.grantRole(burnerRole, authorizedBurner);
        bsc.revokeRole(burnerRole, authorizedBurner);
        vm.stopPrank();

        vm.prank(pauser);
        bsc.pause();

        vm.expectRevert(abi.encodeWithSignature("EnforcedPause()"));

        vm.prank(authorizedBurner);
        bsc.transferFrom(recipient, authorizedBurner, 50e18);

        assertEq(bsc.balanceOf(authorizedBurner), 0);
        assertEq(bsc.balanceOf(recipient), INITIAL_MINT);
    }

    /*//////////////////////////////////////////////////////////////
                        ERC20 EDGE CASES
    //////////////////////////////////////////////////////////////*/

    function test_pausedTokenBlocksZeroValueTransfer() public {
        bsc.mint(address(this), INITIAL_MINT);

        vm.prank(pauser);
        bsc.pause();

        vm.expectRevert(abi.encodeWithSignature("EnforcedPause()"));

        bsc.transfer(recipient, 0);
    }

    function test_approveWorksWhilePaused() public {
        vm.prank(pauser);
        bsc.pause();

        bsc.approve(attacker, 50e18);

        assertEq(bsc.allowance(address(this), attacker), 50e18);
    }

    function test_transferFromRevertsOnInsufficientAllowance() public {
        bsc.mint(address(this), INITIAL_MINT);

        bsc.approve(attacker, 10e18);

        vm.expectRevert(
            abi.encodeWithSignature("ERC20InsufficientAllowance(address,uint256,uint256)", attacker, 10e18, 11e18)
        );

        vm.prank(attacker);
        bsc.transferFrom(address(this), recipient, 11e18);
    }

    function test_transferFromRevertsOnInsufficientBalance() public {
        bsc.mint(recipient, 5e18);

        vm.prank(recipient);
        bsc.approve(attacker, 10e18);

        vm.expectRevert(
            abi.encodeWithSignature("ERC20InsufficientBalance(address,uint256,uint256)", recipient, 5e18, 6e18)
        );

        vm.prank(attacker);
        bsc.transferFrom(recipient, attacker, 6e18);
    }

    function test_mintAllowedAgainAfterBurningBelowCap() public {
        uint256 cap = bsc.cap();

        bsc.mint(address(this), cap);

        bsc.burn(100e18);

        bsc.mint(recipient, 100e18);

        assertEq(bsc.totalSupply(), cap);
        assertEq(bsc.balanceOf(recipient), 100e18);
    }
}
