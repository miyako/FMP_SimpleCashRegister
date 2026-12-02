// Test_All — headless acceptance test.
// Run: tool4d --project=... --skip-onstartup --startup-method=Test_All
// Gates on the "PASS Test_All" stdout marker; the exit code proves nothing
// (a failed ASSERT still exits 0 on 21.2 LTS).

var $settings : 4D.Entity
var $menus : 4D.EntitySelection
var $staffs : 4D.EntitySelection
var $sales : 4D.EntitySelection
var $menu : 4D.Entity
var $lines : Collection
var $day : Date
var $path : Text
var $ok : Boolean
var $sale : 4D.Entity
var $status : Object

// ---- seed ----
SeedIfNeeded()
$settings:=ds.Settings.all().first()
ASSERT($settings#Null; "settings seeded")
ASSERT($settings.systemName="necoregi_fm"; "systemName")
ASSERT($settings.menuTabNames=("定食"+Char(29)+"麺類"+Char(29)+"丼物"+Char(29)+"ドリンク"+Char(29)+"デザート"+Char(29)+"その他"); "menuTabNames verbatim")
// Split string does not split on Char(29) — the helper must work around it
ASSERT(Reg_SplitTabNames($settings.menuTabNames).length=6; "Reg_SplitTabNames yields 6 names")
ASSERT(Reg_SplitTabNames($settings.menuTabNames)[3]="ドリンク"; "tab4 name via helper")

$menus:=ds.Menus.all()
ASSERT($menus.length=13; "13 menu records")
$menu:=$menus.query("menuCode = :1"; "0001").first()
ASSERT($menu#Null; "menu 0001 exists")
ASSERT($menu.menuName="日替わり定食A"; "menu 0001 name verbatim")
ASSERT($menu.unitPrice=500; "menu 0001 price")
ASSERT($menu.tabNo=1; "menu 0001 tab")

$staffs:=ds.Staffs.all()
ASSERT($staffs.length=3; "3 staff records")
ASSERT($staffs[0].staffCode="001"; "staff 001 code")
ASSERT($staffs[0].staffName="芥川　寅之介"; "staff 001 name verbatim (ideographic space)")

$sales:=ds.SaleLines.all()
ASSERT($sales.length=0; "SaleLines starts empty")

// ---- helpers ----
ASSERT(Reg_FormatYen(1590)="¥1,590"; "yen format")
ASSERT(Reg_FormatDateJP(!2024-01-25!)="2024/01/25（木）"; "date format")
$lines:=New collection(New object("unitPrice"; 500; "qty"; 2); New object("unitPrice"; 300; "qty"; 1))
ASSERT(Reg_CartSubtotal($lines)=1300; "cart subtotal")
ASSERT(Reg_AppendDigits(""; "007")="7"; "digit buffer collapses zeros")
ASSERT(Reg_AppendDigits("12"; "3")="123"; "digit buffer appends")

// ---- checkout path: write one SaleLines row, then both PDF exports ----
$day:=Current date
$sale:=ds.SaleLines.new()
$sale.saleDate:=$day
$sale.saleTime:=Current time
$sale.menuID:=$menu.ID
$sale.menuCode:=$menu.menuCode
$sale.menuName:=$menu.menuName
$sale.unitPrice:=$menu.unitPrice
$sale.qty:=2
$sale.lineTotal:=$menu.unitPrice*2
$status:=$sale.save()
ASSERT($status.success; "sale line saved")

$path:=Folder(fk database folder).file("売上日報_test.pdf").platformPath
$ok:=ExportDailyReportPDF($day; $path)
ASSERT($ok; "daily report PDF written")
ASSERT(Test path name($path)=Is a document; "daily report PDF exists")
ASSERT(Get document size($path)>0; "daily report PDF has content")
DELETE DOCUMENT($path)

$path:=Folder(fk database folder).file("時間帯別集計_test.pdf").platformPath
$ok:=ExportHourlyJournalPDF($day; $path)
ASSERT($ok; "hourly journal PDF written")
ASSERT(Test path name($path)=Is a document; "hourly journal PDF exists")
ASSERT(Get document size($path)>0; "hourly journal PDF has content")
DELETE DOCUMENT($path)

$sales:=ds.SaleLines.all()
ASSERT($sales.length=1; "one sale line recorded")

LOG EVENT(Into system standard outputs; "PASS Test_All")
QUIT 4D
