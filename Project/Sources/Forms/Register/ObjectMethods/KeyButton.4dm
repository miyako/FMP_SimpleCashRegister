// Shared by key0..key9, key00, keyBS: edit the 預り金 (deposit) buffer.
var $event : Object
var $name : Text

$event:=FORM Event
If ($event.code=On Clicked)
	$name:=$event.objectName
	Case of
		: ($name="keyBS")
			If (Length(Form.depositBuffer)>0)
				Form.depositBuffer:=Substring(Form.depositBuffer; 1; Length(Form.depositBuffer)-1)
			End if
		: ($name="key00")
			Form.depositBuffer:=Reg_AppendDigits(Form.depositBuffer; "00")
		Else
			// key0..key9: the digit is the last character of the object name
			Form.depositBuffer:=Reg_AppendDigits(Form.depositBuffer; Substring($name; Length($name); 1))
	End case
	Reg_RefreshTotals()
End if
