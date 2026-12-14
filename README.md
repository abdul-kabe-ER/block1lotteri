# Foundry Smart Contract Lottery — VRF v2.5

This project is based on Patrick Collins' Foundry Smart Contract Lottery course. The raffle accepts native ETH, waits for the configured interval, requests verifiable randomness from Chainlink VRF v2.5, and transfers the pot to the selected winner.

## Current configuration

- Solidity: `^0.8.19`
- Chainlink VRF: v2.5
- VRF payment mode: native token (ETH on Sepolia)
- Local development: Anvil + `VRFCoordinatorV2_5Mock`
- Sepolia coordinator: `0x9DdfaCa8183c41ad55329BdeeD9F6A8d53168B1B`
- Sepolia key hash: `0x787d74caea10b2b357790d5b5247c2f63d1d91572a9846f780606e4d953677ae`

The coordinator and key hash above match Chainlink's current VRF v2.5 Sepolia documentation. Check the official [supported networks](https://docs.chain.link/vrf/v2-5/supported-networks) page again before a future deployment.

## Requirements

- Git
- Foundry (`forge`, `cast`, `anvil`)
- WSL/Ubuntu or another supported shell

## Build and test

```bash
forge build
forge test
forge fmt --check
```

## Run locally with Anvil

Terminal 1:

```bash
anvil
```

Terminal 2:

```bash
forge script script/DeployRaffle.s.sol:DeployRaffle --rpc-url http://127.0.0.1:8545 --broadcast -vvvv
```

The local deployment script creates a VRF v2.5 mock coordinator, creates and funds a native-payment subscription, deploys `Raffle`, and registers it as a consumer. Local mock fulfillment is exercised by the unit tests.

## Deploy to Sepolia

1. Copy `.env.example` to `.env` (or use the empty local `.env` template) and set:
   - `SEPOLIA_RPC_URL` to your Sepolia RPC endpoint.
   - `PRIVATE_KEY` to a dedicated Sepolia test wallet funded with Sepolia ETH.
   - `VRF_SUBSCRIPTION_ID` to your numeric Chainlink VRF v2.5 subscription ID.
   - `ETHERSCAN_API_KEY` for contract verification.

   Foundry loads `.env` automatically. Do not commit it, source it into logs, or share its contents.
2. Create a **VRF v2.5** subscription at [vrf.chain.link/sepolia](https://vrf.chain.link/sepolia) while connected to Sepolia. The connected wallet must be the same wallet configured in `PRIVATE_KEY`, so it can add consumers.
   You can also create the subscription from the terminal:

   ```bash
   forge script script/Interactions.s.sol:CreateSubscription --rpc-url sepolia --broadcast -vvvv
   ```

   Copy the printed subscription ID into `VRF_SUBSCRIPTION_ID`.
3. Fund the subscription with Sepolia ETH using its **native payment** option. This balance pays Chainlink VRF and is separate from the ETH users send to enter the raffle. The script below funds it with `0.1 ETH` by default. To choose another amount, set optional `VRF_FUND_AMOUNT` to a wei value, for example `200000000000000000` for `0.2 ETH`:

   ```bash
   VRF_FUND_AMOUNT=200000000000000000 forge script script/Interactions.s.sol:FundSubscription --rpc-url sepolia --broadcast -vvvv
   ```

   Omit `VRF_FUND_AMOUNT` to use the default.
4. Deploy and automatically submit the source for Etherscan verification:

```bash
forge script script/DeployRaffle.s.sol:DeployRaffle --rpc-url sepolia --broadcast --verify -vvvv
```

The Sepolia deployer checks that `VRF_SUBSCRIPTION_ID` is non-zero, deploys the raffle using the configured Sepolia VRF v2.5 coordinator and gas lane, and adds the new raffle as a subscription consumer. `Raffle` requests randomness with native ETH payment. After the script completes, open the deployed address on [Sepolia Etherscan](https://sepolia.etherscan.io/) and confirm its contract source is marked **Verified**.

If automatic verification fails, the deployment details (including constructor arguments) are in Foundry's `broadcast/DeployRaffle.s.sol/11155111/run-latest.json`. Use those constructor arguments with `forge verify-contract --chain sepolia <RAFFLE_ADDRESS> src/Raffle.sol:Raffle --constructor-args <ABI_ENCODED_ARGS> --watch`.

After deployment, register a Chainlink Automation upkeep for `checkUpkeep`/`performUpkeep` if you want the raffle to run automatically on Sepolia. Automation registration is a separate step from VRF subscription setup.

## Important safety notes

- Never share or commit `.env`, private keys, or seed phrases.
- Use a dedicated test wallet, not a wallet holding real funds.
- The current raffle entry asset is ETH. USDC entry and a MetaMask frontend are separate future features and are not included in this VRF migration.
