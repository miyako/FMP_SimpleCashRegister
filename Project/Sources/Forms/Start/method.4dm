// Form method of the Start screen.
// On Load: show the stored business day and build the staff drop-down.
var $event : Object
var $settings : 4D.Entity
var $staffs : 4D.EntitySelection
var $values : Collection
var $i : Integer

$event:=FORM Event

Case of
	: ($event.code=On Load)
		$settings:=ds.Settings.all().first()
		If ($settings=Null)
			SeedIfNeeded()
			$settings:=ds.Settings.all().first()
		End if
		If ($settings#Null)
			Form.businessDayText:=String($settings.businessDay; System date long)
		End if

		// object-based drop-down: {values (0-based), index, currentValue}
		$values:=New collection
		$staffs:=ds.Staffs.all().orderBy("staffCode asc")
		Form.staffEntities:=$staffs
		For ($i; 0; $staffs.length-1)
			$values.push($staffs[$i].staffCode+"　"+$staffs[$i].staffName)
		End for
		Form.staffDrop:=New object("values"; $values; "index"; 0; "currentValue"; "")
		If ($values.length>0)
			Form.staffDrop.currentValue:=$values[0]
		End if
End case
