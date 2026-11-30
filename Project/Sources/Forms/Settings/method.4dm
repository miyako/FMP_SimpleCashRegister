// Settings form method.
var $event : Object
var $settings : 4D.Entity
var $menu : 4D.Entity
var $staff : 4D.Entity
var $names : Collection
var $i : Integer
var $text : Text
var $col; $row : Integer

$event:=FORM Event

Case of
	: ($event.code=On Load)
		$settings:=ds.Settings.all().first()
		Form.menus:=ds.Menus.all().orderBy("menuCode asc")
		Form.staffs:=ds.Staffs.all().orderBy("staffCode asc")
		Form.selectedMenu:=Null
		Form.selectedStaff:=Null
		If ($settings#Null)
			Form.businessDayEdit:=$settings.businessDay
			// \x1d-separated list → one name per line for editing
			$names:=Split string($settings.menuTabNames; Char(29))
			$text:=""
			For ($i; 0; $names.length-1)
				If ($i>0)
					$text:=$text+Char(Carriage return)
				End if
				$text:=$text+$names[$i]
			End for
			Form.menuTabNamesEdit:=$text
		End if

	: ($event.code=On Selection Change)
		If ($event.objectName="menusList")
			LISTBOX GET CELL POSITION(*; "menusList"; $col; $row)
			If (($row>=1) && ($row<=Form.menus.length))
				$menu:=Form.menus[$row-1]
				Form.selectedMenu:=$menu
				Form.editMenuCode:=$menu.menuCode
				Form.editMenuName:=$menu.menuName
				Form.editUnitPrice:=$menu.unitPrice
				Form.editTabNo:=$menu.tabNo
				Form.editSortNo:=$menu.sortNo
			End if
		End if
		If ($event.objectName="staffsList")
			LISTBOX GET CELL POSITION(*; "staffsList"; $col; $row)
			If (($row>=1) && ($row<=Form.staffs.length))
				$staff:=Form.staffs[$row-1]
				Form.selectedStaff:=$staff
				Form.editStaffCode:=$staff.staffCode
				Form.editStaffName:=$staff.staffName
			End if
		End if
End case
