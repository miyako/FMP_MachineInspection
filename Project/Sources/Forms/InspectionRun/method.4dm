// 点検を実施 — form method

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
		If (Form.machine#Null)
			$i:=$values.indexOf(Form.machine.name)
			If ($i>=0)
				Form.machineDrop.index:=$i+1
			End if 
		End if 
		Form.title:=""
		Form.inspector:=""
		Form.started:=False
		Form.currentItem:=Null
		Form.progressText:=""
		// the run area stays hidden until 点検開始
		OBJECT SET VISIBLE(*; "itemName"; False)
		OBJECT SET VISIBLE(*; "itemDescription"; False)
		OBJECT SET VISIBLE(*; "itemPhoto"; False)
		OBJECT SET VISIBLE(*; "btnOK"; False)
		OBJECT SET VISIBLE(*; "btnNG"; False)
		OBJECT SET VISIBLE(*; "progressText"; False)
		OBJECT SET VISIBLE(*; "lblMemo"; False)
		OBJECT SET VISIBLE(*; "inpMemo"; False)
		OBJECT SET VISIBLE(*; "lblPhoto"; False)
		OBJECT SET VISIBLE(*; "inpPhoto"; False)
		OBJECT SET VISIBLE(*; "btnPrev"; False)
		OBJECT SET VISIBLE(*; "btnNext"; False)
		OBJECT SET VISIBLE(*; "btnFinish"; False)
		OBJECT SET VISIBLE(*; "btnCancel"; False)
End case 
