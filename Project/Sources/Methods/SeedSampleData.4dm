// SeedSampleData — rebuilds the sample data of the FileMaker original (app0135).
// Verbatim from the fmp2json dump (Resources/seed.json); field mapping in docs/PORTING.md.
//
// Porting decision (docs/PORTING.md): the original ships 営業日 (business day)
// = 2024/06/11 and an empty sales table. The register opens on the stored
// business day, so a literal seed would open the demo in the past; we seed
// businessDay = Current date instead. Sales stay empty, as shipped.
#DECLARE($params : Object)

var $seed : Object
var $status : Object
var $i : Integer

$seed:=JSON Parse(File("/RESOURCES/seed.json").getText())

var $settings : 4D.Entity
$settings:=ds.Settings.new()
$settings.systemName:=$seed.settings.systemName
$settings.systemVersion:=$seed.settings.systemVersion
$settings.menuTabNames:=$seed.settings.menuTabNames
$settings.businessDay:=Current date
$status:=$settings.save()
If (Not($status.success))
	ASSERT(False; "seed: could not save Settings")
End if

var $menu : 4D.Entity
var $staff : 4D.Entity
For ($i; 0; $seed.menus.length-1)
	$menu:=ds.Menus.new()
	$menu.menuCode:=$seed.menus[$i].menuCode
	$menu.menuName:=$seed.menus[$i].menuName
	$menu.unitPrice:=$seed.menus[$i].unitPrice
	$menu.tabNo:=$seed.menus[$i].tabNo
	$menu.sortNo:=$seed.menus[$i].sortNo
	$status:=$menu.save()
	If (Not($status.success))
		ASSERT(False; "seed: could not save menu "+String($i))
	End if
End for

For ($i; 0; $seed.staffs.length-1)
	$staff:=ds.Staffs.new()
	$staff.staffCode:=$seed.staffs[$i].staffCode
	$staff.staffName:=$seed.staffs[$i].staffName
	$status:=$staff.save()
	If (Not($status.success))
		ASSERT(False; "seed: could not save staff "+String($i))
	End if
End for
