# Sable — ActivePool: Audit-Ready Contract Repository

Self-contained source + evidence for a security review of **ActivePool**
`0x0ccb12c9fb1e1252e60d29ac5c4fdc0640edd72c` on **BNB Smart Chain (chain 56)**.

Everything an auditor needs to reason about this target's security is in this repo: the full
source of the target and of **every contract reachable from it in both directions**, the live
authority/configuration state, integrity checks against upstream, and an explicit list of what
remains off-chain. Snapshot taken at **block 116,600,039**.

> **Read `docs/UNRESOLVED.md` first** — it is the short list of everything that is *not* fully
> pinned down on-chain (all of it off-chain oracle trust + key custody), each with the open question.

## What the target is

Sable is a **Liquity fork**: over-collateralized BNB-backed borrowing of the **USDS** stablecoin.
`ActivePool` is the system's main vault — it **holds the BNB collateral** (874.4 BNB live) and tracks
total USDS debt (92,032 USDS). It has no logic of its own beyond accounting; its entire security is
defined by **which contracts may move its BNB** and **what rules those contracts run by**. This repo
resolves exactly that graph.

## Headline facts (all from live on-chain reads — see `docs/LIVE_STATE.md`)

- **Drain path:** only `BorrowerOperations`, `TroveManager`, `StabilityPool` can move ActivePool BNB
  (`sendBNB` → arbitrary recipient). All three are verified and have **renounced ownership**.
- **Config is frozen:** `SystemState` (MCR 110%, CCR 150%, fees) and `PriceFeed` (oracle wiring) have
  **renounced ownership** — parameters and oracle addresses cannot be changed.
- **One live admin lever on the collateral path:** `TroveHelper.owner` is a **live EOA** (`0x812ed55f`,
  not renounced) and can re-point the liquidation-math helper that TroveManager consumes. ⚠
- **No hidden token authority:** USDS minters are immutably BO / SP / TM. SABLE is fixed-supply.
- **Governance is bounded:** a 3-of-5 Gnosis Safe owns only the SABLE **emission** contracts, not the collateral.
- **The real external risk is the oracle:** BNB/USD price comes from **Pyth (primary) + Chainlink (fallback)**,
  both off-chain-fed. This is the main non-frozen trust surface. See `docs/UNRESOLVED.md`.
- **No unverified contracts** anywhere in the graph — nothing needed decompiling (`docs/RECOVERY.md`).
- **Building blocks not doctored** — SafeMath/Ownable/LiquityMath/… are byte-identical to OZ/Liquity
  upstream; PancakePair is byte-identical to canonical Pancake V2 (`state/INTEGRITY.md`).

## Repository layout

```
src/
  sable-core/     15 Sable (Liquity-fork) contracts — the target + everything it trusts
  oracles/        Chainlink (EACAggregatorProxy + OCR2 aggregator) and Pyth (proxy + PythUpgradable)
  amm/            PancakePair (SABLE/WBNB LP), PancakeFactory, WBNB
  safe/           Gnosis Safe proxy(ies) + L2 singleton (governance multisig)
  external/       Chainlink LINK token + access controllers (boundary infra)
docs/
  TRUST_GRAPH.md  the graph both directions, with a diagram  ← start here for the map
  INVENTORY.md    every address → role → verified status → source location
  LIVE_STATE.md   live ownership, params, pool balances, oracle state, multisig
  UNRESOLVED.md   ★ the off-chain / open-question list ★
  RECOVERY.md     why no decompilation was needed (zero unverified contracts)
state/
  registry.json   raw probe of every crawled address (getters, code size, proxy slots)
  live_state.json machine-readable snapshot (block 116,600,039)
  INTEGRITY.md    building-block diffs vs OZ / Liquity upstream
tools/            the crawler/probe/fetch/integrity scripts used to build this repo (reproducible)
recovered/        intentionally empty — see docs/RECOVERY.md
```

Each contract directory holds the exact verified source tree (as deployed), plus `_abi.json`,
`_meta.json` (compiler/optimizer/constructor args), and `_standard_json_settings.json` where applicable —
enough to read or recompile the whole graph.

## The graph in one line

`ActivePool` ← drained by → **BorrowerOperations / TroveManager / StabilityPool** (renounced) → which read
**SystemState** (frozen params), **PriceFeed** → **Pyth + Chainlink** (off-chain oracles), **SortedTroves**,
**TroveHelper** (live-EOA-owned), **USDSToken**. A separate 3-of-5 Safe governs only SABLE emissions.
Full detail and diagram in `docs/TRUST_GRAPH.md`.

## Reproducibility

All data was produced by the scripts in `tools/` against BSC RPC + the block explorer APIs; no value is
hand-transcribed. `tools/chainlib.py` (RPC/keccak), `tools/probe.py` (classify + edge-extract),
`tools/crawl.py` (graph walk), `tools/fetch_contract.py` (source unpack), `tools/integrity.py`
(upstream diffs). Re-running the probes against a later block refreshes `state/`.
