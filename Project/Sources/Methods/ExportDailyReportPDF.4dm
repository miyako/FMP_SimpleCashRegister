// ExportDailyReportPDF — 売上日報 (daily sales report) as a PDF.
// Uses the classic printing engine (SET PRINT OPTION destination = PDF file)
// with the SalesReport print form.
// NOTE: 4D Write Pro (WP New) crashes tool4d headless builds (SIGSEGV in
// WriteImportInternal), so Write Pro is not used for report generation.
#DECLARE($day : Date; $path : Text) -> $ok : Boolean

var $body : Text
var $menus : 4D.EntitySelection
var $menu : 4D.Entity
var $lines : 4D.EntitySelection
var $qtySum; $totalSum; $grandTotal; $grandQty; $i : Integer
var $data : Object

$grandTotal:=0
$grandQty:=0
$body:=""

$menus:=ds.Menus.all().orderBy("menuCode asc")
For ($i; 0; $menus.length-1)
	$menu:=$menus[$i]
	$lines:=ds.SaleLines.query("saleDate = :1 && menuID = :2"; $day; $menu.ID)
	If ($lines.length>0)
		$qtySum:=Int($lines.sum("qty"))
		$totalSum:=Int($lines.sum("lineTotal"))
		$grandTotal:=$grandTotal+$totalSum
		$grandQty:=$grandQty+$qtySum
		$body:=$body+Reg_Pad($menu.menuCode; 8; False)+Reg_Pad($menu.menuName; 24; False)+Reg_Pad(String($qtySum); 6; True)+Reg_Pad(Reg_FormatYen($totalSum); 12; True)+Char(Carriage return)+Char(Line feed)
	End if
End for
If ($body="")
	$body:="売上なし"+Char(Carriage return)+Char(Line feed)
End if
$body:=$body+Char(Carriage return)+Char(Line feed)+Reg_Pad("合計"; 38; False)+Reg_Pad(String($grandQty)+"点"; 6; True)+Reg_Pad(Reg_FormatYen($grandTotal); 12; True)

$data:=New object("titleText"; "売上日報"; "subText"; "営業日: "+Reg_FormatDateJP($day); "bodyText"; $body; "footerText"; "necoregi_fm（簡易レジスター 4D移植版）")

SET PRINT OPTION(Destination option; 3; $path)
OPEN PRINTING JOB
FORM LOAD("SalesReport"; $data)
PRINT FORM("SalesReport")
CLOSE PRINTING JOB

$ok:=Test path name($path)=Is a document
