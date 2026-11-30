# 機械点検システム — 4D port of Claris sample app 0141

A 4D (21.2 LTS) port of the Claris FileMaker sample app
[機械点検システム](https://content.claris.com/jpapps/0141) (Machine Inspection
System) by 株式会社データファーム — an independent reimplementation, not
affiliated with or endorsed by the original author. The About window's 提供
field is the deploying organization's branding slot (user-configurable in the
original) and ships blank. Rebuilt ORDA-first: no classic data access,
entity-selection list boxes, one shared UI process with non-blocking windows.

## Run

Open `Project/FMP_MachineInspection.4DProject` with 4D 21.2 LTS (or newer 21.x).
On startup `On Startup` → `Start` seeds `Resources/sampleData.json` into the
data file (idempotent guard in `SeedData`) and opens the Menu window.

Headless test suite (11 machines, 50 items, 9 inspections, 45 results seeded;
14 assertions):

```bash
tool4d --skip-onstartup --create-data --data="$PWD/Data/data.4DD" \
       --startup-method=test_all --project="$PWD/Project/FMP_MachineInspection.4DProject"
```

Gate on the printed `PASS test_all` / `RESULT pass=… fail=…` lines — a failed
assertion or runtime error does **not** change the exit code.

## Structure

| Area | Forms |
| --- | --- |
| Hub | `Menu` |
| Machines | `Machines`, `MachineDetail` |
| Inspection items | `InspectionItems`, `ItemDetail` |
| Runs | `InspectionRun` (wizard: setup → OK/NG per item → finish) |
| History | `Inspections`, `InspectionDetail` |
| Misc | `About` |

`OpenWindow` reuses an existing window of the same title (hub pattern);
detail forms open blocking so the caller can refresh its list right after.

## Porting notes / 21.2 findings

See [FINDINGS.md](FINDINGS.md) for the full list — highlights:

- an entity-selection list box **requires** `listboxType: "collection"` on the
  list box itself; `dataSource` + `This.<attr>` columns alone render zero rows
  with no error,
- `store_as_UUID="true"` on text PKs breaks the 4D Analyzer's ORDA relation
  resolution (`autogenerate="true"` alone does not auto-fill a UUID either —
  set ids with `Generate UUID` yourself),
- `If (a=b+1)` is evaluated left-to-right as `(a=b)+1` → runtime error 15;
  write `a=(b+1)`,
- `Generate UUID` returns 32 hex chars without hyphens on 21.2.
