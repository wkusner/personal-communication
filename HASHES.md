# Hashes of the published notes and technical reports

Each entry folder holds `SHA256SUMS` (the SHA-256 of every file in it) and `SHA256SUMS.ots`, an OpenTimestamps proof that `SHA256SUMS` existed by the time of the Bitcoin block it names. Check an entry with

```
cd reports/TR-2026-1 && shasum -a 256 -c SHA256SUMS && ots verify SHA256SUMS.ots
```

Written by `tools/stamp_reports.py`; do not edit by hand.

| ID | hashed | SHA-256 of SHA256SUMS | PDF | SHA-256 of the PDF | proof |
|---|---|---|---|---|---|
| N-2026-1 | 2026-11-30 | `f65bb6cbdfd0d775d845c1115f9696e74efcdac6136d433fb111fabc4230e3c1` | N-2026-1-critical-catenoid.pdf | `2d88dee8c3f0b6c6167ecaf17179657fb87501e2741522d543e7a4e3a712c48c` | Bitcoin attestation |
| TR-2026-1 | 2026-11-30 | `5cb8514a99ae8e7a346c2e0da1b9a10dc088b4b77f8cd4a0fff1aaa51a106133` | TR-2026-1-fb-catalogue.pdf | `372115e7abd9294c75585493719b76692adda6115848b48669a3a1d5936e1e9a` | Bitcoin attestation |
| TR-2026-1v2 | 2026-12-01 | `5e61ac4a3522462a5d84d40d081b8f501688b5919d1cd5620a7b421ab6b56179` | TR-2026-1-fb-catalogue.pdf | `a0438b71857cd42eec73d99f35f801264f523ccfde68d3b53f1e88b27b327ae0` | Bitcoin attestation |
| TR-2026-2 | 2026-11-30 | `8276fae583b013bb728881f5a8cb349bf229626a5557b1d7453fba0fffc8c6bf` | TR-2026-2.pdf | `89dd072df322fd5e069fa0374ffdf6b99852f3489a411b730ffdc4a1130bde47` | Bitcoin attestation |
| TR-2026-3 | 2026-11-30 | `1c402af6b59265f9f33670ad18e8ccb7b36ae225a945e96ba8122eb6923c0d49` | TR-2026-3.pdf | `a0e93c2f58903738830cbd5944293aef41e9cd8e14c96f7cde2c6b169ceb0836` | Bitcoin attestation |
| TR-2026-4 | 2026-12-31 | `7c744ad054dc6819e136abe386f871da3a83593ad33c7260a4acdf1303fbc3dd` | TR-2026-4.pdf | `ec63d73a6dca0e3fed1dce921b3d608a2731c4b325387f47ddd74a4007d0bd87` | stamped; calendar promise, awaiting upgrade |
