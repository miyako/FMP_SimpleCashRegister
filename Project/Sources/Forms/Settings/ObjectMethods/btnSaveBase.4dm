// 保存 — store the business day and the menu tab names in Settings.
// The edited text (one tab name per line) is stored as a \x1d-separated list,
// the shape the original FileMaker solution used for a value list.
If (FORM Event.code=On Clicked)
	var $settings : 4D.Entity
	var $status : Object
	var $text : Text
	var $names : Collection
	var $i : Integer

	$settings:=ds.Settings.all().first()
	If ($settings=Null)
		ALERT("設定レコードがありません。")
		return
	End if

	$names:=Split string(Form.menuTabNamesEdit; Char(Carriage return))
	$text:=""
	For ($i; 0; $names.length-1)
		If ($names[$i]#"")
			If ($text#"")
				$text:=$text+Char(29)
			End if
			$text:=$text+$names[$i]
		End if
	End for
	If ($text="")
		ALERT("タブ名を1行以上入力してください。")
		return
	End if

	$settings.businessDay:=Form.businessDayEdit
	$settings.menuTabNames:=$text
	$status:=$settings.save()
	If ($status.success)
		ALERT("保存しました。")
	Else
		ALERT("保存に失敗しました。")
	End if
End if
