# Test setup fix

The local VRF v2.5 deployment creates and funds a native-payment subscription from the default Anvil deployer account. Foundry unit tests do not automatically give that account ETH, so `setUp()` now funds the default Anvil deployer address with test ETH before invoking `DeployRaffle.run()`.

This is test-only funding; it does not change Sepolia configuration or the deployed contract logic.
