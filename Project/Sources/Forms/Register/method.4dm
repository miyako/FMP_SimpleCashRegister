// Register form method — main POS screen.
var $event : Object
var $settings : 4D.Entity
var $tabs : Collection
var $i : Integer
var $staff : 4D.Entity

$event:=FORM Event

Case of
	: ($event.code=On Load)
		$settings:=ds.Settings.all().first()
		If ($settings=Null)
			SeedIfNeeded()
			$settings:=ds.Settings.all().first()
		End if

		// staff handoff from the Start screen: Form.staff = {entity}
		Form.staffEntity:=Null
		If (Value type(Form.staff)=Is object)
			If (Value type(Form.staff.entity)=Is object)
				Form.staffEntity:=Form.staff.entity
			End if
		End if
		If (Form.staffEntity#Null)
			Form.staffText:=Form.staffEntity.staffCode+"　"+Form.staffEntity.staffName
		Else
			Form.staffText:=""
		End if

		If ($settings#Null)
			Form.dateText:=Reg_FormatDateJP($settings.businessDay)
			// tab names: FileMaker stores them as a \x1d-separated list in one field
			$tabs:=Split string($settings.menuTabNames; Char(29))
		Else
			Form.dateText:=""
			$tabs:=New collection
		End if
		Form.tabNames:=$tabs
		For ($i; 1; 6)
			If ($i<=$tabs.length)
				OBJECT SET TITLE(*; "tab"+String($i); $tabs[$i-1])
				OBJECT SET VISIBLE(*; "tab"+String($i); True)
			Else
				OBJECT SET VISIBLE(*; "tab"+String($i); False)
			End if
		End for

		Form.currentTab:=1
		Form.cartLines:=New collection
		Form.cart:=New collection
		Form.menuSlots:=New collection
		Form.depositBuffer:=""
		Form.payMode:="cash"
		Form.payModeText:="現金"
		Form.catMessage:="今日も商売繁盛だにゃん！"
		Reg_RefreshMenuButtons()
		Reg_RefreshCartDisplay()
		Reg_RefreshTotals()

	: ($event.code=On Unload)
		// nothing to clean up: all state lives in Form
End case
