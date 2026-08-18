#!/usr/bin/env python3
"""Compare Sable's bundled building blocks against known-good upstream, ignoring
comments and whitespace. Prints IDENTICAL / DIFFERS with a normalized diff."""
import sys, os, re, urllib.request, difflib

def strip(src):
    src=re.sub(r'/\*.*?\*/','',src,flags=re.S)      # block comments
    src=re.sub(r'//[^\n]*','',src)                   # line comments
    src=re.sub(r'pragma solidity[^;]*;','',src)      # pragma version
    src=re.sub(r'\s+','',src)                        # all whitespace
    return src

def fetch(url):
    req=urllib.request.Request(url,headers={"User-Agent":"audit"})
    return urllib.request.urlopen(req,timeout=40).read().decode()

def compare(local, url):
    a=strip(open(local).read())
    b=strip(fetch(url))
    same = a==b
    return same, len(a), len(b)

if __name__=="__main__":
    checks=[
      # (label, local file, upstream url)
      ("SafeMath vs OZ v3.3.0",
       "src/sable-core/BorrowerOperations_0xa49bec21/contracts/Dependencies/SafeMath.sol",
       "https://raw.githubusercontent.com/OpenZeppelin/openzeppelin-contracts/v3.3.0/contracts/math/SafeMath.sol"),
      ("LiquityMath vs liquity/dev",
       "src/sable-core/BorrowerOperations_0xa49bec21/contracts/Dependencies/LiquityMath.sol",
       "https://raw.githubusercontent.com/liquity/dev/main/packages/contracts/contracts/Dependencies/LiquityMath.sol"),
      ("BaseMath vs liquity/dev",
       "src/sable-core/BorrowerOperations_0xa49bec21/contracts/Dependencies/BaseMath.sol",
       "https://raw.githubusercontent.com/liquity/dev/main/packages/contracts/contracts/Dependencies/BaseMath.sol"),
      ("LiquitySafeMath128 vs liquity/dev",
       "src/sable-core/BorrowerOperations_0xa49bec21/contracts/Dependencies/LiquitySafeMath128.sol",
       "https://raw.githubusercontent.com/liquity/dev/main/packages/contracts/contracts/Dependencies/LiquitySafeMath128.sol"),
      ("CheckContract vs liquity/dev",
       "src/sable-core/BorrowerOperations_0xa49bec21/contracts/Dependencies/CheckContract.sol",
       "https://raw.githubusercontent.com/liquity/dev/main/packages/contracts/contracts/Dependencies/CheckContract.sol"),
    ]
    for label,loc,url in checks:
        try:
            same,la,lb=compare(loc,url)
            print(f"[{'IDENTICAL' if same else 'DIFFERS  '}] {label}   (local {la}b / upstream {lb}b)")
        except Exception as e:
            print(f"[ERROR    ] {label}: {e}")
