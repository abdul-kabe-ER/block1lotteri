// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {VRFCoordinatorV2_5Mock} from "@chainlink-v2.5/vrf/mocks/VRFCoordinatorV2_5Mock.sol";
import {Script} from "forge-std/Script.sol";

contract HelperConfig is Script {
    NetworkConfig public activeNetworkConfig;

    struct NetworkConfig {
        uint256 subscriptionId;
        bytes32 gasLane;
        uint256 automationUpdateInterval;
        uint256 raffleEntranceFee;
        uint32 callbackGasLimit;
        address vrfCoordinator;
        uint256 deployerKey;
    }

    uint256 public constant DEFAULT_ANVIL_PRIVATE_KEY =
        0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80;

    // Chainlink VRF v2.5 Sepolia configuration (native ETH payment).
    address public constant SEPOLIA_VRF_COORDINATOR =
        0x9DdfaCa8183c41ad55329BdeeD9F6A8d53168B1B;
    bytes32 public constant SEPOLIA_KEY_HASH =
        0x787d74caea10b2b357790d5b5247c2f63d1d91572a9846f780606e4d953677ae;

    event HelperConfig__CreatedMockVRFCoordinator(address indexed vrfCoordinator);

    function getActiveNetworkConfig() external view returns (NetworkConfig memory) {
        return activeNetworkConfig;
    }

    constructor() {
        if (block.chainid == 11155111) {
            activeNetworkConfig = getSepoliaEthConfig();
        } else if (block.chainid == 31337) {
            activeNetworkConfig = getOrCreateAnvilEthConfig();
        } else {
            revert("Unsupported network: use Anvil or Sepolia");
        }
    }

    function getSepoliaEthConfig()
        public
        returns (NetworkConfig memory config)
    {
        config = NetworkConfig({
            subscriptionId: vm.envOr("VRF_SUBSCRIPTION_ID", uint256(0)),
            gasLane: SEPOLIA_KEY_HASH,
            automationUpdateInterval: 30,
            raffleEntranceFee: 0.01 ether,
            callbackGasLimit: 500000,
            vrfCoordinator: SEPOLIA_VRF_COORDINATOR,
            deployerKey: vm.envUint("PRIVATE_KEY")
        });
    }

    function getOrCreateAnvilEthConfig()
        public
        returns (NetworkConfig memory config)
    {
        if (activeNetworkConfig.vrfCoordinator != address(0)) {
            return activeNetworkConfig;
        }

        // The mock charges zero for local requests; native-payment mode is still exercised.
        vm.startBroadcast(DEFAULT_ANVIL_PRIVATE_KEY);
        VRFCoordinatorV2_5Mock coordinator = new VRFCoordinatorV2_5Mock(
            0,
            0,
            1e18
        );
        vm.stopBroadcast();

        emit HelperConfig__CreatedMockVRFCoordinator(address(coordinator));

        config = NetworkConfig({
            subscriptionId: 0,
            gasLane: bytes32(uint256(1)),
            automationUpdateInterval: 30,
            raffleEntranceFee: 0.01 ether,
            callbackGasLimit: 500000,
            vrfCoordinator: address(coordinator),
            deployerKey: DEFAULT_ANVIL_PRIVATE_KEY
        });
    }
}
