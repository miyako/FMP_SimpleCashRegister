// ExportHourlyJournalPDF — 時間帯別集計ジャーナル (hourly sales journal) as a
// PDF via Write Pro. Buckets SaleLines of the given business day by hour.
#DECLARE($day : Date; $path : Text) -> $ok : Boolean

var $html; $rows : Text
var $lines : 4D.EntitySelection
var $line : 4D.Entity
var $hourTotals; $hourQtys : Collection
var $h; $i : Integer
var $grandTotal : Integer
var $doc : Object

$hourTotals:=New collection
$hourQtys:=New collection
For ($h; 0; 23)
	$hourTotals.push(0)
	$hourQtys.push(0)
End for

$lines:=ds.SaleLines.query("saleDate = :1"; $day)
For ($i; 0; $lines.length-1)
	$line:=$lines[$i]
	$h:=Hour of($line.saleTime)
	$hourTotals[$h]:=$hourTotals[$h]+$line.lineTotal
	$hourQtys[$h]:=$hourQtys[$h]+$line.qty
End for
$grandTotal:=Integer($lines.sum("lineTotal"))

$rows:=""
For ($h; 0; 23)
	If (($hourQtys[$h]>0) | ($hourTotals[$h]>0))
		$rows:=$rows+"<tr><td>"+String($h; "00")+":00</td><td style='text-align:right'>"+String($hourQtys[$h])+"</td><td style='text-align:right'>"+Reg_FormatYen($hourTotals[$h])+"</td></tr>"
	End if
End for
If ($rows="")
	$rows:="<tr><td colspan='3' style='text-align:center'>売上なし</td></tr>"
End if

$html:="<html><head><meta charset='utf-8'><style>body{font-family:'Hiragino Sans';}h1{font-size:20px;}table{border-collapse:collapse;width:60%;}th,td{border:1px solid #999;padding:4px 8px;}th{background:#EEE;}.total{font-size:16px;font-weight:bold;}</style></head><body>"
$html:=$html+"<h1>時間帯別集計ジャーナル</h1><p>営業日: "+Reg_FormatDateJP($day)+"</p>"
$html:=$html+"<table><tr><th>時間帯</th><th>点数</th><th>金額</th></tr>"+$rows+"</table>"
$html:=$html+"<p class='total'>合計　"+Reg_FormatYen($grandTotal)+"</p>"
$html:=$html+"<p style='font-size:11px;color:#888;'>necoregi_fm（簡易レジスター 4D移植版）</p></body></html>"

$doc:=WP New($html)
WP EXPORT DOCUMENT($doc; $path; wk pdf)
$ok:=Test path name($path)=Is a document
