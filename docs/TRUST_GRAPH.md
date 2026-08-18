# Trust Graph — Sable ActivePool

Target: **ActivePool** `0x0ccb12c9fb1e1252e60d29ac5c4fdc0640edd72c` on BSC (chain 56).
Sable is a **Liquity fork** (BNB collateral, USDS stablecoin). The target itself is a thin
vault: it holds the system's BNB collateral (874 BNB live) and tracks USDS debt. It contains
no privileged logic of its own — its security is entirely defined by *which contracts may move
its BNB* and *what rules those contracts run by*. That is the graph below.

## How the target behaves (the whole of ActivePool)

ActivePool stores four trusted addresses (set once via `setAddresses`, then **ownership renounced**):
`borrowerOperationsAddress`, `troveManagerAddress`, `stabilityPoolAddress`, `defaultPoolAddress`.

- `sendBNB(to, amount)` — sends BNB to an **arbitrary** address; callable by BorrowerOperations,
  TroveManager, or StabilityPool. This is the drain path: those three can direct the 874 BNB anywhere.
- `increaseUSDSDebt` / `decreaseUSDSDebt` — debt accounting; callable by BO / TroveManager (+SP for decrease).
- `receive()` — accepts BNB only from BorrowerOperations or DefaultPool.

So the target trusts exactly three contracts to move value, and one (DefaultPool) to feed it.

## Diagram

```mermaid
graph TD
    subgraph OFFCHAIN["off-chain (no bytecode — see UNRESOLVED.md)"]
      PYTHPUB["Pyth publishers"]
      CLNODES["Chainlink OCR2 node operators"]
    end

    subgraph CORE["Sable core (all owner-renounced unless noted)"]
      AP["ActivePool ★TARGET★<br/>874 BNB"]
      BO["BorrowerOperations"]
      TM["TroveManager"]
      SP["StabilityPool<br/>6.6k USDS"]
      DP["DefaultPool (empty)"]
      TH["TroveHelper<br/>owner=EOA (NOT renounced)"]
      ST["SortedTroves"]
      SS["SystemState<br/>MCR/CCR/fees (frozen)"]
      PF["PriceFeed<br/>(frozen)"]
      USDS["USDSToken"]
      ORC["OracleRateCalculation"]
    end

    subgraph EMISSIONS["SABLE emissions (owned by Safe 3/5)"]
      CI["CommunityIssuance"]
      SR["SableRewarder"]
      STK["SableStakingV2"]
      SABLE["SABLEToken"]
      LP["PancakePair SABLE/WBNB"]
    end

    subgraph ORACLE["Oracles (canonical, off-chain fed)"]
      CL["Chainlink BNB/USD<br/>EACAggregatorProxy → OCR2"]
      PY["Pyth (ERC1967Proxy → PythUpgradable)"]
    end

    SAFE["Gnosis Safe 3-of-5<br/>0x57e56130"]
    EOA["EOA 0x812ed55f"]

    %% value / drain edges into the target
    BO -->|sendBNB / receive| AP
    TM -->|sendBNB / liquidation| AP
    SP -->|sendBNB offset| AP
    DP -->|feeds| AP

    %% what BO/TM/SP read to decide
    BO --> SS & PF & ST & USDS & TM & DP
    TM --> SS & PF & ST & USDS & TH & SP & ORC
    SP --> PF & SS & ST & USDS & CI
    TH -.->|owner can re-point| EOA
    PF --> CL & PY
    CL --> CLNODES
    PY --> PYTHPUB

    %% emissions side
    CI --> SABLE & SP
    SR --> SABLE & STK
    STK --> LP & SABLE
    SAFE -->|owns| CI & SR
```

## Direction 1 — what the target leans on (downstream)

| Reached contract | Why it's in the graph | Verified? |
|---|---|---|
| BorrowerOperations | Moves ActivePool BNB (`sendBNB`), mints USDS | ✅ |
| TroveManager | Moves ActivePool BNB during liquidation/redemption | ✅ |
| StabilityPool | Pulls ActivePool BNB during liquidation offset | ✅ |
| DefaultPool | Sends BNB into ActivePool | ✅ |
| SystemState | Supplies MCR/CCR/fees that BO/TM/SP enforce | ✅ |
| PriceFeed | Supplies the BNB/USD price that gates every liquidation/redemption | ✅ |
| SortedTroves | Orders troves for redemption/liquidation | ✅ |
| TroveHelper | Liquidation/redemption math consumed by TroveManager | ✅ |
| USDSToken | The debt token minted/burned against ActivePool debt | ✅ |
| OracleRateCalculation | Stateless oracle-rate math used by BO/TM | ✅ |
| Chainlink BNB/USD + Pyth | The two price oracles PriceFeed reads | ✅ (contracts) |
| SableStaking / SABLEToken / CommunityIssuance / SableRewarder / PancakePair | SABLE reward side, reachable via BO→sableStaking | ✅ |

Every downstream address the code reaches is source-verified. Proxies are resolved:
Pyth `0x4d7e825f` (ERC1967Proxy) → implementation `0x825c0390` (PythUpgradable), both saved.

## Direction 2 — what holds power over the target (upstream)

The three contracts that can drain ActivePool (BO / TM / SP) are the *same* verified contracts above,
and all three have **renounced ownership** — no admin can repoint or upgrade them. The remaining
levers that stand *above* the target:

| Authority | What it can do | Live holder | Renounced? |
|---|---|---|---|
| ActivePool.owner | re-run `setAddresses` (repoint the 3 drainers) | `0x0` | **yes** — frozen |
| BO / TM / SP owner | change their own wired addresses | `0x0` | **yes** |
| SystemState.owner | change MCR / CCR / fees / min-debt | `0x0` | **yes — economic params frozen** |
| PriceFeed.owner | repoint oracle / feed id | `0x0` | **yes — oracle frozen** |
| **TroveHelper.owner** | **re-point the liquidation-math helper TroveManager consumes** | **EOA `0x812ed55f`** | **NO — live** |
| USDS mint authority | mint/burn USDS | BO / SP / TM only (immutable) | n/a — no hidden minter |
| CommunityIssuance / SableRewarder owner | change SABLE emission schedule | **Safe 3/5 `0x57e56130`** | no (bounded to emissions) |
| Oracle operators | set the BNB/USD price | off-chain (Chainlink OCR2, Pyth) | n/a — see UNRESOLVED.md |

**The one standing on-chain admin lever over the borrowing system is TroveHelper's EOA owner.**
Everything else in the collateral path is renounced/frozen. The Safe's power is bounded to SABLE emissions.
The remaining live risk surface is the **off-chain oracle** feeding the price.

See `UNRESOLVED.md` for the off-chain components, and `LIVE_STATE.md` for every live value.
