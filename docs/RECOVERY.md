# Recovery of unverified contracts

> **Update (audit phase):** one unverified contract *was* found in the **authority path** and
> recovered — the `SystemState` timelock `0x638675b7c2e056917567571307c6f6a7d69a258a`, reachable
> only via `SystemState`'s private `timeLock` storage slot (not via any `owner()` getter, which is
> why the initial trust-graph crawl — which followed `owner()` — did not surface it). It is
> decompiled with constants extracted and behavior characterized in
> `recovered/SystemStateTimelock_0x638675b7/`. It is a stock OpenZeppelin `TimelockController`
> (governance), not part of the collateral drain path. The statement below still holds for the
> **value/drain path** (ActivePool and the contracts that can move its BNB).

## Original mapping note (value/drain path)


**Result: there are zero unverified contracts in the resolved trust graph.** Every one of the 28
contracts reachable from ActivePool (in either direction) is source-verified on the block explorer,
and the only proxy in the value path (Pyth `0x4d7e825f`) resolves via its EIP-1967 implementation
slot to a **verified** implementation (`0x825c0390`, PythUpgradable), which is saved in full.

Every non-verified address discovered during the crawl is an **externally-owned account** (no bytecode):
the TroveHelper owner EOA `0x812ed55f`, the five Safe signers, and Safe fallback-handler addresses.
EOAs have no code to decompile.

Because nothing in the value path is a black box, the decompile → extract-constants → simulate
pipeline the task calls for had **nothing to run against**. This is recorded as a positive finding,
not a skipped step.

## The recovery toolchain is installed and ready (in case re-review finds an unverified target)
- **Decompiler:** `heimdall 0.9.2` — installed via bifrost at `~/.bifrost/bin/heimdall`. Invoke:
  `heimdall decompile <runtime.bin> --include-solidity`.
- **Constant extraction:** `tools/probe.py` already pulls hardcoded 20-byte words from source; a
  bytecode PUSH32/PUSH20 scan over runtime code (via `chainlib.get_code`) covers the unverified case.
- **Selector/arg recovery:** `evmole` (installed) for selector + argument-type extraction.
- **Simulation:** `tools/chainlib.py` `eth_call` from an arbitrary unprivileged `from` address against
  live BSC state — used throughout this audit to read guards and authorities empirically.

Had any value-path contract been unverified, all three artifacts (decompilation, extracted constants,
simulation transcript) would have been saved under `recovered/<address>/`. That directory is intentionally
empty, with this file explaining why.
