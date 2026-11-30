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

$status:=ds.Settings.save(New object("systemName"; $seed.settings.systemName; "systemVersion"; $seed.settings.systemVersion; "menuTabNames"; $seed.settings.menuTabNames; "businessDay"; Current date))
If Not($status.success)
	ASSERT(False; "seed: could not save Settings")
End if

For ($i; 0; $seed.menus.length-1)
	ds.Menus.save($seed.menus[$i])
End for

For ($i; 0; $seed.staffs.length-1)
	ds.Staffs.save($seed.staffs[$i])
End for
