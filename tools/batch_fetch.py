import sys, os, json
sys.path.insert(0,'tools')
import chainlib as c
from fetch_contract import unpack
reg=json.load(open('state/registry.json'))
# category mapping for directory layout
CORE={"ActivePool","BorrowerOperations","TroveManager","StabilityPool","DefaultPool",
 "USDSToken","OracleRateCalculation","TroveHelper","SableStakingV2","PriceFeed",
 "SortedTroves","SystemState","CommunityIssuance","SABLEToken","SableRewarder"}
ORACLE={"EACAggregatorProxy","AccessControlledOCR2Aggregator","PythUpgradable","ERC1967Proxy"}
AMM={"PancakePair","PancakeFactory","WBNB"}
SAFE={"GnosisSafeProxy","GnosisSafeL2"}
def cat(n):
    if n in CORE: return "src/sable-core"
    if n in ORACLE: return "src/oracles"
    if n in AMM: return "src/amm"
    if n in SAFE: return "src/safe"
    return "src/other"
res=[]
for a,p in reg.items():
    if not p.get("verified"): continue
    n=p.get("name") or "Contract"
    d=f"{cat(n)}/{n}_{a[:10]}"
    r=unpack(a,d)
    res.append((n,a,d,r.get("n_files"),r.get("verified")))
    print(f"{n:32s} {a} -> {d}  files={r.get('n_files')}")
print("TOTAL verified fetched:", len(res))
