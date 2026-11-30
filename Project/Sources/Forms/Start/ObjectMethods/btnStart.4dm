// はじめるにゃ — open the Register screen, handing over the selected staff.
If (FORM Event.code=On Clicked)
	var $staff : 4D.Entity
	var $index : Integer
	var $params : Object

	$index:=-1
	If (Value type(Form.staffDrop)=Is object)
		$index:=Form.staffDrop.index
	End if
	If (($index>=0) && (Value type(Form.staffEntities)=Is object) && (Form.staffEntities.length>$index))
		$staff:=Form.staffEntities[$index]
	End if

	$params:=New object()
	If ($staff#Null)
		$params.staff:=New object("entity"; $staff)
	End if

	// the Register screen replaces this window (Accept standard action closes the start screen)
	var $window : Integer
	$window:=Open form window("Register"; Plain form window; Horizontally centered; Vertically centered)
	SET WINDOW TITLE("necoregi_fm"; $window)
	DIALOG("Register"; $params; *)
End if
