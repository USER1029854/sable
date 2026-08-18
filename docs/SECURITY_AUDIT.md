# Security Audit — Sable (ActivePool-rooted system), BSC

**Scope:** the 15 in-scope Sable core contracts (`src/sable-core/`) reachable from the target
ActivePool `0x0ccb12c9…`, as deployed on BNB Smart Chain, at the live configuration recorded in
`state/live_state.json` (block 116,600,039). External dependencies (Pyth, Chainlink, PancakeSwap,
Gnosis Safe, OZ TimelockController) are treated as trust boundaries, evidenced but not re-audited.

**Adversary model:** hostile, unprivileged, well-resourced — flash loans, many addresses, atomic
multi-step txs, arbitrary composition, hostile-but-standards-compliant tokens, extreme inputs,
patience. Excluded: ordering/front-running/sandwich, exploits needing other users to act mid-attack,
and privileged parties using their own legitimate powers.

## Verdict

**No unprivileged-attacker vulnerability found — neither an economic (disproportionate-profit)
exploit nor an unauthorized-access/control path.** Sable is a faithful, careful fork of Liquity
v1; its shared building blocks are byte-identical to OZ/Liquity upstream (`state/INTEGRITY.md`),
and its deviations from Liquity (Pyth pull-oracle, externalized `SystemState` behind an OZ
TimelockController, a bounded oracle-rate fee surcharge, and SABLE-LP staking/emissions) are each
implemented soundly. All 96 state-changing entry points are accounted for below; every
value-moving path is either guarded to the correct internal caller or permissionless by design
with correct economic logic.

Residual risk lives where the code says it does and is **out of the unprivileged-attacker scope**:
(a) governance authorities using legitimate powers — the SABLE Safe (3/5), the `SystemState`
timelock, and the live `TroveHelper` owner EOA; and (b) the off-chain oracle operators (Pyth
publishers, Chainlink OCR2). These are itemized in "Trust boundaries" and `docs/UNRESOLVED.md`.

## Methodology

1. Mechanically enumerated every external/public function, `receive`, and `fallback` from the
   deployed ABIs (`tools/` + `docs/_entrypoints_table.md`) — **before** triage.
2. Read the guard on each and confirmed it against live state (owner/role/immutable reads).
3. Built the state write→read dependency map and worked the composition, repetition, and
   boundary cases an attacker can stage single-handedly.
4. Checked every signature/secret-gated path for a defeatable secret or hardcoded key, including
   a bytecode-constant scan of the one unverified contract in the authority path (the timelock).
5. Audited the code **as configured** — checked the live parameters for coherence and for any
   value that makes a guard vacuous.

---

# Artifact 1 — Complete entry-point enumeration

Every externally-reachable **state-changing** function (96 incl. `receive`), with the guard that
protects it and the one-line reason an arbitrary caller cannot abuse it. View/pure getters are
omitted (read-only; none write state). "FROZEN" = setter already ran and renounced ownership, so
the function reverts for every caller now.

### ActivePool

| Function | Mut | Guard / why an arbitrary caller can't abuse it |
|---|---|---|
| `decreaseUSDSDebt(uint256)` | nonpayable | onlyBO/TM/SP |
| `increaseUSDSDebt(uint256)` | nonpayable | onlyBO/TM |
| `sendBNB(address,uint256)` | nonpayable | onlyBO/TM/SP (_requireCallerIsBOorTroveMorSP) |
| `setAddresses(address,address,address,address)` | nonpayable | onlyOwner + _renounceOwnership() → one-shot; owner=0x0 now (FROZEN) |
| `receive()` | payable | onlyBO/DefaultPool |

### BorrowerOperations

| Function | Mut | Guard / why an arbitrary caller can't abuse it |
|---|---|---|
| `addColl(address,address,bytes[])` | payable | permissionless (own trove) |
| `adjustTrove(tuple,bytes[])` | payable | permissionless (msg.sender==borrower asserted) |
| `claimCollateral()` | nonpayable | permissionless (own surplus only, via CollSurplusPool) |
| `closeTrove(bytes[])` | nonpayable | permissionless (own trove; must repay debt) |
| `moveBNBGainToTrove(address,address,address,bytes[])` | payable | onlyStabilityPool |
| `openTrove(uint256,uint256,address,address,bytes[])` | payable | permissionless (user opens own trove; ICR/TCR checks, fee) |
| `repayUSDS(uint256,address,address,bytes[])` | nonpayable | permissionless (own trove) |
| `setAddresses(tuple)` | nonpayable | onlyOwner + _renounceOwnership() → FROZEN |
| `withdrawColl(uint256,address,address,bytes[])` | nonpayable | permissionless (own trove; ICR/TCR checks) |
| `withdrawUSDS(uint256,uint256,address,address,bytes[])` | nonpayable | permissionless (own trove; mints own debt) |

