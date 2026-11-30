// Reg_AppendDigits — appends keypad digits to the deposit buffer, collapsing
// leading zeros and capping the length at 9 digits.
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
