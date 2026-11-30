// inspection list: double click opens the inspection detail

If (FORM Event.code=On Double Clicked)
	If (Form.selectedInspection#Null)
		OpenWindow("InspectionDetail"; String(Form.selectedInspection.title); New object("inspection"; Form.selectedInspection); True)
		Form.inspections:=ds.Inspections.all().orderBy("createdAt desc")
		Form.countText:=String(Form.inspections.length)+" 件"
	End if 
End if 
