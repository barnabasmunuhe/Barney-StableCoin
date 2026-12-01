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
        vm.expectRevert(BarneyStableCoin.BarneyStableCoin__ZeroAddress.selector);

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

    function test_pausedTokenCannotMint() public {
        vm.prank(pauser);
        bsc.pause();

        vm.expectRevert(abi.encodeWithSignature("EnforcedPause()"));

        bsc.mint(recipient, INITIAL_MINT);
    }

    function test_pausedTokenCannotBurn() public {
        bsc.mint(address(this), INITIAL_MINT);

        vm.prank(pauser);
        bsc.pause();

        vm.expectRevert(abi.encodeWithSignature("EnforcedPause()"));

        bsc.burn(10e18);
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
}
