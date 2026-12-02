// 時間帯別集計PDF — export the hourly sales journal as a PDF on the Desktop.
If (FORM Event.code=On Clicked)
	var $settings : 4D.Entity
	var $path : Text
	var $ok : Boolean

	$settings:=ds.Settings.all().first()
	If ($settings=Null)
		Form.catMessage:="設定レコードが読めませんにゃ…"
		return
	End if
	$path:=Reg_ReportPath("時間帯別集計"; $settings.businessDay)
	// Try keeps a print-engine error from dying silently: report it in the cat message
	$ok:=Try(ExportHourlyJournalPDF($settings.businessDay; $path))
	If ($ok)
		Form.catMessage:="時間帯別集計を出力したにゃ: "+$path
		// open the report in the default PDF viewer (Preview on macOS);
		// OPEN URL expects the system (HFS) path — a POSIX path silently does nothing
		OPEN URL($path)
	Else
		Form.catMessage:="PDFの出力に失敗したにゃ… "+JSON Stringify(Last errors)
	End if
End if
