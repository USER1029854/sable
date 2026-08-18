# Contract Inventory

Every address in the resolved trust graph. **All are source-verified** (no black-box contracts in the value path).

| Contract | Address | Verified | Role | Source location |
|---|---|---|---|---|
| ActivePool | `0x0ccb12c9fb1e1252e60d29ac5c4fdc0640edd72c` | ✅ | TARGET — holds BNB collateral, tracks USDS debt | `src/sable-core/ActivePool_0x0ccb12c9/` |
| BorrowerOperations | `0xa49bec2146fbeea7314cdbe0fd222419b0c0602f` | ✅ | Open/adjust/close troves; can move ActivePool BNB & mint USDS | `src/sable-core/BorrowerOperations_0xa49bec21/` |
| TroveManager | `0xec035081376ce975ba9eaf28dfec7c7a4c483b85` | ✅ | Liquidations & redemptions; can move ActivePool BNB & burn/mint USDS | `src/sable-core/TroveManager_0xec035081/` |
| StabilityPool | `0x598913568093ab9f3d549236eb98388271073f18` | ✅ | Absorbs liquidations; can pull ActivePool BNB & burn USDS | `src/sable-core/StabilityPool_0x59891356/` |
| DefaultPool | `0x654ed83ab231550001fc1d2281b78fcd84121088` | ✅ | Holds redistributed (pending) BNB/debt; feeds ActivePool | `src/sable-core/DefaultPool_0x654ed83a/` |
| USDSToken | `0x0c6ed1e73ba73b8441868538e210ebd5dd240fa0` | ✅ | The USDS stablecoin (debt token) | `src/sable-core/USDSToken_0x0c6ed1e7/` |
| SABLEToken | `0x1ee098cbaf1f846d5df1993f7e2d10afb35a878d` | ✅ | SABLE governance/reward token (100M fixed) | `src/sable-core/SABLEToken_0x1ee098cb/` |
| SystemState | `0x698ad77e62679c8e6acfafea03547c38fc5ec0ad` | ✅ | Holds MCR/CCR/fee params (config authority) | `src/sable-core/SystemState_0x698ad77e/` |
| PriceFeed | `0xa5220fd82c098b7f1c711e2f1c1d599ccfbcdcb3` | ✅ | BNB/USD price; Pyth primary + Chainlink fallback | `src/sable-core/PriceFeed_0xa5220fd8/` |
| SortedTroves | `0x97c131c309a04bfa1aae82856d64b696b89dc87c` | ✅ | Ordered list of troves by ICR | `src/sable-core/SortedTroves_0x97c131c3/` |
| TroveHelper | `0xd1bf4d208028cbfe65c6b4d68c12e68f5f3d80f8` | ✅ | Liquidation/redemption math helper (owner NOT renounced) | `src/sable-core/TroveHelper_0xd1bf4d20/` |
| SableStakingV2 | `0xfbc81aeb7e5c11d4a60a0690db9f36f93e25b16c` | ✅ | Stake SABLE-LP; earn USDS/BNB fees | `src/sable-core/SableStakingV2_0xfbc81aeb/` |
| CommunityIssuance | `0x7fd517b06b898f1a6081e0891265516f83dc9c9e` | ✅ | SABLE emissions to StabilityPool (owner=Safe) | `src/sable-core/CommunityIssuance_0x7fd517b0/` |
| SableRewarder | `0x23d253f1ab38a1ec8c05103232b4efafb6a1bdeb` | ✅ | SABLE emissions to stakers (owner=Safe) | `src/sable-core/SableRewarder_0x23d253f1/` |
| OracleRateCalculation | `0x76dcd40843c1de96839bf83790257a36011e6632` | ✅ | Stateless oracle-rate math helper | `src/sable-core/OracleRateCalculation_0x76dcd408/` |
| EACAggregatorProxy | `0x0567f2323251f0aab15c8dfb1967e4e8a7d42aee` | ✅ | Chainlink BNB/USD feed proxy (canonical) | `src/oracles/EACAggregatorProxy_0x0567f232/` |
| AccessControlledOCR2Aggregator | `0xa6e8fee84f9bd528ad71917c9ddbb1fd3214f280` | ✅ | Chainlink OCR2 aggregator (off-chain fed) | `src/oracles/AccessControlledOCR2Aggregator_0xa6e8fee8/` |
| ERC1967Proxy (Pyth) | `0x4d7e825f80bdf85e913e0dd2a2d54927e9de1594` | ✅ | Canonical Pyth on BSC (proxy) | `src/oracles/ERC1967Proxy_0x4d7e825f/` |
| PythUpgradable | `0x825c0390f379c631f3cf11a82a37d20bddf93c07` | ✅ | Pyth implementation (off-chain fed) | `src/oracles/PythUpgradable_0x825c0390/` |
| PancakePair | `0xa0d4e270d9eb4e41f7ab02337c21692d7eecccb0` | ✅ | SABLE/WBNB LP (staked in SableStaking) | `src/amm/PancakePair_0xa0d4e270/` |
| PancakeFactory | `0xca143ce32fe78f1f7019d7d551a6402fc5350c73` | ✅ | PancakeSwap V2 factory (canonical) | `src/amm/PancakeFactory_0xca143ce3/` |
| WBNB | `0xbb4cdb9cbd36b01bd1cbaebf2de08d9173bc095c` | ✅ | Wrapped BNB (canonical) | `src/amm/WBNB_0xbb4cdb9c/` |
| GnosisSafeProxy (Sable multisig) | `0x57e56130b9ca6653f390239fd31f1cdff7f73dc9` | ✅ | 3-of-5 Safe; owns CommunityIssuance & SableRewarder | `src/safe/GnosisSafeProxy_0x57e56130/` |
| GnosisSafeProxy (Chainlink) | `0xcb6754d5e11c4b70601d0f2068ea62089325979b` | ✅ | Chainlink's Safe; owns the BNB/USD aggregator | `src/safe/GnosisSafeProxy_0xcb6754d5/` |
| GnosisSafeL2 | `0x3e5c63644e683549055b9be8653de26e0b4cd36e` | ✅ | Safe v1.3.0 L2 singleton (canonical) | `src/safe/GnosisSafeL2_0x3e5c6364/` |
| SimpleWriteAccessController | `0x5324dd615144dfc18a290d50172789699aec34ee` | ✅ | Chainlink billing access controller | `src/external/SimpleWriteAccessController_billing_0x5324dd61/` |
| SimpleWriteAccessController | `0xa347e4d65be5e355efd3afe97f2facded7061ac6` | ✅ | Chainlink requester access controller | `src/external/SimpleWriteAccessController_requester_0xa347e4d6/` |
| LinkToken | `0x404460c6a5ede2d891e8297795264fde62adbb75` | ✅ | Chainlink LINK token on BSC | `src/external/LinkToken_0x404460c6/` |
