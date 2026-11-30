// 点検開始 — build one result entity per item of the selected machine

var $machine : cs.MachinesEntity
var $item : cs.InspectionItemsEntity
var $result : cs.InspectionResultsEntity

If (Form.machineDrop.index<1)
	ALERT("機械を選択してください。")
	return 
End if 
If (Form.inspector="")
	ALERT("点検者を入力してください。")
	return 
End if 
$machine:=ds.Machines.query("name = :1"; Form.machineDrop.values[Form.machineDrop.index-1]).first()
Form.results:=ds.InspectionResults.newSelection()
For each ($item; $machine.inspectionItems.orderBy("sortOrder asc"))
	$result:=ds.InspectionResults.new()
	$result.id:=Generate UUID
	$result.itemID:=$item.getKey()
	$result.itemName:=$item.name
	$result.result:=""
	Form.results.add($result)
End for each 
If (Form.results.length=0)
	ALERT("この機械には点検項目がありません。")
	return 
End if 
Form.started:=True
Form.index:=1
OBJECT SET VISIBLE(*; "itemName"; True)
OBJECT SET VISIBLE(*; "itemDescription"; True)
OBJECT SET VISIBLE(*; "itemPhoto"; True)
OBJECT SET VISIBLE(*; "btnOK"; True)
OBJECT SET VISIBLE(*; "btnNG"; True)
OBJECT SET VISIBLE(*; "progressText"; True)
OBJECT SET VISIBLE(*; "lblMemo"; True)
OBJECT SET VISIBLE(*; "inpMemo"; True)
OBJECT SET VISIBLE(*; "lblPhoto"; True)
OBJECT SET VISIBLE(*; "inpPhoto"; True)
OBJECT SET VISIBLE(*; "btnPrev"; True)
OBJECT SET VISIBLE(*; "btnNext"; True)
OBJECT SET VISIBLE(*; "btnFinish"; True)
OBJECT SET VISIBLE(*; "btnCancel"; True)
OBJECT SET ENABLED(*; "machineDrop"; False)
OBJECT SET ENABLED(*; "btnStart"; False)
InspectionRun_show()
