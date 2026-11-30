# 機械点検システム (Machine Inspection System) — FileMaker → 4D Port

Source: Claris sample app 0141 「機械点検システム」 (Data Farm Co., Ltd., published 2024-04-26, modified 2024-08-30).
FileMaker source: `Source/機械点検システム.fmp12` (extracted with `fmp2json`/`fmp2sqlite`, see `tools/4dfmp12/`).

Target: 4D 21.2 LTS (`compatibilityVersion: 2102`), project mode, ORDA, `tokenizedText: false`.

## Data model mapping

FileMaker table → 4D table (ORDA dataclass). English ORDA-friendly names, Japanese titles in the UI.

| FileMaker | 4D table | Records (source) | Notes |
|---|---|---|---|
| 機械 | `Machines` | 11 | machine master |
| 点検項目 | `InspectionItems` | 50 | inspection points per machine |
| 解答選択枝 | `AnswerChoices` | 2 | OK (判別=1) / NG (判別=999) |
| 点検 | `Inspections` | 9 | one inspection run |
| 点検内容 | `InspectionResults` | 45 | per-item result of a run |
| 設定 | `AppSettings` | 1 | company name, logo, window positions |
| `----`, `-----`, `------`, `top` | — | 0 | layout-divider table occurrences, no data — not ported |

### Field mapping

**Machines (機械)**

| FileMaker | 4D field | Type | Note |
|---|---|---|---|
| 主キー | `id` | UUID PK, autogenerate | |
| 機械名 | `name` | Text | |
| 型番 | `model` | Text | |
| 設置場所 | `location` | Text | |
| メーカー | `manufacturer` | Text | |
| 故障連絡先 | `contact` | Text | |
| 備考 | `notes` | Text | |
| 画像 | `photo` | Picture | container not exported by fmptools |
| タイトル_表示, タイトル_詳細ヘッダ | — | — | layout title helpers, not data |
| 点検項目：項目数 | *(computed)* `itemCount` | | `MachinesEntity` computed attribute over the 1→N relation |
| 作成情報タイムスタンプ/作成者/修正… | `createdAt` / `modifiedAt` | | audit columns kept; set in code (FileMaker auto-enter) |

**InspectionItems (点検項目)**: `id`, `machineID` FK, `name` (点検箇所名), `description` (点検項目：説明), `notes` (点検項目：備考), `photo` (点検項目：写真), `sortOrder` (点検項目：並び順), `createdAt`/`modifiedAt`.

**AnswerChoices (解答選択枝)**: `id`, `label` (解答名: OK/NG), `code` (判別: 1/999).

**Inspections (点検)**: `id`, `machineID` FK, `title` (タイトル欄), `inspector` (点検者), `status` (ステータス: 完了/未完了), `okCount` (合計_OK), `ngCount` (合計_NG), `itemCount` (合計_点検項目), `createdAt`/`modifiedAt`.
Not ported: `value_1`/`value_999` (input-row mirrors of the 判別 codes), `入力用_作業者`/`入力用_作業タイトル` (input-form scratch copies of 点検者/タイトル欄), `型番` (snapshot copy of the machine's model), `タイトル欄`→`title` rename kept.

**InspectionResults (点検内容)**: `id`, `inspectionID` FK, `itemID` FK, `itemName` (請求項目名 — label snapshot taken at inspection time), `result` (点検結果: OK/NG), `memo` (点検備考), `photo` (画像), `createdAt`/`modifiedAt`.

**AppSettings (設定)**: `id`, `companyName` (会社名), `logo` (ロゴ).
Not ported: `カードウインドウ_マイナス値_*` / `新規ウインドウ_*` window-position scratch fields (FileMaker card-window positioning trick; 4D positions windows directly), `保存用：*` copies.

## Decisions

- **Audit columns**: kept as `createdAt`/`modifiedAt` (set in code on create/save) instead of FileMaker's four auto-enter columns (timestamp+account × create/modify). No user accounts in the port.
- **Sample data**: rebuilt verbatim from the fmp12 dump, including the original's typos (`数値をを確認して点検`, `正しく動くがどうか`, `水道管部部分`) and the full-width space in `工業用　縫製ミシン`, per the 4dfmp12 verification workflow.
- **Container pictures**: fmptools does not export container contents; `photo`/`logo` fields stay empty and all picture rendering is Null-guarded. Recorded as a known gap.
- **UI language**: Japanese only, matching the source app; strings are written directly in forms (no XLIFF) — a localisation pass would be a separate task (`4dlocalise`).
- **点検結果 values**: stored as the labels `OK`/`NG` (what the source stores), not the 判別 codes.

## UI mapping (from the Claris screenshots + app description)

FileMaker layouts are not extractable from the .fmp12 (proprietary compressed parts; fmptools extracts tables only). UI reconstructed from the two official screenshots (OCR) and the app description.

| FileMaker screen | 4D form | Content |
|---|---|---|
| Main menu (card window) | `Menu` | title 機械点検システム, buttons 機械一覧 / 点検項目一覧 / 点検を実施 / 点検履歴一覧 / About / 閉じる |
| 機械一覧 | `Machines` | list box: 写真, 機械名, 型番, 点検項目数; buttons 機械を追加 / 機械検索 / すべて表示 / ソート解除 / メニュー |
| 機械詳細 (inferred) | `MachineDetail` | machine fields + its inspection items + 新規点検 |
| 点検項目一覧 (inferred) | `InspectionItems` | list of items per machine; add / edit / delete |
| 点検項目詳細 (inferred) | `ItemDetail` | name, description, notes, photo, machine, order |
| 点検を実施 (inferred) | `InspectionRun` | one item at a time: OK/NG buttons, memo + photo for NG, 前/次, progress, 完了 |
| 点検履歴一覧 (inferred) | `Inspections` | history list: date, machine, title, inspector, OK/NG counts, status |
| 点検履歴詳細 (inferred) | `InspectionDetail` | read-only results of one run |
| About / info・アンケート | `About` | version + company name from AppSettings |

## Port architecture

- Startup: `Start` method per the `4dstartup` hub pattern — `Menu` is the hub, children open in their own windows beside it and are reused by title.
- Data access: ORDA only (`ds.Machines…`), relations navigated as attributes (`machine.inspectionItems`, `result.inspection`).
- Seeding: `Resources/sampleData.json` generated from the fmp12 dump; `SeedData` imports with `fromCollection()` in two passes (parents, then children) when the database is empty.
- Forms are JSON (`.4DForm`) with object methods; list boxes bind to entity selections.
