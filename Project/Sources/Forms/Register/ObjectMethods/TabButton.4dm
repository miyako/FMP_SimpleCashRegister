// Shared by tab1..tab6: switch the selected menu genre tab.
var $event : Object
var $name : Text
var $slot : Integer

$event:=FORM Event
If ($event.code=On Clicked)
	$name:=$event.objectName
	$slot:=Num(Substring($name; 4))  // "tab3" → 3
	If (($slot>=1) && ($slot<=Form.tabNames.length))
		Form.currentTab:=$slot
		Reg_RefreshMenuButtons()
	End if
End if