### CommunityIssuance

| Function | Mut | Guard / why an arbitrary caller can't abuse it |
|---|---|---|
| `balanceSABLE()` | nonpayable | view-ish (returns balanceOf) |
| `issueSABLE()` | nonpayable | onlyStabilityPool |
| `sendSABLE(address,uint256)` | nonpayable | onlyStabilityPool |
| `setParams(address,address,uint256)` | nonpayable | onlyOwner (init once, !initialized) |
| `transferOwnership(address)` | nonpayable | onlyOwner (Safe) |
| `updateRewardPerSec(uint256)` | nonpayable | onlyOwner (Safe) |

### DefaultPool

| Function | Mut | Guard / why an arbitrary caller can't abuse it |
|---|---|---|
| `decreaseUSDSDebt(uint256)` | nonpayable | onlyTroveManager |
| `increaseUSDSDebt(uint256)` | nonpayable | onlyTroveManager |
| `sendBNBToActivePool(uint256)` | nonpayable | onlyTroveManager |
| `setAddresses(address,address)` | nonpayable | onlyOwner + _renounceOwnership() → FROZEN |
| `receive()` | payable | onlyActivePool |

### PriceFeed

| Function | Mut | Guard / why an arbitrary caller can't abuse it |
|---|---|---|
| `fetchPrice(bytes[])` | nonpayable | onlyself/BO/TM/SP (_restrictCaller); price is Pyth-signed + Chainlink-checked |
| `setAddresses(address,address,address,address,address,bytes32,bytes[])` | payable | onlyOwner + _renounceOwnership() → FROZEN |
| `receive()` | payable | ? |

### SABLEToken

| Function | Mut | Guard / why an arbitrary caller can't abuse it |
|---|---|---|
| `approve(address,uint256)` | nonpayable | permissionless |
| `decreaseAllowance(address,uint256)` | nonpayable | permissionless |
| `increaseAllowance(address,uint256)` | nonpayable | permissionless |
| `permit(address,address,uint256,uint256,uint8,bytes32,bytes32)` | nonpayable | EIP-2612 sig; chainId+addr(this) bound, nonce replay-safe |
| `transfer(address,uint256)` | nonpayable | permissionless ERC20 (valid-recipient guard) |
| `transferFrom(address,address,uint256)` | nonpayable | permissionless |

### SableRewarder

| Function | Mut | Guard / why an arbitrary caller can't abuse it |
|---|---|---|
| `balanceSABLE()` | nonpayable | returns balanceOf |
| `issueSABLE()` | nonpayable | onlySableStaking |
| `setParams(address,address,uint256)` | nonpayable | onlyOwner (init once) |
| `transferOwnership(address)` | nonpayable | onlyOwner (Safe) |
| `updateRewardPerSec(uint256)` | nonpayable | onlyOwner (Safe) |

### SableStakingV2

| Function | Mut | Guard / why an arbitrary caller can't abuse it |
|---|---|---|
| `increaseF_BNB(uint256)` | nonpayable | onlyTroveManager |
| `increaseF_SABLE(uint256)` | nonpayable | onlySableRewarder |
| `increaseF_USDS(uint256)` | nonpayable | onlyBorrowerOperations |
| `renounceOwnership()` | nonpayable | onlyOwner (already renounced) |
| `setAddresses(address,address,address,address,address,address)` | nonpayable | onlyOwner; owner=0x0 (FROZEN) |
| `setSableLPAddress(address)` | nonpayable | onlyOwner; owner=0x0 (FROZEN) |
| `stake(uint256)` | nonpayable | permissionless (stakes own LP; gains snapshotted) |
| `unstake(uint256)` | nonpayable | permissionless (own stake) |
| `receive()` | payable | onlyActivePool |

### SortedTroves

| Function | Mut | Guard / why an arbitrary caller can't abuse it |
|---|---|---|
| `insert(tuple)` | nonpayable | onlyBO/TM |
| `reInsert(tuple)` | nonpayable | onlyBO/TM |
| `remove(address)` | nonpayable | onlyTroveManager |
| `setParams(uint256,address,address)` | nonpayable | onlyOwner (init once); FROZEN |

### StabilityPool

