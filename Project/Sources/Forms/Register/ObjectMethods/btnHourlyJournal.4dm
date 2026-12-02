// 時間帯別集計PDF — export the hourly sales journal as a PDF on the Desktop.
If (FORM Event.code=On Clicked)
	var $settings : 4D.Entity
	var $path : Text
	var $ok : Boolean

	$settings:=ds.Settings.all().first()
	If ($settings=Null)
		return
	End if
	$path:=Reg_ReportPath("時間帯別集計"; $settings.businessDay)
	$ok:=ExportHourlyJournalPDF($settings.businessDay; $path)
	If ($ok)
		Form.catMessage:="時間帯別集計を出力したにゃ: "+$path
		// open the report in the default PDF viewer (Preview on macOS)
		OPEN URL(Convert path system to POSIX($path))
	Else
		Form.catMessage:="PDFの出力に失敗したにゃ…"
	End if
End if
