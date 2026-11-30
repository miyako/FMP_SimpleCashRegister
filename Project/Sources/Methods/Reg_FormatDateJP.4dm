// Reg_FormatDateJP — formats a date as "2024/01/25（木）", the style of the
// original FileMaker screens.
#DECLARE($day : Date) -> $text : Text

ARRAY TEXT($names; 7)
$names{1}:="日"
$names{2}:="月"
$names{3}:="火"
$names{4}:="水"
$names{5}:="木"
$names{6}:="金"
$names{7}:="土"

var $y; $m; $d; $w : Text

$y:=String(Year of($day); "0000")
$m:=String(Month of($day); "00")
$d:=String(Day of($day); "00")
$w:=$names{1+Day of Week($day)}
$text:=$y+"/"+$m+"/"+$d+"（"+$w+"）"
