// Reg_RefreshMenuButtons — fills the 9 menu button slots from the selected tab.
// Buttons carry no fixed titles: the tab names and item names come from the data.
var $i : Integer
var $menus : 4D.EntitySelection
var $menu : 4D.Entity
var $slots : Collection

$slots:=New collection
$menus:=ds.Menus.query("tabNo = :1 order by sortNo asc"; Form.currentTab)
For ($i; 0; $menus.length-1)
	$menu:=$menus[$i]
	$slots.push($menu)
	If ($i<9)
		// two-line title: name on the first line, price on the second — a single
		// line with a long name (オレンジジュース　¥180 ≈ 145px) overflows the
		// 136px button and renders an ellipsis
		OBJECT SET TITLE(*; "mb"+String($i+1); $menu.menuName+Char(Carriage return)+Reg_FormatYen($menu.unitPrice))
		OBJECT SET VISIBLE(*; "mb"+String($i+1); True)
	End if
End for
For ($i; $slots.length+1; 9)
	OBJECT SET VISIBLE(*; "mb"+String($i); False)
End for
Form.menuSlots:=$slots
