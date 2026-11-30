// 点検履歴一覧 — form method

Case of 
	: (FORM Event.code=On Load)
		Form.inspections:=ds.Inspections.all().orderBy("createdAt desc")
		Form.selectedInspection:=Null
		Form.countText:=String(Form.inspections.length)+" 件"
End case 
