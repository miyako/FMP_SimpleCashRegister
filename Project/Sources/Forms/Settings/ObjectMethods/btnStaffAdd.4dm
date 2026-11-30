// 追加 — create a new Staffs record from the edit row.
If (FORM Event.code=On Clicked)
	var $staff : 4D.Entity
	var $status : Object

	If ((Form.editStaffCode="") | (Form.editStaffName=""))
		ALERT("スタッフIDと名前を入力してください。")
		return
	End if
	$staff:=ds.Staffs.new()
	$staff.staffCode:=Form.editStaffCode
	$staff.staffName:=Form.editStaffName
	$status:=$staff.save()
	If ($status.success)
		Form.staffs:=ds.Staffs.all().orderBy("staffCode asc")
	Else
		ALERT("保存に失敗しました。")
	End if
End if
