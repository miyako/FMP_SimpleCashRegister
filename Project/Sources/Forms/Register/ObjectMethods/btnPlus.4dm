// + — increment the quantity of the selected cart line.
var $event : Object
var $col; $row : Integer
var $line : Object

$event:=FORM Event
If ($event.code=On Clicked)
	LISTBOX GET CELL POSITION(*; "cartListBox"; $col; $row)
	If (($row>=1) && ($row<=Form.cartLines.length))
		$line:=Form.cartLines[$row-1]
		$line.qty:=$line.qty+1
		Reg_RefreshCartDisplay()
		Reg_RefreshTotals()
	End if
End if
