#!/usr/bin/env python3
"""Probe an address: code size, verified name/proxy, EIP-1967 impl, all zero-arg
address-returning getters (called live), and hardcoded addresses in source.
Usage: probe.py <address>"""
import sys, os, json, re
sys.path.insert(0, os.path.dirname(__file__))
import chainlib as c

EIP1967_IMPL = "0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc"  # keccak('eip1967.proxy.implementation')-1
EIP1967_ADMIN= "0xb53127684a568b3173ae13b9f8a6016e243e63b6e8ee1178d6a717850b5d6103"
EIP1967_BEACON="0xa3f0ad74e5423aebfd80d3ef4346578335a9a72aeaee59ff6cb3582b35133d50"

def probe(addr):
    addr=addr.lower()
    out={"address":addr}
    code=c.get_code(addr)
    out["code_bytes"]=(len(code)-2)//2
    out["is_eoa"]= out["code_bytes"]==0
    if out["is_eoa"]:
        out["bnb_balance"]=c.get_balance(addr)/1e18
        return out
    # EIP-1967 slots
    for label,slot in (("impl_1967",EIP1967_IMPL),("admin_1967",EIP1967_ADMIN),("beacon_1967",EIP1967_BEACON)):
        v=c.get_storage(addr,slot)
        a="0x"+v[-40:]
        if int(a,16)!=0: out[label]=a
    # source
    d=c.es("contract","getsourcecode",address=addr)
    r=d["result"][0] if d.get("status")=="1" else {}
    out["verified"]= bool(r.get("SourceCode"))
    out["name"]=r.get("ContractName","")
    out["compiler"]=r.get("CompilerVersion","")
    out["es_proxy"]=r.get("Proxy","")
    out["es_impl"]=r.get("Implementation","")
    # address-returning zero-arg getters from ABI
    getters={}
    abi=[]
    try: abi=json.loads(r.get("ABI","[]"))
    except Exception: abi=[]
    if isinstance(abi,list):
        for it in abi:
            if it.get("type")=="function" and it.get("stateMutability") in ("view","pure") \
               and not it.get("inputs") and len(it.get("outputs",[]))==1 \
               and it["outputs"][0]["type"]=="address":
                fn=it["name"]+"()"
                try:
                    rv=c.eth_call(addr,c.sel(fn))
                    a="0x"+rv[-40:]
                    if int(a,16)!=0: getters[it["name"]]=a
                except Exception as e:
                    getters[it["name"]]="ERR"
    out["addr_getters"]=getters
    # hardcoded addresses in source
    hard=set()
    sc=r.get("SourceCode","")
    for m in re.findall(r'(?<![0-9a-fA-F])0x[0-9a-fA-F]{40}(?![0-9a-fA-F])', sc):
        hard.add(m.lower())
    out["hardcoded_in_source"]=sorted(hard)
    out["bnb_balance"]=c.get_balance(addr)/1e18
    return out

if __name__=="__main__":
    print(json.dumps(probe(sys.argv[1]),indent=2))
