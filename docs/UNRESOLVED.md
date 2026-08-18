# Unresolved & Off-Chain — read this first

Everything reachable **on-chain** from ActivePool is source-verified and saved in this repo
(28 contracts, proxies resolved to implementations). There are **no black-box / unverified
contracts anywhere in the value path**, so no decompilation, constant-extraction, or simulation
was required to close a contract. (A decompiler — `heimdall` — was installed and is ready in
`tools/`; it simply had nothing to run against. See `docs/RECOVERY.md`.)

What remains genuinely unresolved is therefore **off-chain** (no bytecode to read, no address to
simulate) plus **key custody** of the live authorities. Each item below states what it controls,
what goes wrong if it is wrong/compromised, and the on-chain evidence that bounds it.

---

## 1. Pyth publisher network — PRIMARY oracle  ⚠ highest off-chain trust
- **Contract (verified, saved):** `0x4d7e825f…` (ERC1967Proxy) → impl `0x825c0390…` (PythUpgradable), `src/oracles/`.
- **Decision it controls:** the BNB/USD price used by `PriceFeed.fetchPrice`, which gates **every**
  liquidation, redemption, and borrow in the system, and therefore every movement of ActivePool's 874 BNB.
- **What goes wrong if it decides wrongly / is compromised:** a price too low forces wrongful
  liquidations of healthy troves; a price too high lets USDS be minted against under-valued collateral
  and makes redemptions drain BNB cheaply. This is the classic Liquity oracle-manipulation surface.
- **How the code trusts it (on-chain evidence):** pull-oracle pattern — the caller of `fetchPrice`
  supplies Pyth-signed `priceFeedUpdateData`; `PriceFeed` calls `updatePriceFeeds{value:fee}` then
  `getPriceNoOlderThan(BNBFeed, age=120s)`, so a price older than 120s is rejected. It also derives a
  confidence-interval deviation and cross-checks Chainlink (**max 5% divergence**, `MAX_PRICE_DIFFERENCE_BETWEEN_ORACLES=5e16`).
- **Feed id (on-chain):** `0x2f95862b045670cd22bee3114c39763a4a08beeb663b145d283c31d7d1101c4f` (canonical Pyth BNB/USD).
- **Live evidence (block 116,600,039):** Pyth stored BNB/USD ≈ **$608.78**; Chainlink ≈ **$602.87** — the
  two agree to <1%, consistent with the code's cross-check assumption. (Pyth's *cached* `getPriceUnsafe`
  timestamp is days old, which is expected for a pull oracle — `fetchPrice` always pushes a fresh update first.)
- **Open question:** whether Pyth publishers ever sign a BNB/USD price that diverges from real market by
  >(Chainlink ± its own guards) within the 120s window. Not answerable from Sable's contracts — it is a
  property of the Pyth network's off-chain publisher set.

## 2. Chainlink BNB/USD OCR2 node operators — FALLBACK oracle
- **Contracts (verified, saved):** `0x0567f2…` (EACAggregatorProxy) → `0xa6e8fee8…` (AccessControlledOCR2Aggregator), `src/oracles/`.
- **Decision it controls:** the fallback BNB/USD price when Pyth is flagged broken/frozen/untrusted (PriceFeed status machine).
- **What goes wrong:** same as (1) while the system is in a Chainlink-using status.
- **Live evidence (block 116,600,039):** price **$602.8740** (8 decimals), `updatedAt` **25s** before chain
  time — live and fresh, well within the 4h (`TIMEOUT=14400s`) staleness bound.
- **Governance:** the aggregator is owned by **Chainlink's own** Safe `0xcb6754d5…` (not Sable). The
  OCR2 transmitter/signer set and off-chain report aggregation are Chainlink-operated and not visible on-chain.
- **Open question:** the honesty/liveness of Chainlink's off-chain OCR2 operator set — external to Sable.

## 3. TroveHelper owner — the one LIVE on-chain admin lever over the borrowing system
- **Contract (verified, saved):** TroveHelper `0xd1bf4d20…`, `src/sable-core/`.
- **Holder (live):** EOA **`0x812ed55f…`** — ownership **not renounced** (unlike every pool and BO/TM/SP/SystemState/PriceFeed).
- **What it can do:** re-call `setAddresses(...)` at any time to re-point TroveHelper's `troveManager`,
  `systemState`, `sortedTroves`, `sableToken`, `activePool`, `defaultPool`. TroveHelper's outputs
  (`getCappedOffsetVals`, `checkPotentialRecoveryMode`, `requireTCRoverMCR`, redemption-hint validation)
  are consumed by TroveManager during liquidations/redemptions, so a re-pointed `systemState` (e.g.
  returning a manipulated MCR) changes how collateral is split/gated in those flows.
- **Status:** the **code is fully read** — this is not a black box. The only off-chain unknown is **key
  custody / intent** of the EOA. Flagged here because it is the single non-frozen admin authority touching the collateral path.

## 4. Sable governance multisig — SABLE emissions only
- **Contract (verified, saved):** Gnosis Safe `0x57e56130…` (3-of-5, canonical v1.3.0 L2 singleton), `src/safe/`.
- **What it can do:** owns `CommunityIssuance` + `SableRewarder` → can change the SABLE **reward emission**
  schedule. It does **not** own ActivePool or the borrowing system (those are renounced), so it cannot
  directly move the 874 BNB or mint USDS.
- **Signers (on-chain):** `0x64638adb`, `0x6c110b76`, `0x535cb34d`, `0x14ba0d85`, `0x08b37669` (3 signatures required).
- **Open question:** key custody of the 5 signers — off-chain.

---

## Explicitly NOT unresolved (checked and closed)
- **No unverified value-path contracts.** Every contract the graph reaches is verified; proxies resolve to
  verified implementations (Pyth proxy → PythUpgradable).
- **No hidden USDS minter.** USDS mint/burn authority is immutably BorrowerOperations / StabilityPool /
  TroveManager, set in the token constructor — confirmed by live read.
- **Economic params frozen.** SystemState and PriceFeed both renounced ownership → MCR/CCR/fees and the
  oracle wiring cannot be changed.
- **Building blocks not doctored.** SafeMath (=OZ v3.3.0), Ownable/LiquityMath/BaseMath/LiquitySafeMath128/IERC20
  (=Liquity upstream) are byte-for-byte identical; CheckContract differs only in revert-string text; the
  PancakePair is byte-identical to canonical Pancake V2 pairs. See `state/INTEGRITY.md`.

## 5. SystemState timelock — unverified authority-path contract (recovered)
- **Address:** `0x638675b7c2e056917567571307c6f6a7d69a258a` (unverified on explorer).
- **Found:** during the security-audit phase, as `SystemState.timeLock` (private storage slot 7) —
  the authority for `setMCR/setCCR/setMinNetDebt/setBorrowingFeeFloor/setRedemptionFeeFloor/
  setUSDSGasCompensation` after SystemState renounced ownership. The initial crawl followed
  `owner()` getters only and did not reach it.
- **Recovered:** decompilation + bytecode-constant scan + live role reads in
  `recovered/SystemStateTimelock_0x638675b7/EVIDENCE.md`. It is a stock OZ TimelockController
  (no hardcoded key; roles held by the Safe 3/5 + EOA `0x7b5225f3…`; `getMinDelay`=15 s).
- **Open question:** the 15-second delay gives users almost no reaction window to a parameter
  change, and whether the single proposer/executor EOA can act without the Safe depends on off-chain
  key custody. Governance authority (legitimate power), not an unprivileged path.
