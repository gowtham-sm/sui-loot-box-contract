# 🏆 Submission: Loot Box System with On-Chain Randomness

![Status](https://img.shields.io/badge/Status-Completed-success)
![Network](https://img.shields.io/badge/Network-Sui_Testnet-blue)
![Tests](https://img.shields.io/badge/Tests-11%2F11_Passing-brightgreen)
![Bonus](https://img.shields.io/badge/Bonus_Challenge-Implemented-purple)

## 📌 Submission Overview
This repository contains the fully implemented and 100% tested Sui Move smart contract for the Alkimi Gaming Hackathon. 

### 🌐 Live Testnet Deployment
The contract has been successfully deployed and the game economy initialized on the Sui Testnet. You can verify the on-chain state via Suiscan:
* **Package ID:** [`0x4ac6d656d3b11dcaaf2321cba8ef0c086a3a32bbbc601cfe998a735659476802`](https://suiscan.xyz/testnet/object/0x4ac6d656d3b11dcaaf2321cba8ef0c086a3a32bbbc601cfe998a735659476802)
* **GameConfig (Shared):** [`0x96f40d652df981fcc34bd4b11a44216523e8a64a5190a3069b530cccdbf03964`](https://suiscan.xyz/testnet/object/0x96f40d652df981fcc34bd4b11a44216523e8a64a5190a3069b530cccdbf03964)
* **AdminCap (Owned):** [`0xa9d1c7bda99a91aa694d81bbe3ad6772332c98e4a6b323eaf3ed039af12990c5`](https://suiscan.xyz/testnet/object/0xa9d1c7bda99a91aa694d81bbe3ad6772332c98e4a6b323eaf3ed039af12990c5)

### 🎯 Technical Achievements
1. **Core Requirements Met (30%):** Full object lifecycle implementation (purchase, open, transfer, manual burn). Computation optimized to the network minimum baseline (0.001 SUI).
2. **Secure Randomness (35%):** Strict implementation of `sui::random` utilizing an `entry` function to physically prevent cross-contract reroll exploits.
3. **Bonus Challenge Achieved:** The 30-pull Pity System is fully implemented using Sui Dynamic Fields to track per-user state securely on the `GameConfig` object.
4. **100% Test Coverage (20%):** Includes 11/11 passing tests with rigorous local mocking of the system randomness beacon. Zero compiler warnings.

### 🧪 How to Verify
Clone this branch and run the test suite locally:
```bash
sui move test