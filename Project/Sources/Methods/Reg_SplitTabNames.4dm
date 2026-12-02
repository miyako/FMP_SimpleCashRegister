// Reg_SplitTabNames — splits the stored menuTabNames value into a collection.
// FileMaker stores the tab list as a \x1D (group separator) delimited string.
// NOTE (measured on 21.2 LTS 100695): Split string, Replace string and
// Position all mishandle Char(29) — Split string returns the whole string as
// one element, Replace string deletes the separator instead of substituting,
// and Position reports a wrong offset. Only per-character scanning via
// Character code is reliable, so this helper scans explicitly. The bug made
// tab1 render the joined list ("定食麺類丼物ドリン・・・") and left tabs
// 2-6 empty.
#DECLARE($stored : Text) -> $names : Collection

var $i : Integer
var $cur : Text

$names:=New collection
If ($stored="")
	return
End if
$cur:=""
For ($i; 1; Length($stored))
	If (Character code($stored[[$i]])=29)
		$names.push($cur)
		$cur:=""
	Else
		$cur:=$cur+$stored[[$i]]
	End if
End for
$names.push($cur)
