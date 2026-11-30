// 追加 — create a new Menus record from the edit row.
If (FORM Event.code=On Clicked)
	var $menu : 4D.Entity
	var $status : Object

	If ((Form.editMenuCode="") | (Form.editMenuName=""))
		ALERT("コードとメニュー名を入力してください。")
		return
	End if
	$menu:=ds.Menus.new()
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
