// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script, console} from "forge-std/Script.sol";
import {HelperConfig} from "./HelperConfig.s.sol";
import {DevOpsTools} from "foundry-devops/src/DevOpsTools.sol";
import {IVRFSubscriptionV2Plus} from "@chainlink-v2.5/vrf/interfaces/IVRFSubscriptionV2Plus.sol";

contract CreateSubscription is Script {
    function createSubscriptionUsingConfig() public returns (uint256) {
        HelperConfig helperConfig = new HelperConfig();
        HelperConfig.NetworkConfig memory networkConfig = helperConfig
            .getActiveNetworkConfig();
        return createSubscription(
            networkConfig.vrfCoordinator,
            networkConfig.deployerKey
        );
    }

    function createSubscription(
        address coordinator,
        uint256 deployerKey
    ) public returns (uint256 subId) {
        console.log("Creating VRF v2.5 subscription on chainId:", block.chainid);
        vm.startBroadcast(deployerKey);
        subId = IVRFSubscriptionV2Plus(coordinator).createSubscription();
        vm.stopBroadcast();
        console.log("VRF v2.5 subscription ID:", subId);
        console.log("Set VRF_SUBSCRIPTION_ID in your .env before deploying to Sepolia.");
    }

    function run() external returns (uint256) {
        return createSubscriptionUsingConfig();
    }
}

contract AddConsumer is Script {
    function addConsumer(
        address consumer,
        address coordinator,
        uint256 subId,
        uint256 deployerKey
    ) public {
        console.log("Adding VRF consumer:", consumer);
        vm.startBroadcast(deployerKey);
        IVRFSubscriptionV2Plus(coordinator).addConsumer(subId, consumer);
        vm.stopBroadcast();
    }

    function addConsumerUsingConfig(address consumer) public {
        HelperConfig helperConfig = new HelperConfig();
        HelperConfig.NetworkConfig memory networkConfig = helperConfig
            .getActiveNetworkConfig();
        require(networkConfig.subscriptionId != 0, "Set VRF_SUBSCRIPTION_ID first");
        addConsumer(
            consumer,
            networkConfig.vrfCoordinator,
            networkConfig.subscriptionId,
            networkConfig.deployerKey
        );
    }

    function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment(
            "Raffle",
            block.chainid
        );
        addConsumerUsingConfig(mostRecentlyDeployed);
    }
}

contract FundSubscription is Script {
    uint96 public constant DEFAULT_FUND_AMOUNT = 0.1 ether;

    function fundSubscriptionUsingConfig() public {
        HelperConfig helperConfig = new HelperConfig();
        HelperConfig.NetworkConfig memory networkConfig = helperConfig
            .getActiveNetworkConfig();
        require(networkConfig.subscriptionId != 0, "Set VRF_SUBSCRIPTION_ID first");
        uint256 configuredAmount = vm.envOr(
            "VRF_FUND_AMOUNT",
            uint256(DEFAULT_FUND_AMOUNT)
        );
        require(configuredAmount != 0, "Funding amount must be greater than zero");
        require(configuredAmount <= type(uint96).max, "Funding amount exceeds uint96");
        fundSubscription(
            networkConfig.vrfCoordinator,
            networkConfig.subscriptionId,
            networkConfig.deployerKey,
            uint96(configuredAmount)
        );
    }

    function fundSubscription(
        address coordinator,
        uint256 subId,
        uint256 deployerKey,
        uint96 amount
    ) public {
        console.log("Funding VRF subscription with native ETH:", subId);
        vm.startBroadcast(deployerKey);
        IVRFSubscriptionV2Plus(coordinator).fundSubscriptionWithNative{value: amount}(subId);
        vm.stopBroadcast();
    }

    function run() external {
        fundSubscriptionUsingConfig();
    }
}
