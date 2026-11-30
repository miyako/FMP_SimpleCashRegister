// 削除 — delete the selected Menus record.
If (FORM Event.code=On Clicked)
	var $menu : 4D.Entity
	var $status : Object

	$menu:=Form.selectedMenu
	If ($menu=Null)
		ALERT("一覧でメニューを選択してください。")
		return
	End if
	CONFIRM("削除しますか？"; $menu.menuName)
	If (OK=1)
		$status:=$menu.drop()
		If ($status.success)
			Form.menus:=ds.Menus.all().orderBy("menuCode asc")
			Form.selectedMenu:=Null
		Else
			ALERT("削除に失敗しました。")
		End if
	End if
End if
