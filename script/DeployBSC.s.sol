// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Script} from "forge-std/Script.sol";
import {BarneyStableCoin} from "../src/BarneyStableCoin.sol";
import {CoinEngine} from "../src/CoinEngine.sol";
import {HelperConfig} from "./HelperConfig.s.sol";

contract DeployBSC is Script {
    HelperConfig public helperConfig;

    address[] tokenAddresses;
    address[] priceFeedAddresses;

    function run() external returns (BarneyStableCoin, CoinEngine, HelperConfig) {
        helperConfig = new HelperConfig();
        HelperConfig.NetworkConfig memory config = helperConfig.getActiveNetworkConfig();

        tokenAddresses = new address[](2);
        tokenAddresses[0] = config.wEth;
        tokenAddresses[1] = config.wBtc;

        priceFeedAddresses = new address[](2);
        priceFeedAddresses[0] = config.wEthUsdPriceFeed;
        priceFeedAddresses[1] = config.wBtcUsdPriceFeed;

        if (block.chainid == 11155111) {
            vm.startBroadcast();
        } else {
            vm.startBroadcast(config.deployerKey);
        }

        // Temporary deployment administrator and emergency pauser.
        // These permissions will be migrated to the intended Safe/Timelock
        // authorities when governance infrastructure is deployed.
        address deployer = tx.origin;

        BarneyStableCoin bsc = new BarneyStableCoin(deployer, deployer);

        CoinEngine engine = new CoinEngine(tokenAddresses, priceFeedAddresses, address(bsc), config.treasury);

        // Authorize CoinEngine to issue and burn BSC.
        bsc.grantRole(bsc.MINTER_ROLE(), address(engine));
        bsc.grantRole(bsc.BURNER_ROLE(), address(engine));

        vm.stopBroadcast();

        return (bsc, engine, helperConfig);
    }
}
