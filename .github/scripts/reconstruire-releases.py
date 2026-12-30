#!/usr/bin/env python3
"""Reconstruit une release par PR mergée dans main.

Règles:
- PR mergées dans main, ordre chronologique de merge;
- label release: skip = pas de release;
- première release v0.1.0;
- PR #188 = v1.0.0 (ancre historique);
- type: breaking / semver: major = major, type: feature / semver: minor = minor,
  sinon patch.
Sans --executer, affiche seulement le plan.
"""
import argparse
import json
import os
import re
import sys
import time
import urllib.parse
import urllib.request

API = "https://api.github.com"
REPO = os.environ.get("GITHUB_REPOSITORY", "tbracquart/nixos-config")
TOKEN = os.environ.get("GH_TOKEN") or os.environ.get("GITHUB_TOKEN")

CATEGORIES = [
    ("type: breaking", "💥 Changements incompatibles"),
    ("type: feature", "✨ Fonctionnalités"),
    ("type: bug", "🐛 Corrections"),
    ("type: fix", "🐛 Corrections"),
    ("type: maintenance", "🔧 Maintenance"),
    ("type: security", "🛡️ Sécurité"),
    ("type: documentation", "📝 Documentation"),
]


def api(method, path, data=None):
    req = urllib.request.Request(API + path, method=method)
    req.add_header("Accept", "application/vnd.github+json")
    req.add_header("X-GitHub-Api-Version", "2022-11-28")
    if TOKEN:
        req.add_header("Authorization", f"Bearer {TOKEN}")
    body = None
    if data is not None:
        body = json.dumps(data).encode()
        req.add_header("Content-Type", "application/json")
    for tentative in range(6):
        try:
            with urllib.request.urlopen(req, data=body) as resp:
                raw = resp.read()
                return json.loads(raw) if raw else None
        except urllib.error.HTTPError as e:
            if e.code == 404 and method == "DELETE":
                return None
            if e.code in (403, 429, 500, 502, 503) and tentative < 5:
                attente = int(e.headers.get("Retry-After") or 2 ** tentative * 5)
                print(f"HTTP {e.code} sur {method} {path}, nouvel essai dans {attente}s")
                time.sleep(attente)
                continue
            raise RuntimeError(f"{method} {path}: HTTP {e.code} {e.read().decode(errors='replace')[:500]}")


def paginate(path):
    out, page = [], 1
    while True:
        sep = "&" if "?" in path else "?"
        batch = api("GET", f"{path}{sep}per_page=100&page={page}")
        out.extend(batch)
        if len(batch) < 100:
            return out
        page += 1


CORRECTIONS_LABELS = {
    # Nouveautés CI: patch, la version décrit le système installé, pas le dépôt.
    10: (["type: feature"], ["type: maintenance", "semver: patch"]),
    67: (["type: feature"], ["type: maintenance", "semver: patch"]),
    116: (["type: feature"], ["type: maintenance", "semver: patch"]),
    122: (["type: feature"], ["type: maintenance", "semver: patch"]),
    # PR sans type.
    284: ([], ["type: maintenance", "semver: patch"]),
    333: ([], ["type: maintenance", "semver: patch"]),
    352: ([], ["type: maintenance", "semver: patch"]),
    378: ([], ["type: maintenance", "semver: patch"]),
    400: ([], ["type: maintenance", "semver: patch"]),
    432: ([], ["type: maintenance", "semver: patch"]),
    451: ([], ["type: maintenance", "semver: patch"]),
    463: ([], ["type: maintenance", "semver: patch"]),
    466: ([], ["type: maintenance", "semver: patch"]),
    472: ([], ["type: maintenance"]),
    484: ([], ["type: maintenance"]),
    485: ([], ["type: fix"]),
    487: ([], ["type: fix"]),
    506: ([], ["type: maintenance", "semver: patch"]),
    533: ([], ["type: maintenance", "semver: patch"]),
    # Deux types: garder bug.
    374: (["type: maintenance"], ["semver: patch"]),
    # Majors décidés le 30 décembre 2026: retrait de Hyprland, rangement par rôles.
    517: (["semver: patch"], ["semver: major"]),
    519: (["semver: patch"], ["semver: major"]),
    # PR de pur versionnement: pas de release, comme la #277.
    59: ([], ["release: skip"]),
    60: ([], ["release: skip"]),
    62: ([], ["release: skip"]),
    145: ([], ["release: skip"]),
    147: ([], ["release: skip"]),
    162: ([], ["release: skip"]),
    192: ([], ["release: skip"]),
    287: ([], ["release: skip"]),
    288: ([], ["release: skip"]),
    551: ([], ["release: skip"]),
    552: ([], ["release: skip"]),
    553: ([], ["release: skip"]),
    555: ([], ["release: skip"]),
    556: ([], ["release: skip"]),
}


