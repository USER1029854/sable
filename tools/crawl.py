#!/usr/bin/env python3
"""Iterative trust-graph crawler. Maintains state/registry.json.
Seeds from state/frontier.json; probes each new address; collects outgoing
addresses (live getters + hardcoded source literals). Repeat until stable."""
import sys, os, json, re
sys.path.insert(0, os.path.dirname(__file__))
import chainlib as c
from probe import probe

REG="state/registry.json"
NOISE={
  "0x000000000000000000636f6e736f6c652e6c6f67",  # hardhat console.log
  "0x0000000000000000000000000000000000000000",
  "0x0000000000000000000000000000000000000001",
}

def load(p,default): 
    return json.load(open(p)) if os.path.exists(p) else default

def main(seeds):
    reg=load(REG,{})
    frontier=[a.lower() for a in seeds if a.lower() not in reg]
    rounds=0
    while frontier and rounds<12:
        rounds+=1
        nxt=set()
        for a in frontier:
            if a in reg: continue
            if a in NOISE: continue
            try:
                p=probe(a)
            except Exception as e:
                p={"address":a,"error":str(e)}
            reg[a]=p
            # collect edges
            edges=set()
            for v in (p.get("addr_getters") or {}).values():
                if isinstance(v,str) and v.startswith("0x") and len(v)==42: edges.add(v.lower())
            for v in (p.get("hardcoded_in_source") or []):
                edges.add(v.lower())
            for k in ("impl_1967","es_impl","beacon_1967","admin_1967"):
                v=p.get(k)
                if v and isinstance(v,str) and v.startswith("0x") and len(v)==42 and int(v,16)!=0:
                    edges.add(v.lower())
            for e in edges:
                if e not in reg and e not in NOISE:
                    nxt.add(e)
            print(f"  probed {a} [{p.get('name','?')}] verified={p.get('verified')} code={p.get('code_bytes')} -> {len(edges)} edges")
        json.dump(reg,open(REG,"w"),indent=2)
        frontier=list(nxt)
        print(f"round {rounds}: {len(frontier)} new addresses")
    json.dump(reg,open(REG,"w"),indent=2)
    print(f"DONE. registry size={len(reg)}")

if __name__=="__main__":
    seeds=load("state/frontier.json",[])
    if len(sys.argv)>1: seeds=sys.argv[1:]
    main(seeds)
