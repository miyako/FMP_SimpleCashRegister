// SeedIfNeeded — seeds the sample data when the data file is empty.
// Idempotent: does nothing when Settings already holds a row.
// Source of truth: fm/簡易レジスター.fmp12 dumped with tools/4dfmp12/fmp2json
// (text preserved verbatim, including the U+3000 ideographic spaces in staff names).
#DECLARE($params : Object)

var $settings : 4D.Entity

$settings:=ds.Settings.all().first()
If ($settings#Null)
	return
End if

SeedSampleData()
