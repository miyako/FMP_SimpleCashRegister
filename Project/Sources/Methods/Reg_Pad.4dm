// Reg_Pad — pads text to a display width (Japanese characters count as two
// columns), left- or right-aligned. Used to align the printed report columns.
#DECLARE($text : Text; $width : Integer; $alignRight : Boolean) -> $padded : Text

var $i : Integer
var $w : Integer
var $spaces : Text

$w:=0
For ($i; 1; Length($text))
	If (Character code($text[[$i]])>255)
		$w:=$w+2
	Else
		$w:=$w+1
	End if
End for

$spaces:=""
While (Length($spaces)<($width-$w))
	$spaces:=$spaces+" "
End while

If ($alignRight)
	$padded:=$spaces+$text
Else
	$padded:=$text+$spaces
End if
