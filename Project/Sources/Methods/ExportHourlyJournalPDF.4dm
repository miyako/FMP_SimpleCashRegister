// ExportHourlyJournalPDF — 時間帯別集計ジャーナル (hourly sales journal) as a
// PDF. Buckets SaleLines of the given business day by hour.
// Uses the classic printing engine with the SalesReport print form (Write Pro
// crashes tool4d headless builds — see docs/PORTING.md).
#DECLARE($day : Date; $path : Text) -> $ok : Boolean

var $body : Text
var $lines : 4D.EntitySelection
var $line : 4D.Entity
var $hourTotals; $hourQtys : Collection
var $h; $i : Integer
var $grandTotal : Integer
var $data : Object

$hourTotals:=New collection
$hourQtys:=New collection
For ($h; 0; 23)
	$hourTotals.push(0)
	$hourQtys.push(0)
End for

$lines:=ds.SaleLines.query("saleDate = :1"; $day)
For ($i; 0; $lines.length-1)
	$line:=$lines[$i]
	// a 4D time is seconds since midnight: hour = time \ 3600
	$h:=($line.saleTime\3600)
	$hourTotals[$h]:=$hourTotals[$h]+$line.lineTotal
	$hourQtys[$h]:=$hourQtys[$h]+$line.qty
End for
$grandTotal:=Int($lines.sum("lineTotal"))

$body:=""
For ($h; 0; 23)
	If (($hourQtys[$h]>0) | ($hourTotals[$h]>0))
		$body:=$body+Reg_Pad(String($h; "00")+":00"; 12; False)+Reg_Pad(String($hourQtys[$h]); 6; True)+Reg_Pad(Reg_FormatYen($hourTotals[$h]); 12; True)+Char(Carriage return)+Char(Line feed)
	End if
End for
If ($body="")
	$body:="売上なし"+Char(Carriage return)+Char(Line feed)
End if
$body:=$body+Char(Carriage return)+Char(Line feed)+Reg_Pad("合計"; 18; False)+Reg_Pad(Reg_FormatYen($grandTotal); 12; True)

$data:=New object("titleText"; "時間帯別集計ジャーナル"; "subText"; "営業日: "+Reg_FormatDateJP($day); "bodyText"; $body; "footerText"; "necoregi_fm（簡易レジスター 4D移植版）")

SET PRINT OPTION(Destination option; 3; $path)
OPEN PRINTING JOB
FORM LOAD("SalesReport"; $data)
PRINT FORM("SalesReport")
CLOSE PRINTING JOB

$ok:=Test path name($path)=Is a document
