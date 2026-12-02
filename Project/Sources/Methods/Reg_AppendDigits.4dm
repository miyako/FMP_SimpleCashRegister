// Reg_AppendDigits — appends keypad digits to the deposit buffer, collapsing
// leading zeros and capping the length at 9 digits.
// The 9-digit cap is the overflow guard: 999,999,999 is exactly what the
// "###,###,##0" display format in Reg_FormatYen can render. A narrower
// format or a longer buffer would display <<<<<<< instead of the value.
#DECLARE($buffer : Text; $digits : Text) -> $newBuffer : Text

If ($digits="")
	$newBuffer:=$buffer
Else
	$newBuffer:=$buffer+$digits
	// strip leading zeros but keep a single zero
	While ((Length($newBuffer)>1) && ($newBuffer[[1]]="0"))
		$newBuffer:=Substring($newBuffer; 2)
	End while
	If (Length($newBuffer)>9)
		$newBuffer:=Substring($newBuffer; 1; 9)
	End if
End if
