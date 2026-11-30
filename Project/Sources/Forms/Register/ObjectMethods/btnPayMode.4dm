// 現/預 — toggle the payment mode between 現金 (cash) and 預かり (on-account).
If (FORM Event.code=On Clicked)
	If (Form.payMode="cash")
		Form.payMode:="tab"
	Else
		Form.payMode:="cash"
	End if
	Reg_RefreshTotals()
End if
