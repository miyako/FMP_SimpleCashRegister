// 会計 — check out: write one 取引管理明細 (SaleLines) row per cart line,
// then clear the cart. Mirrors the original: each line carries its own
// transaction date/time; there is no transaction header table.
var $event : Object
var $subtotal; $deposit; $change : Integer
var $i : Integer
var $line : Object
var $sale : 4D.Entity
var $status : Object
var $savedAll : Boolean
var $settings : 4D.Entity

$event:=FORM Event
If ($event.code=On Clicked)
	If (Form.cartLines.length=0)
		Form.catMessage:="カートは空だにゃ"
		return
	End if

	$settings:=ds.Settings.all().first()
	If ($settings=Null)
		Form.catMessage:="設定レコードが読めませんにゃ…"
		return
	End if

	$subtotal:=Reg_CartSubtotal(Form.cartLines)
	$deposit:=Num(Form.depositBuffer)
	If (Form.payMode="cash")
		If ($deposit<$subtotal)
			Form.catMessage:="預り金が足りないにゃ…"
			return
		End if
		$change:=$deposit-$subtotal
	Else
		$change:=0
	End if

	$savedAll:=True
	For ($i; 0; Form.cartLines.length-1)
		$line:=Form.cartLines[$i]
		$sale:=ds.SaleLines.new()
		// sales belong to the operating business day shown on the banner —
		// NOT Current date: the daily report queries saleDate = businessDay,
		// so calendar-dated sales never appear in it
		$sale.saleDate:=$settings.businessDay
		$sale.saleTime:=Current time
		$sale.menuID:=$line.menuID
		$sale.menuCode:=$line.menuCode
		$sale.menuName:=$line.menuName
		$sale.unitPrice:=$line.unitPrice
		$sale.qty:=$line.qty
		$sale.lineTotal:=$line.unitPrice*$line.qty
		$status:=$sale.save()
		If (Not($status.success))
			$savedAll:=False
		End if
	End for

	If ($savedAll)
		Form.cartLines:=New collection
		Form.depositBuffer:=""
		If (Form.payMode="cash")
			Form.catMessage:="おつり "+Reg_FormatYen($change)+" です。まことにゃんありがとう！"
		Else
			Form.catMessage:="預かりに記録したにゃ。まことにゃんありがとう！"
		End if
		Reg_RefreshCartDisplay()
		Reg_RefreshTotals()
	Else
		Form.catMessage:="売上の保存に失敗したにゃ…"
	End if
End if
