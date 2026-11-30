// returns the form data object for dialog_screenshot_with_data captures
#DECLARE($formName : Text) : Object
Case of
	: ($formName="MachineDetail")
		return New object("machine"; ds.Machines.query("name = :1"; "ポンプA").first())
	: ($formName="ItemDetail")
		return New object("item"; ds.InspectionItems.query("machine.name = :1"; "ポンプA").first())
	: ($formName="InspectionDetail")
		return New object("inspection"; ds.Inspections.all().orderBy("createdAt desc").first())
End case
return {}
