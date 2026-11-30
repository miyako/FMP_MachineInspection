// machine filter dropdown

var $index : Integer

If (FORM Event.code=On Clicked)
	$index:=Form.machineDrop.index
	If ($index=1)
		Form.items:=ds.InspectionItems.all().orderBy("machine.name asc, sortOrder asc")
	Else 
		Form.items:=ds.InspectionItems.query("machine.name = :1"; Form.machineDrop.values[$index-1]).orderBy("sortOrder asc")
	End if 
End if 
