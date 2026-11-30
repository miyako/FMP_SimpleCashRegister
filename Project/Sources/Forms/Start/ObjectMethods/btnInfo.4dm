// i Info — shows the app version and the current business day.
If (FORM Event.code=On Clicked)
	var $settings : 4D.Entity
	var $msg : Text

	$settings:=ds.Settings.all().first()
	$msg:="necoregi_fm 4D port\n"
	If ($settings#Null)
		$msg:=$msg+"system: "+$settings.systemName+" "+$settings.systemVersion+"\n"
		$msg:=$msg+"営業日: "+String($settings.businessDay)
	End if
	ALERT($msg)
End if
