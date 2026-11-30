// Reg_FormatDateJP — formats a date as "2024/01/25（木）", the style of the
// original FileMaker screens.
// 4D has no day-of-week command, so it is computed from a known Monday
// (2000-01-03): offset 0=月 … 6=日.
#DECLARE($day : Date) -> $text : Text

ARRAY TEXT($names; 7)
$names{1}:="月"
$names{2}:="火"
$names{3}:="水"
$names{4}:="木"
$names{5}:="金"
$names{6}:="土"
$names{7}:="日"

var $y; $m; $d; $w : Text
var $offset : Integer

$y:=String(Year of($day); "0000")
$m:=String(Month of($day); "00")
$d:=String(Day of($day); "00")
$offset:=(($day-!2000-01-03!)%7)
$w:=$names{1+$offset}
$text:=$y+"/"+$m+"/"+$d+"（"+$w+"）"
