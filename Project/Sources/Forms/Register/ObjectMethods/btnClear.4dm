// 取消 — clear the cart and the deposit entry.
If (FORM Event.code=On Clicked)
	Form.cartLines:=New collection
	Form.depositBuffer:=""
	Form.catMessage:="今日も商売繁盛だにゃん！"
	Reg_RefreshCartDisplay()
	Reg_RefreshTotals()
End if
