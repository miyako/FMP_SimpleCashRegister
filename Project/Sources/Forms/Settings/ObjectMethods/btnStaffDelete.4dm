// 削除 — delete the selected Staffs record.
If (FORM Event.code=On Clicked)
	var $staff : 4D.Entity
	var $status : Object

	$staff:=Form.selectedStaff
	If ($staff=Null)
		ALERT("一覧でスタッフを選択してください。")
		return
	End if
	CONFIRM("削除しますか？"; $staff.staffName)
	If (OK=1)
		$status:=$staff.drop()
		If ($status.success)
			Form.staffs:=ds.Staffs.all().orderBy("staffCode asc")
			Form.selectedStaff:=Null
		Else
			ALERT("削除に失敗しました。")
		End if
	End if
End if
