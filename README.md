# 簡易レジスター (Simple Cash Register) — 4D port

A 4D port of the Claris FileMaker sample app
[簡易レジスター](https://content.claris.com/jpapps/0135)
("Simple Cash Register"), built and tested with **4D 21.2 LTS** on macOS.

The original FileMaker file was surveyed with
[fmptools](https://github.com/miyako/fmptools) (schema + records dumped to
JSON); the schema, sample data and workflows were then re-implemented natively
in 4D (ORDA + project forms). Porting notes and every 4D-specific gotcha
encountered on the way are documented in [docs/PORTING.md](docs/PORTING.md).

## Running

Open `Project/FMP_SimpleCashRegister.4DProject` with 4D 21.2 LTS. The data
file is created and seeded automatically on first start (13 menu items,
3 staff members, business day = today).

## Features

- **Start** — business day + staff selection, opens the register.
- **Register** — menu tabs (定食 / 麺類 / 丼物 / ドリンク / デザート / その他),
  menu buttons, cart list box with +/−/削除, numeric keypad for the deposit,
  cash (現金) and on-account (預かり) payment, change calculation, checkout.
- **Settings** — menu items, staff members, business day and tab names.
- **Reports** — 売上日報 (daily sales report) and 時間帯別集計ジャーナル
  (hourly sales journal) as PDF files on the Desktop, printed through 4D's
  classic print engine.

## Screenshots

| Start | Register |
|---|---|
| ![Start](docs/previews/Start.png) | ![Register](docs/previews/Register.png) |

Settings pages: [1 メニュー](docs/previews/Settings-p1.png),
[2 スタッフ](docs/previews/Settings-p2.png),
[3 営業日](docs/previews/Settings-p3.png).

## Headless acceptance test

```sh
/Applications/4D\ 21.2\ LTS\ \(100695\)/tool4d.app/Contents/MacOS/tool4d \
  --project "$PWD/Project/FMP_SimpleCashRegister.4DProject" \
  --data "$PWD/Project/Data/data.4DD" \
  --create-data --skip-onstartup --startup-method=Test_All
```

`Test_All` seeds a fresh data file, asserts the seed contents, exercises the
helper methods, writes a sale line and exports both PDFs (38 assertions).
Gate on the `PASS Test_All` stdout marker — a failed `ASSERT` still exits 0
on this build. A whole-project compile check (`Compile project`) is clean.
