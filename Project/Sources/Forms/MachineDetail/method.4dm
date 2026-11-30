// 機械詳細 — form method

Case of 
	: (FORM Event.code=On Load)
		Form.items:=Form.machine.inspectionItems.orderBy("sortOrder asc")
		Form.selectedMachine:=Null
		Form.selectedItem:=Null
End case 
