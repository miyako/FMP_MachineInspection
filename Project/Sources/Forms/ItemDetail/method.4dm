// 点検項目 — form method

var $machines : cs.MachinesSelection
var $values : Collection
var $m : cs.MachinesEntity
var $i : Integer

Case of 
	: (FORM Event.code=On Load)
		$machines:=ds.Machines.all().orderBy("name asc")
		$values:=New collection()
		For each ($m; $machines)
			$values.push($m.name)
		End for each 
		Form.machineDrop:=New object("values"; $values; "index"; 0)
		If (Form.item.machine#Null)
			$i:=$values.indexOf(Form.item.machine.name)
			If ($i>=0)
				Form.machineDrop.index:=$i+1
			End if 
		End if 
End case 
