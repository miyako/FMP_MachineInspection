// 点検項目一覧 — form method

var $drop : cs.MachinesSelection
var $values : Collection
var $m : cs.MachinesEntity

Case of 
	: (FORM Event.code=On Load)
		Form.selectedItem:=Null
		// machine filter: すべての機械 + one entry per machine
		$drop:=ds.Machines.all().orderBy("name asc")
		$values:=New collection("すべての機械")
		For each ($m; $drop)
			$values.push($m.name)
		End for each 
		Form.machineDrop:=New object("values"; $values; "index"; 1)
		Form.items:=ds.InspectionItems.all().orderBy("machine.name asc, sortOrder asc")
End case 
