# SystemState Timelock — 0x638675b7c2e056917567571307c6f6a7d69a258a (BSC, unverified)

Discovered during audit as `SystemState.timeLock` (private storage slot 7), the authority
allowed to call `setMCR/setCCR/setMinNetDebt/setBorrowingFeeFloor/setRedemptionFeeFloor/
setUSDSGasCompensation` after SystemState renounced ownership. Not reachable by my earlier
owner()-only crawl. Unverified on the explorer; recovered here.

## Decompilation
`decompiled.sol` / `abi.json` — heimdall output from runtime bytecode.

## Identification: standard OpenZeppelin TimelockController
Embedded bytecode strings (PUSH32 constants) are OZ revert messages:
"TimelockController: caller must ...", "... insufficient delay", "... operation already ...",
"... operation cannot ...", "... operation is not ready", "... missing dependency",
"... underlying transaction reverted", "AccessControl: can only renounce for self",
"EnumerableSet: index out of bounds". ABI exposes schedule/scheduleBatch/execute/executeBatch/
cancel/getMinDelay/hasRole/getRoleMember — the OZ TimelockController surface.

## Constants extracted from bytecode
- PUSH20 addresses embedded in code: **NONE** (no hardcoded signer / key / privileged EOA).
- Role identifiers present (TIMELOCK_ADMIN_ROLE / PROPOSER_ROLE / EXECUTOR_ROLE / CANCELLER_ROLE).

## Live authority state (block 116,600,039)
- getMinDelay() = 15 seconds.
- PROPOSER_ROLE + EXECUTOR_ROLE members: Sable Safe 0x57e56130 (3-of-5) and EOA
  0x7b5225f3682f1adb03e8f8153a6498da2a689ddb.
- No role is open to address(0) (not world-callable).

## Simulation / reachability
schedule()/execute() are role-gated (require PROPOSER_ROLE / EXECUTOR_ROLE). An unprivileged
address holds none of these roles, so it cannot schedule or execute a call that would change
MCR/CCR/fees. Confirmed by role membership above. This is a governance authority, not an
unprivileged path.

## What this bounds / open question
The timelock (hence the Safe or the single proposer EOA) can change MCR/CCR/fees within the
code's guards (100% < MCR < CCR; minNetDebt>0) after only a 15s delay. That is legitimate
governance power (out of audit scope), but the 15s delay gives users almost no reaction window.
Whether the proposer EOA 0x7b5225f3 is individually able to move parameters (vs. requiring the
Safe) depends on it being an independent single key — worth confirming off-chain.