| Function | Mut | Guard / why an arbitrary caller can't abuse it |
|---|---|---|
| `offset(uint256,uint256)` | nonpayable | onlyTroveManager |
| `ownerTriggerIssuance()` | nonpayable | onlyCommunityIssuance |
| `provideToSP(uint256,address)` | nonpayable | permissionless (deposits own USDS) |
| `registerFrontEnd(uint256)` | nonpayable | permissionless (kickback≤100%, no deposit yet) |
| `setParams(address,address,address,address,address,address,address,address)` | nonpayable | onlyOwner (init once); owner=0x0 (FROZEN) |
| `withdrawBNBGainToTrove(address,address,bytes[])` | nonpayable | permissionless (own gain→own trove) |
| `withdrawFromSP(uint256,bytes[])` | nonpayable | permissionless (own deposit; blocks if under-coll troves) |
| `receive()` | payable | onlyActivePool |

### SystemState

| Function | Mut | Guard / why an arbitrary caller can't abuse it |
|---|---|---|
| `setBorrowingFeeFloor(uint256)` | nonpayable | onlyTimeLock |
| `setCCR(uint256)` | nonpayable | onlyTimeLock |
| `setConfigs(address,uint256,uint256,uint256,uint256,uint256,uint256)` | nonpayable | onlyOwner + _renounceOwnership() → one-shot; owner=0x0 (FROZEN) |
| `setMCR(uint256)` | nonpayable | onlyTimeLock (OZ TimelockController) |
| `setMinNetDebt(uint256)` | nonpayable | onlyTimeLock |
| `setRedemptionFeeFloor(uint256)` | nonpayable | onlyTimeLock |
| `setUSDSGasCompensation(uint256)` | nonpayable | onlyTimeLock |

### TroveHelper

| Function | Mut | Guard / why an arbitrary caller can't abuse it |
|---|---|---|
| `setAddresses(address,address,address,address,address,address)` | nonpayable | onlyOwner (LIVE EOA 0x812ed55f — governance; view-only outputs consumed by TM) |

### TroveManager

| Function | Mut | Guard / why an arbitrary caller can't abuse it |
|---|---|---|
| `addTroveOwnerToArray(address)` | nonpayable | onlyBorrowerOperations |
| `applyPendingRewards(address)` | nonpayable | onlyBorrowerOperations |
| `batchLiquidateTroves(address[],bytes[])` | nonpayable | permissionless (bounded by ICR) |
| `closeTrove(address)` | nonpayable | onlyBorrowerOperations |
| `decayBaseRateFromBorrowing()` | nonpayable | onlyBorrowerOperations |
| `decreaseTroveColl(address,uint256)` | nonpayable | onlyBorrowerOperations |
| `decreaseTroveDebt(address,uint256)` | nonpayable | onlyBorrowerOperations |
| `increaseTroveColl(address,uint256)` | nonpayable | onlyBorrowerOperations |
| `increaseTroveDebt(address,uint256)` | nonpayable | onlyBorrowerOperations |
| `liquidate(address,bytes[])` | nonpayable | permissionless (only liquidates under-MCR troves; by design) |
| `liquidateTroves(uint256,bytes[])` | nonpayable | permissionless (bounded by ICR) |
| `redeemCollateral(uint256,address,address,address,uint256,uint256,uint256,bytes[])` | nonpayable | permissionless (face-value USDS→BNB, fee) |
| `removeStake(address)` | nonpayable | onlyBorrowerOperations |
| `setAddresses(tuple)` | nonpayable | onlyOwner + _renounceOwnership() → FROZEN |
| `setTroveStatus(address,uint256)` | nonpayable | onlyBorrowerOperations |
| `updateStakeAndTotalStakes(address)` | nonpayable | onlyBorrowerOperations |
| `updateTroveRewardSnapshots(address)` | nonpayable | onlyBorrowerOperations |

### USDSToken

| Function | Mut | Guard / why an arbitrary caller can't abuse it |
|---|---|---|
| `approve(address,uint256)` | nonpayable | permissionless ERC20 |
| `burn(address,uint256)` | nonpayable | onlyBO/TM/SP |
| `decreaseAllowance(address,uint256)` | nonpayable | permissionless |
| `increaseAllowance(address,uint256)` | nonpayable | permissionless |
| `mint(address,uint256)` | nonpayable | onlyBorrowerOperations |
| `permit(address,address,uint256,uint256,uint8,bytes32,bytes32)` | nonpayable | EIP-2612 sig; chainId+addr(this) bound, nonce replay-safe |
| `returnFromPool(address,address,uint256)` | nonpayable | onlyTM/SP |
| `sendToPool(address,address,uint256)` | nonpayable | onlyStabilityPool |
| `transfer(address,uint256)` | nonpayable | permissionless ERC20 (valid-recipient guard) |
| `transferFrom(address,address,uint256)` | nonpayable | permissionless ERC20 |

