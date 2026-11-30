// About — form method

Case of 
	: (FORM Event.code=On Load)
		var $setting : cs.AppSettingsEntity
		$setting:=ds.AppSettings.all().first()
		If ($setting#Null)
			Form.companyName:=$setting.companyName
		Else 
			Form.companyName:=""
		End if 
End case 
