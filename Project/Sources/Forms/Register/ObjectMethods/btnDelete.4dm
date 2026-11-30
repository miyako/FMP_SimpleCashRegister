// 削除 — remove the selected cart line.
var $event : Object
var $col; $row : Integer

$event:=FORM Event
If ($event.code=On Clicked)
	LISTBOX GET CELL POSITION(*; "cartListBox"; $col; $row)
	If (($row>=1) && ($row<=Form.cartLines.length))
		Form.cartLines.remove($row-1)
		Reg_RefreshCartDisplay()
		Reg_RefreshTotals()
	End if
End if
