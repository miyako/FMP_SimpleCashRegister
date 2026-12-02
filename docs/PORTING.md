# Porting notes — FileMaker 簡易レジスター → 4D

How the Claris FileMaker sample
[簡易レジスター](https://content.claris.com/jpapps/0135) was ported to a 4D
project, and every 4D-specific gotcha hit on the way. Verified against
**4D 21.2 LTS (100695)** on macOS (Apple silicon).

## 1. Surveying the source

The `.fmp12` was read with `fmptools` (no FileMaker Pro needed):

- `fmptools dump` for tables/columns/records (schema + sample data as JSON)
- layout and script inventory for the workflow

Findings carried into the port:

| FileMaker | 4D |
|---|---|
| Tables `Settings`, `Menus`, `Staffs`, `SaleLines` | same four tables in `catalog.4DCatalog` (collation `ja`) |
| Menu records 0001–0013 (prices 500 … 250) | seeded verbatim from `Resources/seed.json` |
| Staff names with U+3000 (芥川　寅之介 …) | kept verbatim; asserted byte-exact in the test |
| Menu tabs 定食/麺類/丼物/ドリンク/デザート/その他 | stored as one `menuTabNames` text joined with `Char(29)` (U+001D), split at runtime |
| Layouts → Start / Register / Settings | project forms `Start`, `Register`, `Settings` |
| Save-as-PDF report layouts | classic print engine → PDF (`SalesReport` print form) |
| E-mail the report as attachment | out of scope for this port |

## 2. Porting decisions

- **Business day**: the FileMaker sample ships 2024/06/11 as its sample
  business day. The port seeds `Current date` instead so the demo is alive on
  any day it is opened; the seed is otherwise verbatim.
- **Cart state** lives in `Form.cartLines` (collection of objects) as the
  source of truth; `Reg_RefreshCartDisplay` rebuilds the display collection
  for the list box from it. Keypad input goes through `Reg_AppendDigits`
  (collapses leading zeros, caps at 9 digits).
- **Payment modes**: 現金 (cash, change = deposit − subtotal, deposit must
  cover the subtotal) and 預かり (on-account, no change). The totals inputs
  are display-only; the deposit is entered with the keypad, as in the
  original.
- **Checkout** writes one `SaleLines` entity per cart line with
  `Current date`/`Current time`, then clears the cart.
- **Reports** are printed with `SET PRINT OPTION(Destination option; 3;
  path)` + `FORM LOAD("SalesReport"; data)` + `PRINT FORM` — see the print
  engine notes below for why 4D Write Pro was rejected.

## 3. 4D language gotchas (each one cost a debugging round)

- **Project layout**: the `.4DProject` file must sit at
  `Project/{Name}.4DProject`. Putting it inside `Sources/` makes 4D resolve
  `Sources/Methods` as `Sources/Sources/Methods` and every
  `--startup-method` fails with `[-10508] Project method not found`.
- **No line continuation**: a statement ends at the line end; a trailing
  `\` does not continue it.
- **`If` conditions must be parenthesized**: `If (Not($x))` — the
  unparenthesized form fails with error 37 ("A `:=` was expected") plus
  orphaned `End if` errors.
- **There is no `Day of Week` command.** Weekday is computed with a
  Monday-anchored modulo: `(($day-!2000-01-03!)%7)` into a 月火水木金土日
  array.
- **`DataClass` has no `.save(obj)` member** (`[-10729] Unknown member
  method`): use `ds.X.new()` + field assigns + `$entity.save()`.
- **`Text` has no `.length` property** (error 55 "A Boolean argument was
  expected" in conditions): use `Length($text)`. Collections and entity
  selections do have `.length`.
- **There is no `Integer` command** — it resolved as an unknown *project
  method* (`[-10508]`); truncation is `Int()`.
- **Entity deletion is `.drop()`**, not `.remove()`.
- **`CONFIRM` returns nothing** — it sets the `OK` system variable; write
  `CONFIRM(...)` then `If (OK=1)`.
- **There is no `Hour of` command.** A 4D time is seconds since midnight:
  hour = `time\3600`.
- **`JSON Parse` of `seed.json` read with `File("/RESOURCES/seed.json")
  .getText()`** works headless; `\u001d` escapes survive the round trip.

## 4. Write Pro is unusable headless

`WP New` — even with no arguments — **segfaults tool4d** (21.2 LTS, macOS
arm64): `EXC_BAD_ACCESS / SIGSEGV` in `WriteImportInternal(runtime4dLink*,
bool)`, before any document exists. The first report implementation built an
HTML string and crashed the whole process on `WP New($html)`.

The reports therefore use the **classic printing engine** instead, which
works headless in `tool4d` and in GUI 4D alike.

## 5. Printing to PDF — three separate traps

1. **A print form without markers prints blank/truncated pages.** The
   `SalesReport` form declares `"markerHeader": 0, "markerBody": 760` at the
   form root; without them the detail area has zero height.
2. **The PDF is written asynchronously after `CLOSE PRINTING JOB`.** Reading
   (or asserting on) the file immediately after the job closes yields a
   missing or 0-byte file — `Reg_PrintFormToPDF` polls
   `Get document size($path)` for up to ~5 s before returning.
3. **Path building**: `Folder(fk database folder).platformPath` ends with a
   path separator, so `... + "/name.pdf"` produces a file literally named
   `:name.pdf`. Build paths with `Folder(...).file("name.pdf").platformPath`.
   `System folder(Desktop)` returns an HFS-style path, which the print
   engine accepts fine.

## 6. tool4d headless protocol

- `--data` must be an **absolute** path on macOS (relative → "Read-only file
  system"); `--create-data` creates the missing data file.
- **Gate on a stdout marker, never on the exit code**: a failed `ASSERT`
  prints to stderr and the process still exits 0. `Test_All` ends with
  `LOG EVENT(Into system standard outputs; "PASS Test_All")`.
- Install an error handler (`ON ERR CALL`) while debugging: the handler log
  names the failing method and line (`failed in Reg_AppendDigits:10 (55)`),
  which raw stderr does not.
- **The data file is locked by a running GUI 4D** — run headless probes
  against a scratch copy of the project while a GUI instance is open.
- A whole-project compile check: copy the project, add a method calling
  `Compile project`, run it with `tool4d`, read `compile.json`. The compile
  caught four errors that the interpreted run silently forgave (`Integer`,
  `.remove()`, two unparenthesized `CONFIRM` conditions).

## 7. Form authoring

- `boon` + the 4D Form schema validates every form; `input` `multiline` is
  the enum `"automatic"|"yes"|"no"` and `wordwrap` is
  `"automatic"|"normal"|"none"` — not booleans.
- `fourdform -o out.png --language ja form.4DForm` renders static previews
  (`docs/previews/`).
- **`colorScheme: "light"`** pins the demo to light mode; without it the
  list box follows macOS dark mode while the form's own static rects keep
  their fixed light colors, which looks broken on a dark-mode desktop.
- Print forms use `"destination": "detailPrinter"` (not `"print"`).
- **A collection list box needs `"listboxType": "collection"` on the list
  box object.** It is not inferred from the `dataSource`: without it the
  box is array-based, never reads `Form.cart`, and the list stays **empty
  with no error** even though the data is assigned — schema validation
  passes either way. Symptom seen live: headers rendered, rows never did.
- **An `input` defaults to a white background** (`fill` unset): two
  display-only banner inputs with white text (`stroke: "#FFFFFF"`) and
  `borderStyle: "none"` were white-on-white and invisible. Set
  `"fill": "transparent"` (or a color) explicitly; a `text` object is
  transparent by default, an `input` is not.
- **Button shortcuts** (`shortcutKey` + modifier flags) drive the keypad
  from the keyboard: digits `0`–`9` as plain characters, Backspace as the
  special value `"[Backspace]"` (the schema enumerates `[F1]`…`[Esc]`,
  `[Backspace]`, arrows, etc. for non-character keys). Verified live by
  typing `2000` + Backspace → the deposit showed ¥200 with no mouse click.
- **`String(value; format)` overflows silently**: a format holds one digit
  position per `#`/`0`, and a value that does not fit renders as `<<<<<<<`
  (`String(999999999; "###,##0")` → `<<<<<<<`, 7 positions for 9 digits).
  Keep the input cap and the display format aligned: the keypad buffer caps
  at 9 digits and `Reg_FormatYen` uses `"###,###,##0"` (9 positions), so the
  largest enterable amount always renders in full. Verified live at the cap
  (¥200,000,000) and headless (`Reg_FormatYen(999999999)`).
- **Button titles can be multi-line**: a `Char(Carriage return)` inside an
  `OBJECT SET TITLE` string renders as a second line. The 136px menu buttons
  could not fit `オレンジジュース　¥180` on one line (ellipsis); name on
  line 1 and price on line 2 fits every seeded name.
- **`Split string` does not split on `Char(29)`** (U+001D, the FileMaker
  group separator): it returns the whole string as a single element.
  `Replace string` deletes the separator instead of substituting it, and
  `Position` reports a wrong offset. Only per-character scanning via
  `Character code` is reliable — see `Reg_SplitTabNames`. The bug made the
  first tab button render the joined list (`定食麺類丼物ドリン・・・`)
  and left tabs 2-6 empty.
- **Sales belong to the operating business day, not the calendar date.**
  `btnCheckout` stamps every 取引管理明細 row with `Settings.businessDay`
  (the day shown on the register banner). The first cut used
  `Current date`, and the daily report — which queries
  `saleDate = Settings.businessDay` — showed 0 sales for every checkout
  made on a later calendar day. The FileMaker original reports on the
  営業日 too; stamp the transaction date from the settings record.
- **Inputs that must not accept a carriage return declare
  `"multiline": "no"` explicitly** (the default is `"automatic"`, which
  turns into a multiline area as soon as the object is tall enough).
  Applied to every display-only Register/SalesReport/Start input and every
  single-line Settings edit field; `"multiline": "no"` strips everything
  after the first carriage return as soon as the value is edited. Only the
  SalesReport `bodyText` stays `"yes"`.
- **After generating a PDF, open it with `OPEN URL` — and pass the system
  (HFS) path, not a POSIX one.** `OPEN URL` with a POSIX path silently does
  nothing when the filename contains non-ASCII characters (売上日報_….pdf
  opened nothing, no error); the same call with the HFS path
  (`Macintosh HD:Users:…:売上日報_….pdf`, exactly what
  `System folder(Desktop)+$name` returns) opens Preview. Measured on 21.2
  LTS 100695. Better success feedback than an `ALERT` quoting the path.
- **Keyboard/touch-first UI**: every button on the Register form carries
  `"focusable": false` — Tab cannot park on a button and Space cannot
  simulate a click (the schema notes a focusable object "is always
  tabable"). The cart list box is the only tab stop: `"enterable": true` +
  `"focusable": true` let Tab focus it and the arrow keys move the row
  selection with the native highlight, so 削除 (`LISTBOX GET CELL POSITION`)
  works without the mouse. Verified live: Tab + ↓ highlights row 1.
- **Fitted cart list box**: column widths (220+80+110 = 410) equal the list
  box width, and both scroll bars are `"hidden"` — the 10px slack of the
  previous 420px box was less than the ≈15px vertical scroll bar, so an
  unnecessary horizontal scroll bar appeared whenever the vertical one did.
  Deliberate exception to the "reserve ≈15px" rule: the window is
  fixed-size and scrolling stays available through the arrow keys and the
  mouse wheel even with hidden scroll bars. Note the documented caveat: a
  button that reassigns `Form.cart` (as `Reg_RefreshCartDisplay` does)
  resets the current position and drops the highlight.

## 8. GUI test notes

Synthetic clicks (CGEvent mouse events posted from `osascript -l
JavaScript`) drive the real app: Start → Register, menu buttons, cart,
checkout and both report buttons were exercised live. Notes:

- 4D form objects are **not exposed to accessibility**; System Events sees
  only window chrome. Post real mouse events.
- Clicks land on whatever window is topmost at the point — raise the target
  window first (click its title bar) or move overlapping windows away.
- `screencapture -l <windowid>` fails while the window is occluded; capture
  the full screen and crop instead.
- The deposit keypad flow could not be clicked in the final session because
  unrelated modal dialogs from other processes covered that screen area; the
  keypad logic itself is covered by `Test_All` (`Reg_AppendDigits` asserts)
  and the totals display logic was verified live (subtotal, pay-mode toggle,
  insufficient-deposit message, cart clear after checkout).

## 9. Verification summary

- `tool4d --startup-method=Test_All`: **PASS** (38 assertions, fresh data
  file, both PDFs written with content).
- `Compile project`: **0 errors** (arm64 + generic targets).
- GUI walkthrough with 4D 21.2: start screen renders (business day + staff),
  Register opens, menu buttons add to the cart (subtotal ¥500 → ¥1,550),
  checkout validation shows 預り金が足りないにゃ…, 預かり checkout writes the
  sale and clears the cart, and both PDF buttons produce content-bearing
  reports on the Desktop matching the recorded sale.
