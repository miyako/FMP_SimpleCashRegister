// 更新 — apply the edit row to the selected Menus record.
If (FORM Event.code=On Clicked)
	var $menu : 4D.Entity
	var $status : Object

	$menu:=Form.selectedMenu
	If ($menu=Null)
		ALERT("一覧でメニューを選択してください。")
		return
	End if
	$menu.menuCode:=Form.editMenuCode
	$menu.menuName:=Form.editMenuName
	$menu.unitPrice:=Num(Form.editUnitPrice)
	$menu.tabNo:=Num(Form.editTabNo)
	$menu.sortNo:=Num(Form.editSortNo)
	$status:=$menu.save()
	If ($status.success)
		Form.menus:=ds.Menus.all().orderBy("menuCode asc")
	Else
		ALERT("保存に失敗しました。")
	End if
End if