---

# Artifact 2 — State-dependency & composition map

The plumbing functions (all `onlyBorrowerOperations`/`onlyTroveManager`/`onlyStabilityPool`)
only ever run inside a parent user operation, so the interesting compositions are between the
**permissionless** entry points and the state they share. Key shared state and its writers/readers:

| State | Written by | Read by (trusted for value) |
|---|---|---|
| `Troves[b].coll/debt`, `stakes`, `totalStakes` | BO (open/adjust/close), TM (liquidate/redeem/redistribute) | ICR/TCR checks, liquidation eligibility, redemption ordering |
| `L_BNB`, `L_USDSDebt` (redistribution accumulators) | TM (redistribute on liquidation) | `applyPendingRewards` / `getPendingRewards` on next trove touch |
| `baseRate`, `lastFeeOperationTime` | TM (redeem ↑, borrow-decay) | borrowing & redemption fee rate |
| `P`, `S`, `G`, epoch/scale (SP) | SP `offset` (TM), `_triggerSABLEIssuance` | depositor USDS-loss / BNB-gain / SABLE-gain |
| `F_BNB/F_USDS/F_SABLE` (staking) | TM (redeem fee), BO (borrow fee), SableRewarder | staker gains = stake·(F − snapshot) |
| ActivePool `BNB` / `USDSDebt` | BO/TM/SP/DefaultPool | `sendBNB` amounts, system TCR |
| oracle price / `lastGoodPrice` | PriceFeed (per call, from Pyth/Chainlink) | every ICR/TCR/recovery-mode decision |

## Compositions, repetition and boundary cases examined

- **Attacker-chosen price ⊕ liquidate/redeem/borrow.** The caller supplies `priceFeedUpdateData`
  to `fetchPrice`. The value is not free: Pyth's `updatePriceFeeds` verifies publisher signatures
  inside the canonical Pyth contract, `getPriceNoOlderThan(age=120s)` rejects stale data, Pyth
  confidence >0.25% is distrusted, and a Pyth/Chainlink divergence >5% flips the price to
  Chainlink or `lastGoodPrice`. So the attacker can at most pick a *signed, ≤120 s-old, within-5%-
  of-Chainlink* price — bounded market noise, not an injected number. **No disproportionate profit.**
- **No AMM/LP spot price in the value path.** Grep confirms zero `getReserves`/`slot0`/spot reads;
  the SABLE/WBNB PancakePair is only ever *held* (staked by count), never priced. A flash-loan
  reserve manipulation therefore cannot move any protocol-trusted price. Removes the entire
  flash-loan-oracle class.
- **Redemption splitting (repetition).** `_updateBaseRateFromRedemption` adds
  `redeemedFraction/BETA` to `baseRate` on *each* redemption, and `_updateLastFeeOpTime` only
  decays across full minutes, so N sub-redemptions in a block accumulate the *same* total
  `baseRate` bump and pay ≥ the single-call fee (later slices pay more). Splitting is strictly
  worse for the redeemer → no gain. Redemption itself is a face-value USDS→BNB swap minus fee: no
  profit independent of the redeemer's own USDS.
- **Borrow-fee splitting.** Borrowing never raises `baseRate` (only time decays it); each borrow
  pays `borrowingFeeFloor + baseRate + oracleRate`. Splitting cannot drop below the floor → no gain.
