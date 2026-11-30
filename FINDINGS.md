# Findings — porting 機械点検システム to 4D 21.2 LTS (build 100694)

Environment: macOS, 4D 21.2 LTS (100694), project mode, ORDA only.
Every item below was reproduced at runtime (headless `tool4d` or the full app),
not just inferred from docs.

## 1. Form / UI

### 1.1 Entity-selection list boxes render zero rows without `listboxType`
`dataSource: "Form.machines"` on the list box plus `currentItemSource` and
`This.<attr>` column bindings pass schema validation **and** render an empty
list with no error. The list box stays array-based and never reads the entity
selection. Fix: `"listboxType": "collection"` on the list box object.
(4dform reference documents it; easy to miss because nothing warns you.)

### 1.2 `Form` is not writable outside a form context
In a startup method (no form loaded) `Form` reads as an object (Value type 38)
but `Form.x:=…` throws `-10701 Undefined Object`. Headless tests must keep
form-bound state in local variables.

### 1.3 Entities reject arbitrary property assignment
`$entity.customProp:="x"` → `-10729 Unknown member method`. This is why form
handoff data must be a wrapper: `New object("machine"; $entity)`.

### 1.4 Flat buttons can be invisible
`style: flat` with a white stroke on a dark header rendered nothing in both
the fourdform static preview and the real runtime (OCR found no label).
Regular system buttons are safe.

### 1.5 Column widths must fit the list box
Sum of column widths > list box width clips the last columns; keep
`resizingMode: "legacy"` and `truncateMode: "none"` on columns/footers.

## 2. Language (classic) — 21.2 pitfalls

### 2.1 `If (a=b+1)` is `(a=b)+1`
4D evaluates operators strictly left-to-right with **no arithmetic-over-
comparison precedence**: `If ($len=$before+1)` throws runtime error 15
("operation not compatible with the two arguments") because it computes
`($len=$before)+1` = boolean+number. Write `If ($len=($before+1))`.
Same family: `If (a | b)` / `a || b` on booleans → errors 58/15; use nested
`If`s or separate conditions.

### 2.2 `Null` takes no parameters
`Null($x)` → error 58 "A ')' was expected"; test with `$x=Null` — but object
`=Null` comparison also fails (error 50). Prefer capability checks
(`$file.exists`) over null probes. Note the 4D Analyzer/LSP does **not** catch
any of these; they only fail at runtime.

### 2.3 `Generate UUID` returns 32 chars (no hyphens)
Not the familiar 36-char form. Also: `autogenerate="true"` on a text (type 10)
PK does **not** auto-fill a UUID at runtime — set ids explicitly.

### 2.4 Commands that don't exist under the expected name
- `OK CONFIRM(...)` → "Missing expression" — and the tempting rewrite
  `If (CONFIRM(...))` is also wrong: CONFIRM is a **procedure** that sets the
  OK system variable and returns nothing. The documented pattern is two
  statements:
  ```4d
  CONFIRM(message; okBtn; cancelBtn)
  If (OK=1)
  	…
  End if
  ```
  Empirically `If (CONFIRM(...))` does not raise a syntax or runtime error —
  it silently evaluates (headless probe: follows the auto-answered OK value)
  — and 4dlsp check-syntax does not flag it either. A void command in
  expression position passes every gate.
- Destructive confirms: the OK button always carries the default-button
  property, but its **position is platform dependent** (opposite on Windows) —
  never rely on position. The optional parameters only customize button
  **text**, which is the tool that matters: put the safe action on the
  OK/default button and the destructive action on the cancel button, then
  branch on the cancel choice:
  ```4d
  CONFIRM("点検を破棄しますか？"; "キャンセル"; "破棄")
  If (OK=0)
  	// 破棄 clicked — the destructive action
  	CANCEL
  End if
  ```
  (Enter/Return always triggers the safe キャンセル, regardless of platform.)
- `OBJECT SET DISABLED` → syntax error; use `OBJECT SET ENABLED(*; obj; False)`.

### 2.5 Selection/entity typing
`var $e : cs.MachinesEntity` + `ds.Machines.all()` → "Impossible to cast
cs.MachinesSelection to cs.MachinesEntity". Type selections as
`cs.XxxSelection`.

## 3. Catalog / structure

### 3.1 `store_as_UUID="true"` breaks the Analyzer's ORDA relations
With `store_as_UUID` on text PK attributes, the 4D Analyzer reports
"The property inspectionItems/machine is unexpected" for **every** relation
access (false positives), while plain `type="10" autogenerate="true"` resolves
relations fine. Bisected and verified; longint-key projects are unaffected.

## 4. Headless testing with tool4d

- A data file cannot be created without `--create-data --data=…` (and the
  `Data/` directory); otherwise `[-10524] current data file not found`.
- `Resources/sampleData.json` must live in the **repo-root** `Resources/`,
  not `Project/Resources/` — `File("/RESOURCES/…")` resolves to the former.
- Gate on printed markers (`PASS test_all`), never the exit code: failed
  assertions and runtime errors still exit 0.
- `ON ERR CALL` handler + `LOG EVENT(Into system standard outputs; …)` gives
  method:line(errCode) logging; execution **resumes** after the failing
  statement, which can skip an `If` block and continue past `End if` —
  expect cascading weirdness after the first error.
- `LOG EVENT` strings: concatenate numbers only via `String()`; `+"text"+42`
  is error 15.

## 5. Runtime captures (full app)

`dialog_screenshot_with_data` + a per-form `capture_factory` (returns the
`Form` handoff object) captures every form with live data via
`--user-param "Form:Page:lang:factory:/out.png"`. Static fourdform previews
show literal `dataSource` expressions — only runtime captures show real rows.
Run captures **one per process**; looping them in one shell invites timeouts
that orphan the 4D process.

## 6. Verified end state

- `test_all`: 14 pass / 0 fail (seed counts, 1toN/Nto1 traversal, computed
  attribute, contains query, negative PK probe, UUID length, drop, reimport,
  seed guard, run-flow write path incl. cleanup).
- All 9 forms captured at runtime with live data; list rows OCR-verified.
- Real-app startup exercised: On Startup → Menu window; scripted clicks
  verified Menu → Machines, live search (filter → 0台), すべて表示 reload,
  double-click row → blocking MachineDetail (correct entity data), 閉じる
  close-and-refresh.
