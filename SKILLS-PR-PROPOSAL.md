# Proposed PR to miyako/skills (dist)

Two verified defects plus optional new findings gathered while porting the
Claris sample app 0141 to 4D 21.2 LTS (build 100694) using this skillset.

## 1. fmptools binaries are missing from releases (blocks 4dfmp12)

`4dtools/SKILL.md` documents `fmp2json` / `fmp2sqlite` as release assets
(`tools/4dfmp12/`, macOS/Linux arm64+x64, Windows x64), and `4dfmp12/SKILL.md`
tells agents to provision them through 4dtools. The latest published release
(`v0.1.0`, 51 assets) contains **zero** `fmp*` assets, so every 4dfmp12 run
falls into the build-from-source fallback.

Suggested fix: publish `fmp2json-*` / `fmp2sqlite-*` assets in the next
`dist` release (the pinned `vendor/fmptools` submodule build already exists
in the workflow), or state explicitly in 4dtools that fmptools is
source-only for now.

## 2. 4dfmp12 build-from-source fallback says `cargo build --release`

`4dfmp12/SKILL.md` ("Tool" section): "build from source with `cargo build
--release`". fmptools upstream is a **C** project (GitHub language: C;
autotools build; statically links yajl/sqlite3/iconv — exactly as
`4dtools/SKILL.md` describes the pinned vendor build). There is no Cargo
crate; following the instruction fails immediately.

Suggested fix (per upstream README, C/autotools — there is no Cargo crate):

```sh
git submodule update --init vendor/fmptools   # in the skills checkout
cd vendor/fmptools
autoreconf -i -f      # when building from git source
./configure && make   # fmp2json needs yajl, fmp2sqlite needs sqlite
# copy fmp2json + fmp2sqlite into DEST_DIR=tools/4dfmp12
```

(Align the wording with 4dtools' own description of the same build.)

## 3. Optional new findings from this port (reproduced on 21.2 LTS 100694)

### 3.1 4dcatalog: the recommended UUID-PK template breaks the Analyzer's ORDA relations
`4dcatalog/SKILL.md` "Primary keys → UUID PK (alternative)" recommends
`type="10" … autogenerate="true" store_as_UUID="true"`. With
`store_as_UUID="true"` present, the 4D Analyzer reports
`The property <relationName> is unexpected` for **every** ORDA relation
access (false positives; relations still work at runtime). Bisected: the
attribute alone triggers it; `type="10" autogenerate="true"` **without**
`store_as_UUID` resolves relations cleanly. Also: `autogenerate="true"` on a
text PK does not auto-fill a UUID at runtime — code must set ids with
`Generate UUID` (which returns 32 hex chars, no hyphens, on 21.2).

Suggested fix: drop `store_as_UUID="true"` from the UUID-PK template (or add
a warning box documenting the Analyzer false positives), and note that
`autogenerate` does not populate text UUIDs at runtime.

### 3.2 4dlang pitfalls: comparison + arithmetic needs explicit parentheses
`pitfalls.md` already documents "no arithmetic precedence" (`3+4*5=35`). A
sharper instance worth adding: **comparison mixed with arithmetic** —
`If ($len=$before+1)` is evaluated as `($len=$before)+1` and throws runtime
error 15 ("This operation is not compatible with the two arguments"); it must
be written `If ($len=($before+1))`. Reproduced in a minimal probe on 21.2;
the 4D Analyzer does not flag it.

### 3.3 4dlang/4dorda: `Form` is read-only outside a form context
In a startup method with no form loaded, `Form` reads as an object
(Value type 38) but any property assignment (`Form.x:=…`) throws
`-10701 Undefined Object`. Headless test code must keep form-bound state in
local variables. (Related known fact worth stating: entities reject
arbitrary property assignment with `-10729`, which is why form handoff data
must be wrapped: `New object("machine"; $entity)`.)

### 3.4 4dform: nothing warns about a missing `listboxType`
`references/objects/listbox.md` documents the empty-list failure mode
correctly; a schema-level or doc-level "checklist" callout near the entity
selection example would save the most common first-run mistake (schema
validation passes either way, list stays empty, no error anywhere).

### 3.5 4dlsp: void commands pass validation in expression position
`If (CONFIRM(...))` compiles clean under `tool4d-lsp-stdio check-syntax` and
runs without error (probe on 21.2 LTS 100694: the If silently follows the
OK system variable), although CONFIRM is a procedure that returns nothing —
the documented pattern is `CONFIRM(...)` then `If (OK=1)`. A return-value
check for known-void commands in expression position would catch a whole
class of silent bugs (`If (ALERT(...))` would presumably behave the same).

### 3.6 4dlang: destructive-confirm recipe (CONFIRM + OK)
CONFIRM is a procedure that sets the OK system variable — it cannot be used
as an `If` condition. Its optional parameters customize button **text** only;
the OK button always carries the default-button property but its **position
is platform dependent** (opposite on Windows). For destructive actions, put
the safe action on the OK/default button and the destructive action on the
cancel button, then branch on the cancel choice — Enter then always lands on
the safe action on every platform:

```4d
CONFIRM("点検を破棄しますか？"; "キャンセル"; "破棄")
If (OK=0)
	CANCEL
End if
```

### 3.7 4dfmp12 / demo-shareable-repo: don't publish the surveyed .fmp12
The skills route agents through fmptools surveys of third-party FileMaker
sources, but neither `4dfmp12` nor `demo-shareable-repo` says what to do
with the source file afterwards. A port that ships the original .fmp12 in
its published repository redistributes the upstream author's work (in this
case 株式会社データファーム's, via a Claris sample app). Suggested note:
survey the file locally, keep it out of version control (`Source/` in
.gitignore), and attribute the original author in the README/About without
implying endorsement.
