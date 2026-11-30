// 設定 — open the Settings screen as a modal window; refresh the register
// afterwards because tab names and the business day may have changed.
var $event : Object
var $window : Integer
var $settings : 4D.Entity

$event:=FORM Event
If ($event.code=On Clicked)
	$window:=Open form window("Settings"; Movable form dialog box; Horizontally centered; Vertically centered)
	DIALOG("Settings")
	CLOSE WINDOW($window)

	$settings:=ds.Settings.all().first()
	If ($settings#Null)
		Form.dateText:=Reg_FormatDateJP($settings.businessDay)
		// reload tab names (they may have been edited)
		var $tabs : Collection
		var $i : Integer
		$tabs:=Split string($settings.menuTabNames; Char(29))
		Form.tabNames:=$tabs
		For ($i; 1; 6)
			If ($i<=$tabs.length)
				OBJECT SET TITLE(*; "tab"+String($i); $tabs[$i-1])
				OBJECT SET VISIBLE(*; "tab"+String($i); True)
			Else
				OBJECT SET VISIBLE(*; "tab"+String($i); False)
			End if
		End for
		If (Form.currentTab>$tabs.length)
			Form.currentTab:=1
		End if
		Reg_RefreshMenuButtons()
	End if
End if
