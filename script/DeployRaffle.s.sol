// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script} from "forge-std/Script.sol";
import {HelperConfig} from "./HelperConfig.s.sol";
import {Raffle} from "../src/Raffle.sol";
import {AddConsumer, CreateSubscription, FundSubscription} from "./Interactions.s.sol";

contract DeployRaffle is Script {
    uint96 private constant LOCAL_SUBSCRIPTION_FUND = 3 ether;

    function run() external returns (Raffle, HelperConfig) {
        HelperConfig helperConfig = new HelperConfig();
        HelperConfig.NetworkConfig memory networkConfig = helperConfig
            .getActiveNetworkConfig();
        uint256 subscriptionId = networkConfig.subscriptionId;
        bytes32 gasLane = networkConfig.gasLane;
        uint256 interval = networkConfig.automationUpdateInterval;
        uint256 entranceFee = networkConfig.raffleEntranceFee;
        uint32 callbackGasLimit = networkConfig.callbackGasLimit;
        address coordinator = networkConfig.vrfCoordinator;
        uint256 deployerKey = networkConfig.deployerKey;

        if (block.chainid == 31337) {
            CreateSubscription createSubscription = new CreateSubscription();
            subscriptionId = createSubscription.createSubscription(
                coordinator,
                deployerKey
            );

            FundSubscription fundSubscription = new FundSubscription();
            fundSubscription.fundSubscription(
                coordinator,
                subscriptionId,
                deployerKey,
                LOCAL_SUBSCRIPTION_FUND
            );
        } else {
            require(subscriptionId != 0, "Set VRF_SUBSCRIPTION_ID in .env first");
        }

        vm.startBroadcast(deployerKey);
        Raffle raffle = new Raffle(
            subscriptionId,
            gasLane,
            interval,
            entranceFee,
            callbackGasLimit,
            coordinator
        );
        vm.stopBroadcast();

        AddConsumer addConsumer = new AddConsumer();
        addConsumer.addConsumer(
            address(raffle),
            coordinator,
            subscriptionId,
            deployerKey
        );

        return (raffle, helperConfig);
    }
}
