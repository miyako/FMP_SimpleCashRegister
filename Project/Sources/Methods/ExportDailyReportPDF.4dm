// ExportDailyReportPDF — 売上日報 (daily sales report) as a PDF via Write Pro.
// Aggregates SaleLines for the given business day per menu item.
#DECLARE($day : Date; $path : Text) -> $ok : Boolean

var $html; $rows; $rowHtml : Text
var $menus : 4D.EntitySelection
var $menu : 4D.Entity
var $lines : 4D.EntitySelection
var $qtySum; $totalSum; $grandTotal; $grandQty; $i : Integer
var $doc : Object

$grandTotal:=0
$grandQty:=0
$rows:=""

$menus:=ds.Menus.all().orderBy("menuCode asc")
For ($i; 0; $menus.length-1)
	$menu:=$menus[$i]
	$lines:=ds.SaleLines.query("saleDate = :1 && menuID = :2"; $day; $menu.ID)
	If ($lines.length>0)
		$qtySum:=Integer($lines.sum("qty"))
		$totalSum:=Integer($lines.sum("lineTotal"))
		$grandTotal:=$grandTotal+$totalSum
		$grandQty:=$grandQty+$qtySum
		$rowHtml:="<tr><td>"+$menu.menuCode+"</td><td>"+$menu.menuName+"</td><td style='text-align:right'>"+String($qtySum)+"</td><td style='text-align:right'>"+Reg_FormatYen($totalSum)+"</td></tr>"
		$rows:=$rows+$rowHtml
	End if
End for

$html:="<html><head><meta charset='utf-8'><style>body{font-family:'Hiragino Sans';}h1{font-size:20px;}table{border-collapse:collapse;width:100%;}th,td{border:1px solid #999;padding:4px 8px;}th{background:#EEE;}.total{font-size:16px;font-weight:bold;}</style></head><body>"
$html:=$html+"<h1>売上日報</h1><p>営業日: "+Reg_FormatDateJP($day)+"</p>"
$html:=$html+"<table><tr><th>コード</th><th>メニュー名</th><th>数量</th><th>金額</th></tr>"+$rows+"</table>"
$html:=$html+"<p class='total'>合計　"+String($grandQty)+"点　"+Reg_FormatYen($grandTotal)+"</p>"
$html:=$html+"<p style='font-size:11px;color:#888;'>necoregi_fm（簡易レジスター 4D移植版）</p></body></html>"

$doc:=WP New($html)
WP EXPORT DOCUMENT($doc; $path; wk pdf)
$ok:=Test path name($path)=Is a document
