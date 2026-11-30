// 売上日報PDF — export the daily sales report as a PDF on the Desktop.
If (FORM Event.code=On Clicked)
	var $settings : 4D.Entity
	var $path : Text
	var $ok : Boolean

	$settings:=ds.Settings.all().first()
	If ($settings=Null)
		return
	End if
	$path:=Reg_ReportPath("売上日報"; $settings.businessDay)
	$ok:=ExportDailyReportPDF($settings.businessDay; $path)
	If ($ok)
		Form.catMessage:="売上日報を出力したにゃ: "+$path
		ALERT("売上日報を出力しました。\n"+$path)
	Else
		Form.catMessage:="PDFの出力に失敗したにゃ…"
	End if
End if
