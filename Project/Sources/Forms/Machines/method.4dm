// 機械一覧 — form method

var $search : Text

Case of 
	: (FORM Event.code=On Load)
		Form.machines:=ds.Machines.all().orderBy("name asc")
		Form.searchText:=""
		Form.selectedMachine:=Null
		Form.countText:=String(Form.machines.length)+" 台"
End case 
