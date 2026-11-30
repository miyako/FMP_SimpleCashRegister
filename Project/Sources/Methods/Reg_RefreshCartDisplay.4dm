// Reg_RefreshCartDisplay — rebuilds the display collection bound to the cart
// list box from Form.cartLines (the source of truth).
// Reassigning a fresh collection guarantees the list box repaints; mutating
// the bound collection in place is not guaranteed to.
var $i : Integer
var $line : Object
var $display : Collection
var $row : Object

$display:=New collection
For ($i; 0; Form.cartLines.length-1)
	$line:=Form.cartLines[$i]
	$row:=New object("menuName"; $line.menuName; "qtyDisplay"; "*"+String($line.qty); "lineTotalDisplay"; Reg_FormatYen($line.unitPrice*$line.qty))
	$display.push($row)
End for
Form.cart:=$display
