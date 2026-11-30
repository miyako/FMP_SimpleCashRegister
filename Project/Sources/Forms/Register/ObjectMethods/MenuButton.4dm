// Shared by mb1..mb9: add the slot's menu item to the cart (or +1 qty).
var $event : Object
var $name : Text
var $slot : Integer
var $menu : 4D.Entity
var $i : Integer
var $line : Object
var $found : Boolean

$event:=FORM Event
If ($event.code=On Clicked)
	$name:=$event.objectName
	$slot:=Num(Substring($name; 3))  // "mb7" → 7
	If (($slot>=1) && ($slot<=Form.menuSlots.length))
		$menu:=Form.menuSlots[$slot-1]
		$found:=False
		For ($i; 0; Form.cartLines.length-1)
			$line:=Form.cartLines[$i]
			If ($line.menuID=$menu.ID)
				$line.qty:=$line.qty+1
				$found:=True
			End if
		End for
		If (Not($found))
			Form.cartLines.push(New object("menuID"; $menu.ID; "menuCode"; $menu.menuCode; "menuName"; $menu.menuName; "unitPrice"; $menu.unitPrice; "qty"; 1))
		End if
		Reg_RefreshCartDisplay()
		Reg_RefreshTotals()
	End if
End if