- **provideToSP → liquidate → withdrawFromSP.** Buying liquidated collateral at the SP discount is
  the intended mechanism; the gain scales with deposit size and needs a genuinely under-MCR trove
  to exist (another party's state) → excluded and non-disproportionate. `withdrawFromSP` also
  blocks while any under-collateralized trove exists.
- **Reentrancy via BNB sends.** SP (`_sendBNBGainToDepositor`) and staking (`_sendBNBGainToUser`)
  push BNB with a low-level call **after** deposit/stake and snapshot state is fully updated, so a
  reentrant call recomputes gains against the new snapshot = 0. ActivePool/DefaultPool `sendBNB`
  go to trusted pools/known recipients. No reentrancy value path.
- **Staking F-accumulator share.** `increaseF_*` divide a real fee by `totalSableLPStaked`; a
  staker's gain is their LP share of fees accrued after their snapshot — proportional to capital,
  not disproportionate. LP token is fixed (`setSableLPAddress` frozen).
- **Recovery-mode boundary.** `isRecoveryMode`/TCR are computed from the same fetched price within
  the call; the attacker cannot supply one price for the check and another for the action.

No composition yields a reachable state that breaks a protocol invariant for an unprivileged caller.

---

# Guard-secret & signature analysis

- **USDS / SABLE `permit` (EIP-2612).** Digest binds `chainId` + `address(this)` (rebuilt if the
  chain forks), increments a per-owner nonce (no replay), checks `deadline`, and requires
  `ecrecover == owner` (owner≠0 enforced downstream). No cross-contract/replay reuse. Signer is the
  token owner — no hardcoded signer.
- **Pyth update signatures** are verified inside the canonical Pyth contract (Wormhole guardian
  set), off-chain trust — see boundaries.
- **No hardcoded key anywhere.** The only signature/secret-gated authority contract that is
  unverified is the `SystemState` timelock `0x638675b7…`. Its runtime bytecode was decompiled
  (`recovered/SystemStateTimelock_0x638675b7/`) and a PUSH20/PUSH32 constant scan run: **zero
  embedded addresses**, only OZ `TimelockController`/`AccessControl` revert strings and the four
  role hashes. It is a stock OZ TimelockController; authorization is role membership in storage
  (Safe + one proposer EOA), not a baked-in secret.
- The two 32-byte constants once suspected as addresses in USDS/SABLE (`0x6e71edae…`, `0x8b73c3c6…`)
  are the EIP-712 `PERMIT`/`EIP712Domain` type hashes, not keys.

---

# Configuration coherence (audited as deployed, block 116,600,039)

| Param | Value | Coherent? |
|---|---|---|
| MCR / CCR | 110% / 150% | ✓ 100% < MCR < CCR (enforced in setters) |
| minNetDebt / gas comp | 90 / 10 USDS | ✓ gas comp < min debt |
| borrow / redeem fee floor | 0.05% / 0.05% | ✓ below MAX_BORROWING_FEE 5% |
| oracle-rate surcharge cap | 0.25% | ✓ floor+baseRate+0.25% capped at 5% (borrow) / 100% (redeem) |
| BETA / PERCENT_DIVISOR | 2 / 200 (0.5%) | ✓ match Liquity |
| BOOTSTRAP_PERIOD | **0 days** (Liquity ships 14) | redemptions enabled since launch — deliberate, not a flaw |
| SystemState owner / PriceFeed owner | 0x0 (renounced) | ✓ params & oracle wiring frozen except via timelock |
| timelock min delay | **15 s** | legitimate but near-zero reaction window (governance note) |

No parameter value makes a guard vacuous or an accounting assumption false.

---

# Trust boundaries (out of unprivileged-attacker scope — recorded)

- **Pyth publishers** (primary oracle) & **Chainlink OCR2 operators** (fallback) set the BNB/USD
  price that gates every liquidation/redemption/borrow. Bounded on-chain by the 5% cross-check,
  120 s freshness, and 0.25% confidence gate, but a *coordinated* mispricing within those bounds is
  an off-chain assumption. Evidence in `docs/UNRESOLVED.md` (live prices agree <1%).
- **SystemState timelock** (Safe 3/5 + EOA `0x7b5225f3`, 15 s delay) can change MCR/CCR/fees within
  the coded bounds. Legitimate governance.
- **TroveHelper owner EOA `0x812ed55f`** (ownership NOT renounced) can re-point the liquidation-math
  helper TroveManager consumes. Legitimate owner power; the only non-frozen admin lever on the
  collateral path — flagged for the operator, out of unprivileged scope.
- **SABLE Safe (3/5)** owns CommunityIssuance/SableRewarder → SABLE emission schedule only; cannot
  touch collateral or mint USDS.

# Non-findings / hygiene observations (no attacker profit)

- `SableRewarder._issueSABLE` transfers `rewardPerSec·Δt` SABLE on every stake/unstake; if the
  contract is underfunded the transfer reverts, bricking stake/unstake until refunded. Liveness/
  funding (Safe-operated), not theft.
- Borrow/redeem fees minted/sent to staking when `totalSableLPStaked == 0` are unattributed and
  effectively locked (no `F` update). Lost fees, not attacker gain — matches Liquity.
- `PriceFeed._scalePythPrice` else/div branch is dead code (unsigned `targetDecimals-priceDecimals
  >= 0` always true); inert because BNB/USD Pyth expo is fixed at −8. Robustness only.
- `PriceFeed.receive() {}` accepts BNB from anyone (Pyth-fee refunds); donated BNB just sits there.
