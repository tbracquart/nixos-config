#!/usr/bin/env python3
"""Supprime les ISO attachées aux anciennes releases, sauf installer-latest et la plus récente."""
import json, os, urllib.request
TOKEN=os.environ["GH_TOKEN"]; REPO="tbracquart/nixos-config"
def api(method,path):
    req=urllib.request.Request("https://api.github.com"+path,method=method)
    req.add_header("Authorization",f"Bearer {TOKEN}"); req.add_header("Accept","application/vnd.github+json")
    with urllib.request.urlopen(req) as r:
        raw=r.read(); return json.loads(raw) if raw else None
releases=[]; page=1
while True:
    batch=api("GET",f"/repos/{REPO}/releases?per_page=100&page={page}"); releases+=batch
    if len(batch)<100: break
    page+=1
semver=[r for r in releases if r["tag_name"].startswith("v")]
latest=max(semver,key=lambda r:r["published_at"])["tag_name"] if semver else None
print("dernière release conservée:",latest)
n=0
for r in releases:
    if r["tag_name"] in ("installer-latest",latest): continue
    for a in r.get("assets",[]):
        if a["name"].endswith((".iso",".iso.sha256")):
            api("DELETE",f"/repos/{REPO}/releases/assets/{a['id']}")
            print("supprimé",r["tag_name"],a["name"]); n+=1
print(n,"fichiers supprimés")
