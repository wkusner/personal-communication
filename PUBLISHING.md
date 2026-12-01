# Publishing

How entries get into *Personal Communications*, and what stays out.

## What is public, what is not

| Material | Where | Public? |
|---|---|---|
| Credits (`PC-`), notes (`N-`), technical reports (`TR-`), hashes and timestamp proofs (`S-`) | this repository | yes |
| Examples, figures, small data tables | the [Atlas](https://wkusner.github.io/atlas/) on wkusner.github.io | yes |
| Full arguments not yet released, methods, code, raw data | private repositories and folders | no; sealed by hash |
| Large datasets (gigabytes and up) | an institutional repository, linked from the Atlas | when released |

Rules:

1. Nothing moves from private to public except by copying a specific file into a public repository. A private repository is never switched to public, because its history would go with it.
2. What is not ready to be public is sealed: its SHA-256 goes in the ledger with an OpenTimestamps proof, and the text stays private.
3. A sealed note is cited by its hash (Woden, 2026-11-30: "cite the hash!"). It gets no DOI of its own.

## Identifiers

- `PC-YYYY-N`: a credit in someone else's work.
- `N-YYYY-N`: a note. `TR-YYYY-N`: a technical report. Scaffold a report with `python3 tools/new_tr.py --area "..." --title "..."`; it takes the next free ID.
- `S-YYYY-N`: a sealed note. Lettered IDs (`S-2026-1b`) refine an earlier note.

The year is the year the entry is made. IDs are never reused.

## Citing

- Credits, notes and reports cite the journal's concept DOI, [10.5281/zenodo.24173109](https://doi.org/10.5281/zenodo.24173109), with the entry's ID. Each GitHub release is an issue and gets its own version DOI; tag releases `v1.N.0`.
- A sealed note: `S-YYYY-N, sealed YYYY-MM-DD, SHA-256 <64 hex digits>`, with the hash exactly as in the ledger.
- A note or report may also be deposited elsewhere (for example on Hexagon, hexagonmath.org); its entry here then links the deposit.
- A report may get a Zenodo record of its own (deposited by hand, so the DOI can be reserved and printed on the PDF), `isPartOf` the journal. (Claude, proposal; not yet used.)

## Hashes and timestamps of notes and reports

Every note and report is hashed and timestamped when it goes up, so its text is fixed and dated independently of
GitHub and Zenodo. In marple's Terminal:

```
cd ~/Documents/GitHub/personal-communication && python3 tools/stamp_reports.py
```

This writes `SHA256SUMS` (the SHA-256 of every file) in each new entry folder, stamps it with OpenTimestamps
(`SHA256SUMS.ots`) and lists the entry in [HASHES.md](HASHES.md). A few hours later, `python3 tools/stamp_reports.py --upgrade`
upgrades the proofs to Bitcoin attestations. A hashed entry is frozen: a correction is a new version or a new ID.
`--check` verifies everything without changing anything.

## Release checklist

1. No placeholders remain: `grep -rn "placeholder" README.md reports/ notes/`.
2. Every seal an entry cites is in the ledger, with its `.sha256` and `.ots` files; every note and report is in HASHES.md with its `SHA256SUMS.ots` (run `tools/stamp_reports.py`).
3. The website mirror (`/communications/` and the Atlas) matches this README; on the website, `_scripts/ledger_import.py` refreshes the sealed table.
4. Push, then check the web pages.
5. Cut the GitHub release; check that Zenodo archived it.
