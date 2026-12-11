// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {BarneyStableCoin} from "../../src/BarneyStableCoin.sol";
import {IERC20Errors} from "@openzeppelin/contracts/interfaces/draft-IERC6093.sol";

contract BarneyFuzzTests is Test {
    BarneyStableCoin bsc;

    function setUp() public {
        bsc = new BarneyStableCoin(address(this), address(this));

        // Authorize the test contract to perform minting and burning.
        bsc.grantRole(bsc.MINTER_ROLE(), address(this));
        bsc.grantRole(bsc.BURNER_ROLE(), address(this));
    }

    /*//////////////////////////////////////////////////////////////
                           MINT FUZZ
    //////////////////////////////////////////////////////////////*/

    function testFuzz_mintMintsExactAmount(uint256 amount) public {
        amount = bound(amount, 1, bsc.MAX_SUPPLY());

        bsc.mint(address(0x1234), amount);

        assertEq(bsc.balanceOf(address(0x1234)), amount);
    }

    function testFuzz_mintIncreasesSupply(uint256 amount) public {
        amount = bound(amount, 1, bsc.MAX_SUPPLY());

        uint256 supplyBefore = bsc.totalSupply();

        bsc.mint(address(0x1234), amount);

        assertEq(bsc.totalSupply(), supplyBefore + amount);
    }

    /*//////////////////////////////////////////////////////////////
                           BURN FUZZ
    //////////////////////////////////////////////////////////////*/

    function testFuzz_burnReducesExactAmount(uint256 mintAmount, uint256 burnAmount) public {
        mintAmount = bound(mintAmount, 1, bsc.MAX_SUPPLY());
        burnAmount = bound(burnAmount, 1, mintAmount);

        bsc.mint(address(this), mintAmount);
        bsc.burn(burnAmount);

        assertEq(bsc.balanceOf(address(this)), mintAmount - burnAmount);
        assertEq(bsc.totalSupply(), mintAmount - burnAmount);
    }

    function testFuzz_burnMoreThanBalanceReverts(uint256 mintAmount, uint256 excess) public {
        mintAmount = bound(mintAmount, 1, bsc.MAX_SUPPLY());
        excess = bound(excess, 1, type(uint128).max);

        bsc.mint(address(this), mintAmount);

        vm.expectRevert(
            abi.encodeWithSelector(
                IERC20Errors.ERC20InsufficientBalance.selector, address(this), mintAmount, mintAmount + excess
            )
        );

        bsc.burn(mintAmount + excess);
    }

    function testFuzz_mintThenBurnRestoresState(uint256 amount) public {
        amount = bound(amount, 1, bsc.MAX_SUPPLY());

        uint256 supplyBefore = bsc.totalSupply();

        bsc.mint(address(this), amount);
        bsc.burn(amount);

        assertEq(bsc.totalSupply(), supplyBefore);
        assertEq(bsc.balanceOf(address(this)), 0);
    }

    /*//////////////////////////////////////////////////////////////
                         TRANSFER FUZZ
    //////////////////////////////////////////////////////////////*/

    function testFuzz_transferPreservesTotalSupply(uint256 mintAmount, uint256 transferAmount) public {
        mintAmount = bound(mintAmount, 1, bsc.MAX_SUPPLY());
        transferAmount = bound(transferAmount, 1, mintAmount);

        address recipient = makeAddr("recipient");

        bsc.mint(address(this), mintAmount);

        uint256 supplyBefore = bsc.totalSupply();

        bsc.transfer(recipient, transferAmount);

        assertEq(bsc.totalSupply(), supplyBefore);
        assertEq(bsc.balanceOf(address(this)) + bsc.balanceOf(recipient), supplyBefore);
    }

    function testFuzz_transferReducesSenderBalance(uint256 mintAmount, uint256 transferAmount) public {
        mintAmount = bound(mintAmount, 1, bsc.MAX_SUPPLY());
        transferAmount = bound(transferAmount, 1, mintAmount);

        address recipient = makeAddr("recipient");

        bsc.mint(address(this), mintAmount);
        bsc.transfer(recipient, transferAmount);

        assertEq(bsc.balanceOf(address(this)), mintAmount - transferAmount);
        assertEq(bsc.balanceOf(recipient), transferAmount);
    }

    function testFuzz_totalSupplyEqualsSumOfBalances(uint256 amount1, uint256 amount2) public {
        uint256 maxSupply = bsc.MAX_SUPPLY();

        amount1 = bound(amount1, 1, maxSupply - 1);
        amount2 = bound(amount2, 1, maxSupply - amount1);

        address alice = makeAddr("alice");
        address bob = makeAddr("bob");

        bsc.mint(alice, amount1);
        bsc.mint(bob, amount2);

        assertEq(bsc.totalSupply(), bsc.balanceOf(alice) + bsc.balanceOf(bob));
    }
}
