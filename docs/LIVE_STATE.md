# Live Authority & Configuration State

**Chain:** BSC (56) · **Snapshot block:** 116600039 · read directly from BSC RPC.

All values below are live on-chain reads, not inferred from source.

## Ownership (who controls each contract *right now*)

| Contract | `owner()` | Status |
|---|---|---|
| ActivePool (TARGET) | `0x0000000000000000000000000000000000000000` | renounced ✅ |
| BorrowerOperations | `0x0000000000000000000000000000000000000000` | renounced ✅ |
| TroveManager | `0x0000000000000000000000000000000000000000` | renounced ✅ |
| StabilityPool | `0x0000000000000000000000000000000000000000` | renounced ✅ |
| DefaultPool | `0x0000000000000000000000000000000000000000` | renounced ✅ |
| USDSToken | `—` | no owner (immutable minters) |
| SABLEToken | `—` | no owner (fixed supply) |
| SystemState | `0x0000000000000000000000000000000000000000` | renounced ✅ → **params frozen** |
| PriceFeed | `0x0000000000000000000000000000000000000000` | renounced ✅ → **oracle wiring frozen** |
| SortedTroves | `0x0000000000000000000000000000000000000000` | renounced ✅ |
| TroveHelper | `0x812ed55fefc21ef2834c02e42f5b371480c6c636` | **NOT renounced — live EOA** |
| SableStakingV2 | `0x0000000000000000000000000000000000000000` | renounced ✅ |
| CommunityIssuance | `0x57e56130b9ca6653f390239fd31f1cdff7f73dc9` | **Safe (3/5)** |
| SableRewarder | `0x57e56130b9ca6653f390239fd31f1cdff7f73dc9` | **Safe (3/5)** |
| OracleRateCalculation | `—` | stateless |

- **TroveHelper owner EOA:** `0x812ed55fefc21ef2834c02e42f5b371480c6c636` — can re-call `setAddresses(...)` to re-point the liquidation-math helper's `systemState`/`sortedTroves`/`activePool`/`defaultPool` references that TroveManager consumes during liquidations & redemptions.

## SystemState — economic parameters (owner renounced → immutable)

| Param | Raw | Human |
|---|---|---|
| MCR (min collateral ratio) | 1100000000000000000 | 110% |
| CCR (critical collateral ratio) | 1500000000000000000 | 150% |
| Min net debt | 90000000000000000000 | 90 USDS |
| Borrowing fee floor | 500000000000000 | 0.050% |
| Redemption fee floor | 500000000000000 | 0.050% |
| USDS gas compensation | 10000000000000000000 | 10 USDS |

## PriceFeed — oracle state (owner renounced → sources frozen)

- **status:** `0` = `pythWorking` (Pyth primary healthy)
- **lastGoodPrice:** 698.8695 USD / BNB
- **Pyth (primary):** `0x4d7e825f80bdf85e913e0dd2a2d54927e9de1594` · BNB/USD feed id `0x2f95862b045670cd22bee3114c39763a4a08beeb663b145d283c31d7d1101c4f`
- **Chainlink (fallback):** `0x0567f2323251f0aab15c8dfb1967e4e8a7d42aee`
- **Pyth staleness `age`:** 120 s · **Chainlink `TIMEOUT`:** 14400 s (4h)
- **Max divergence between oracles:** 5.0%

## Pools — real balances vs claimed

| Pool | raw BNB | tracked `getBNB()` | USDS debt / deposits |
|---|---|---|---|
| ActivePool (TARGET) | 874.4148 | 874.4148 | 92,032.33 debt |
| DefaultPool | 0.0000 | 0.0000 | 0.00 debt |
| StabilityPool | 0.0000 | 0.0000 | 6,579.36 deposits |

- ActivePool raw balance **exactly matches** tracked `getBNB()` (874.4148 BNB) — no untracked forced-send discrepancy.
- StabilityPool holds only 6,579 USDS against 92,032 USDS system debt (thin liquidation backstop — noted as state, not a verdict).

## Tokens

- **USDS** total supply: 92,032.33 — equals ActivePool tracked debt (92,032.33); DefaultPool debt 0 → accounting coherent.
- **USDS minters/burners (immutable, set in constructor):**
  - BorrowerOperations: `0xa49bec2146fbeea7314cdbe0fd222419b0c0602f`
  - StabilityPool: `0x598913568093ab9f3d549236eb98388271073f18`
  - TroveManager: `0xec035081376ce975ba9eaf28dfec7c7a4c483b85`
- No minter outside BorrowerOperations / StabilityPool / TroveManager. No hidden token authority.
- **SABLE** total supply: 100,000,000 (fixed).

## Sable governance multisig (Gnosis Safe)

- **Address:** `0x57e56130b9ca6653f390239fd31f1cdff7f73dc9` · **Threshold:** 3-of-5 · **singleton:** `0x3e5c63644e683549055b9be8653de26e0b4cd36e` (canonical Safe v1.3.0 L2)
- **Scope of power:** owns `CommunityIssuance` and `SableRewarder` only → controls SABLE reward *emissions*. It does **not** own the borrowing system or the ActivePool collateral (those are renounced).
- **Signers:**
  - `0x64638adb1e882678ec8f6f6aacae648828cc7893`
  - `0x6c110b761a9c93b3190c105282fbb491ce48caf3`
  - `0x535cb34dc5de10a16c32dbd336c61fe40cf8fb26`
  - `0x14ba0d857c496c03a8c8d5fcc6c92d30df804775`
  - `0x08b37669337af0484aaf9c58f240e50ee8d928ec`

  > Note: signer `0x64638adb1e882678ec8f6f6aacae648828cc7893` is also the current first/last entry in SortedTroves (an active trove holding ~204 BNB).
