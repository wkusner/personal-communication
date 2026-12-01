#!/usr/bin/env python3
"""Scaffold the next technical report: reports/TR-YYYY-N/ with a .tex file and Zenodo metadata.

Usage: python3 tools/new_tr.py --area "Minimal annuli" --title "Working title" [--keywords a,b]
The ID is the next free TR-<this year>-N. Nothing is sealed or uploaded by this script.
"""
import argparse, datetime, json, pathlib, re

root = pathlib.Path(__file__).resolve().parent.parent
reports = root / "reports"
ap = argparse.ArgumentParser()
ap.add_argument("--area", required=True)
ap.add_argument("--title", required=True)
ap.add_argument("--keywords", default="")
a = ap.parse_args()

year = datetime.date.today().year
taken = [int(m.group(1)) for p in reports.glob(f"TR-{year}-*")
         if (m := re.fullmatch(rf"TR-{year}-(\d+)", p.name))]
tid = f"TR-{year}-{max(taken, default=0) + 1}"
d = reports / tid
d.mkdir()

tex = (reports / "template" / "tr-template.tex").read_text()
for k, v in {"@ID@": tid, "@TITLE@": a.title, "@AREA@": a.area,
             "@DATE@": datetime.date.today().isoformat(), "@DOI@": "10.5281/zenodo.RESERVE",
             "@SEAL@": "S-YYYY-N", "@SEALHASH@": "pending"}.items():
    tex = tex.replace(k, v)
(d / f"{tid}.tex").write_text(tex)

meta = {
    "title": f"{a.title} ({tid})",
    "upload_type": "publication",
    "publication_type": "report",
    "description": f"Technical report {tid} in personal communication. Statement and sketch; "
                   "the full argument is sealed (SHA-256 in the ledger of personal communication).",
    "creators": [{"name": "Kusner, Wöden", "affiliation": "Lawrence University",
                  "orcid": "0000-0003-4973-6580"}],
    "license": "cc-by-4.0",
    "keywords": [k for k in a.keywords.split(",") if k] + [a.area],
    "related_identifiers": [
        {"identifier": "10.5281/zenodo.24173109", "relation": "isPartOf", "scheme": "doi"}
    ],
    "notes": "Sealed full version: S-YYYY-N, SHA-256 pending.",
}
(d / "zenodo.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n")
print(f"created {d.relative_to(root)}")
