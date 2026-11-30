// Reg_RefreshTotals — updates the 小計 / 預り金 / おつり displays.
// 現/預 (payMode "cash"/"tab"): with 現金 (cash) the change is deposit − subtotal;
// with 預かり (on-account) no change is computed.
var $subtotal : Integer
var $deposit : Integer

$subtotal:=Reg_CartSubtotal(Form.cartLines)
Form.subtotalText:=Reg_FormatYen($subtotal)

If (Form.payMode="cash")
	Form.payModeText:="現金"
Else
	Form.payModeText:="預かり"
End if

$deposit:=Num(Form.depositBuffer)
If (Form.depositBuffer="")
	Form.depositText:=""
	Form.changeText:=""
Else
	Form.depositText:=Reg_FormatYen($deposit)
	If (Form.payMode="cash")
		Form.changeText:=Reg_FormatYen($deposit-$subtotal)
	Else
		Form.changeText:="—"
	End if
End if
