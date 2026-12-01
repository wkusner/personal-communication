#!/usr/bin/env python3
"""Hash and timestamp the published notes and technical reports (N-, TR-) of personal communication.

For every entry folder (notes/N-*, reports/TR-*) this script:

  1. writes SHA256SUMS (the format of `shasum -a 256`) over every file in the folder, SHA256SUMS* excepted;
  2. stamps SHA256SUMS with OpenTimestamps (`ots stamp`), giving SHA256SUMS.ots, when `ots` is installed;
     otherwise the entry is recorded as "pending" and the next run stamps it;
  3. records the entry in HASHES.md: the date it was hashed, the SHA-256 of SHA256SUMS, the main PDF and its
     SHA-256, and the state of the proof (pending, or the Bitcoin attestation once upgraded).

Hashed entries are frozen. If a file no longer matches its SHA256SUMS, the script stops and changes nothing:
a corrected report is a new version with its own folder (for example TR-2026-1v2) or a new ID.

  python3 tools/stamp_reports.py            hash new entries, stamp what is pending, refresh HASHES.md
  python3 tools/stamp_reports.py --upgrade  also run `ots upgrade` on every proof (after a few hours)
  python3 tools/stamp_reports.py --check    verify every SHA256SUMS and report each proof; change nothing

Run it in a Terminal where `ots` is installed:
  cd ~/Documents/GitHub/personal-communication && python3 tools/stamp_reports.py

Verifying an entry by hand:
  cd reports/TR-2026-1 && shasum -a 256 -c SHA256SUMS && ots verify SHA256SUMS.ots
"""
import argparse, datetime, hashlib, json, pathlib, shutil, subprocess, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
BITCOIN = bytes.fromhex("0588960d73d71901")      # OpenTimestamps Bitcoin block header attestation tag
PENDING = bytes.fromhex("83dfe30d2ef90c8e")      # OpenTimestamps pending (calendar) attestation tag
STATE = ROOT / "HASHES.json"


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def entries():
    for base in ("notes", "reports"):
        for d in sorted((ROOT / base).glob("*-*-*")):
            if d.is_dir() and d.name[:2] in ("N-", "TR"):
                yield d


def sums_text(d):
    files = sorted(p for p in d.rglob("*") if p.is_file() and not p.name.startswith("SHA256SUMS") and p.name != ".DS_Store")
    return "".join(f"{sha256(p)}  {p.relative_to(d).as_posix()}\n" for p in files)


def proof_state(ots):
    if not ots.exists():
        return "pending (no proof yet)"
    data = ots.read_bytes()
    if BITCOIN in data:
        return "Bitcoin attestation"
    if PENDING in data:
        return "stamped; calendar promise, awaiting upgrade"
    return "proof present, state unknown"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--upgrade", action="store_true")
    ap.add_argument("--check", action="store_true")
    a = ap.parse_args()
    state = json.loads(STATE.read_text()) if STATE.exists() else {}
    ots = shutil.which("ots")
    today = datetime.datetime.now(datetime.timezone(datetime.timedelta(hours=-6))).date().isoformat()
    problems = []
    for d in entries():
        sums = d / "SHA256SUMS"
        now = sums_text(d)
        if sums.exists():
            if sums.read_text() != now:
                problems.append(f"{d.name}: files differ from SHA256SUMS (hashed entries are frozen; make a new version)")
                continue
        elif a.check:
            problems.append(f"{d.name}: not hashed yet")
            continue
        else:
            sums.write_text(now)
            print(f"{d.name}: wrote SHA256SUMS")
        rec = state.setdefault(d.name, {})
        rec.setdefault("hashed", today)
        rec["sha256sums"] = sha256(sums)
        pdfs = [l.split("  ", 1) for l in now.splitlines() if l.endswith(".pdf")]
        rec["pdf"], rec["pdf_sha256"] = (pdfs[0][1], pdfs[0][0]) if pdfs else ("", "")
        proof = d / "SHA256SUMS.ots"
        if not a.check:
            if not proof.exists() and ots:
                r = subprocess.run([ots, "stamp", str(sums)], capture_output=True, text=True)
                print(f"{d.name}: ots stamp {'ok' if r.returncode == 0 else 'failed: ' + r.stderr.strip()}")
            elif a.upgrade and proof.exists() and ots and BITCOIN not in proof.read_bytes():
                r = subprocess.run([ots, "upgrade", str(proof)], capture_output=True, text=True)
                print(f"{d.name}: ots upgrade: {(r.stdout + r.stderr).strip().splitlines()[-1] if (r.stdout + r.stderr).strip() else 'done'}")
        rec["proof"] = proof_state(proof)
        print(f"{d.name}: {rec['sha256sums']}  {rec['proof']}")
    if not ots and not a.check:
        print("ots is not installed here: entries stay pending; run this again where ots is installed (pip install opentimestamps-client).")
    if not a.check:
        STATE.write_text(json.dumps(state, indent=1, sort_keys=True) + "\n")
        rows = ["# Hashes of the published notes and technical reports", "",
                "Each entry folder holds `SHA256SUMS` (the SHA-256 of every file in it) and `SHA256SUMS.ots`, an "
                "OpenTimestamps proof that `SHA256SUMS` existed by the time of the Bitcoin block it names. Check an entry with",
                "", "```", "cd reports/TR-2026-1 && shasum -a 256 -c SHA256SUMS && ots verify SHA256SUMS.ots", "```", "",
                "Written by `tools/stamp_reports.py`; do not edit by hand.", "",
                "| ID | hashed | SHA-256 of SHA256SUMS | PDF | SHA-256 of the PDF | proof |",
                "|---|---|---|---|---|---|"]
        for k in sorted(state, key=lambda s: (s.split("-")[0], s)):
            r = state[k]
            rows.append(f"| {k} | {r['hashed']} | `{r['sha256sums']}` | {r['pdf']} | `{r['pdf_sha256']}` | {r['proof']} |")
        (ROOT / "HASHES.md").write_text("\n".join(rows) + "\n")
    for p in problems:
        print("STOP:", p, file=sys.stderr)
    sys.exit(1 if problems else 0)


if __name__ == "__main__":
    main()