def corriger_labels():
    for number, (retirer, ajouter) in CORRECTIONS_LABELS.items():
        for label in retirer:
            api("DELETE", f"/repos/{REPO}/issues/{number}/labels/{urllib.parse.quote(label, safe='')}")
        if ajouter:
            api("POST", f"/repos/{REPO}/issues/{number}/labels", {"labels": ajouter})
        print(f"labels corrigés PR #{number}")


def plan():
    prs = paginate(f"/repos/{REPO}/pulls?state=closed&base=main&direction=asc")
    merged = sorted((p for p in prs if p.get("merged_at")), key=lambda p: p["merged_at"])
    version = None
    rows = []
    for pr in merged:
        labels = [label["name"] for label in pr["labels"]]
        if "release: skip" in labels:
            continue
        if pr["number"] == 188:
            version = [1, 0, 0]
        elif version is None:
            version = [0, 1, 0]
        elif "type: breaking" in labels or "semver: major" in labels:
            version = [version[0] + 1, 0, 0]
        elif "type: feature" in labels or "semver: minor" in labels:
            version = [version[0], version[1] + 1, 0]
        else:
            version[2] += 1
        category = next((title for label, title in CATEGORIES if label in labels), "📦 Autres changements")
        text = pr["title"]
        notes = (
            "> Cette release est publiée automatiquement après la fusion d'une pull request publiable.\n\n"
            f"## Changements\n\n## {category}\n\n- {text} (#{pr['number']})\n"
        )
        rows.append({
            "number": pr["number"],
            "tag": "v" + ".".join(map(str, version)),
            "name": "Version " + ".".join(map(str, version)),
            "sha": pr["merge_commit_sha"],
            "merged_at": pr["merged_at"],
            "notes": notes,
        })
    return rows


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--executer", action="store_true")
    args = parser.parse_args()
    if args.executer:
        corriger_labels()
    rows = plan()
    if len(rows) < 400:
        sys.exit(f"Plan anormalement court ({len(rows)} releases), abandon avant suppression")
    tags = [row["tag"] for row in rows]
    if len(set(tags)) != len(tags):
        sys.exit("Tags en double dans le plan, abandon avant suppression")
    print(f"{len(rows)} releases prévues, de {rows[0]['tag']} (PR #{rows[0]['number']}) "
          f"à {rows[-1]['tag']} (PR #{rows[-1]['number']})")
    if not args.executer:
        for row in rows:
            print(row["tag"], f"PR #{row['number']}", row["merged_at"], row["sha"][:7])
        return
    if not TOKEN:
        sys.exit("GH_TOKEN requis pour exécuter")

    existing = paginate(f"/repos/{REPO}/releases")
    planned = {row["tag"]: row for row in rows}
    # Reprise après interruption: une release déjà recréée pointe sur le bon commit.
    done = {r["tag_name"] for r in existing
            if r["tag_name"] in planned and r.get("target_commitish") == planned[r["tag_name"]]["sha"]}
    print(f"{len(done)} releases déjà reconstruites, conservées")
    for release in existing:
        tag = release["tag_name"]
        if re.fullmatch(r"v\d+\.\d+\.\d+", tag) and tag not in done:
            api("DELETE", f"/repos/{REPO}/releases/{release['id']}")
            api("DELETE", f"/repos/{REPO}/git/refs/tags/{tag}")
            print(f"supprimée {tag}")
            time.sleep(0.2)
    for row in rows:
        if row["tag"] in done:
            continue
        api("POST", f"/repos/{REPO}/releases", {
            "tag_name": row["tag"],
            "target_commitish": row["sha"],
            "name": row["name"],
            "body": row["notes"],
            "draft": False,
            "prerelease": False,
            "make_latest": "true" if row is rows[-1] else "false",
        })
        print(f"créée {row['tag']} (PR #{row['number']})")
        time.sleep(0.2)
    finales = paginate(f"/repos/{REPO}/releases")
    semver = [r for r in finales if re.fullmatch(r"v\d+\.\d+\.\d+", r["tag_name"])]
    print(f"Vérification: {len(semver)} releases SemVer présentes, {len(rows)} prévues")
    if len(semver) != len(rows):
        sys.exit("Nombre de releases final différent du plan")
    print("Reconstruction terminée.")


if __name__ == "__main__":
    main()
