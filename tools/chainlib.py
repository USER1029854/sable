#!/usr/bin/env python3
"""Shared toolkit for the Sable ActivePool audit: source fetch, RPC, storage, logs."""
import json, os, sys, time, urllib.request, urllib.parse, urllib.error

ETHERSCAN_KEY = os.environ.get("ETHERSCAN_KEY", "")  # Etherscan V2 (multichain) key — supply via env
BLOCKSCOUT_KEY = os.environ.get("BLOCKSCOUT_KEY", "")  # optional Blockscout key — supply via env
CHAIN = 56
ES_V2 = "https://api.etherscan.io/v2/api"
RPCS = [
    "https://bsc-dataseed.bnbchain.org",
    "https://bsc-dataseed1.defibit.io",
    "https://bsc.publicnode.com",
    "https://bsc-dataseed2.bnbchain.org",
]

def _http_get(url, tries=4):
    last=None
    for i in range(tries):
        try:
            req=urllib.request.Request(url, headers={"User-Agent":"audit/1.0"})
            with urllib.request.urlopen(req, timeout=40) as r:
                return r.read().decode("utf-8","replace")
        except Exception as e:
            last=e; time.sleep(1.5*(i+1))
    raise last

def _http_post(url, data, tries=3):
    last=None
    body=json.dumps(data).encode()
    for i in range(tries):
        try:
            req=urllib.request.Request(url, data=body, headers={"User-Agent":"audit/1.0","Content-Type":"application/json"})
            with urllib.request.urlopen(req, timeout=40) as r:
                return json.loads(r.read().decode("utf-8","replace"))
        except Exception as e:
            last=e; time.sleep(1.0*(i+1))
    raise last

def es(module, action, **params):
    """Etherscan V2 call (chainid=56)."""
    q={"chainid":CHAIN,"module":module,"action":action,"apikey":ETHERSCAN_KEY}
    q.update(params)
    url=ES_V2+"?"+urllib.parse.urlencode(q)
    time.sleep(0.22)  # rate limit courtesy
    return json.loads(_http_get(url))

def rpc(method, params):
    """JSON-RPC against BSC nodes with failover."""
    last=None
    for ep in RPCS:
        try:
            d=_http_post(ep, {"jsonrpc":"2.0","method":method,"params":params,"id":1})
            if "result" in d: return d["result"]
            last=RuntimeError(str(d.get("error")))
        except Exception as e:
            last=e
    raise last

def get_code(addr):
    return rpc("eth_getCode",[addr,"latest"])

def get_storage(addr, slot):
    if isinstance(slot,int): slot=hex(slot)
    return rpc("eth_getStorageAt",[addr, slot, "latest"])

def eth_call(to, data, frm=None):
    tx={"to":to,"data":data}
    if frm: tx["from"]=frm
    return rpc("eth_call",[tx,"latest"])

def get_balance(addr):
    return int(rpc("eth_getBalance",[addr,"latest"]),16)

def selector(sig):
    # keccak256 of signature, first 4 bytes
    from eth_hash import auto  # may not exist
    raise NotImplementedError

def get_source(addr):
    return es("contract","action" if False else "getsourcecode", address=addr)

if __name__=="__main__":
    a=sys.argv[1] if len(sys.argv)>1 else "0x0ccb12c9fb1e1252e60d29ac5c4fdc0640edd72c"
    c=get_code(a)
    print("code bytes:", (len(c)-2)//2)

# --- keccak / selectors (appended) ---
from Crypto.Hash import keccak as _keccak_mod
def keccak256(data):
    if isinstance(data,str): data=data.encode()
    h=_keccak_mod.new(digest_bits=256); h.update(data); return h.digest()
def sel(sig):
    return "0x"+keccak256(sig).hex()[:8]
def topic_sig(sig):
    return "0x"+keccak256(sig).hex()
