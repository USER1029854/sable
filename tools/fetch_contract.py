#!/usr/bin/env python3
"""Fetch a verified contract's source from Etherscan V2 and unpack to a directory.
Usage: fetch_contract.py <address> <out_dir>
Prints a JSON summary to stdout."""
import sys, os, json
sys.path.insert(0, os.path.dirname(__file__))
import chainlib as c

def unpack(addr, out_dir):
    d = c.es("contract","getsourcecode", address=addr)
    if d.get("status")!="1":
        return {"address":addr,"verified":False,"error":d.get("result") or d.get("message")}
    r = d["result"][0]
    name = r.get("ContractName","")
    src  = r.get("SourceCode","")
    if not src:
        return {"address":addr,"verified":False,"name":name,"note":"empty source"}
    os.makedirs(out_dir, exist_ok=True)
    files_written=[]
    # Multi-file standard-json is wrapped as {{...}} ; single-file may be plain or {...}
    parsed=None
    s=src.strip()
    if s.startswith("{{") and s.endswith("}}"):
        parsed=json.loads(s[1:-1])
    elif s.startswith("{"):
        try: parsed=json.loads(s)
        except Exception: parsed=None
    if parsed and isinstance(parsed,dict) and "sources" in parsed:
        for path, obj in parsed["sources"].items():
            content = obj.get("content","")
            safe = path.replace("..","__")
            fp = os.path.join(out_dir, safe)
            os.makedirs(os.path.dirname(fp), exist_ok=True)
            with open(fp,"w") as f: f.write(content)
            files_written.append(safe)
        settings = parsed.get("settings",{})
        with open(os.path.join(out_dir,"_standard_json_settings.json"),"w") as f:
            json.dump(settings,f,indent=2)
    elif parsed and isinstance(parsed,dict):
        # dict of filename->{content} (older format)
        for path,obj in parsed.items():
            content = obj.get("content","") if isinstance(obj,dict) else str(obj)
            safe=path.replace("..","__")
            fp=os.path.join(out_dir,safe); os.makedirs(os.path.dirname(fp),exist_ok=True)
            with open(fp,"w") as f: f.write(content)
            files_written.append(safe)
    else:
        fn = f"{name or 'Contract'}.sol"
        with open(os.path.join(out_dir,fn),"w") as f: f.write(src)
        files_written.append(fn)
    # Save ABI + metadata
    with open(os.path.join(out_dir,"_abi.json"),"w") as f:
        f.write(r.get("ABI",""))
    meta={k:r.get(k) for k in ("ContractName","CompilerVersion","OptimizationUsed","Runs","EVMVersion","LicenseType","Proxy","Implementation","ConstructorArguments","Library")}
    with open(os.path.join(out_dir,"_meta.json"),"w") as f: json.dump(meta,f,indent=2)
    return {"address":addr,"verified":True,"name":name,"files":files_written,
            "compiler":r.get("CompilerVersion"),"proxy":r.get("Proxy"),
            "implementation":r.get("Implementation"),"n_files":len(files_written)}

if __name__=="__main__":
    addr=sys.argv[1]; out=sys.argv[2]
    print(json.dumps(unpack(addr,out),indent=2))
