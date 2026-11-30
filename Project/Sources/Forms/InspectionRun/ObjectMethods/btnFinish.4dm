// 完了 — save the inspection and its results

var $inspection : cs.InspectionsEntity
var $result : cs.InspectionResultsEntity
var $machine : cs.MachinesEntity
var $status : Object
var $ok; $ng : Integer

If (Not(Form.started))
	return 
End if 
$ok:=0
$ng:=0
For each ($result; Form.results)
	Case of 
		: ($result.result="OK")
			$ok:=$ok+1
		: ($result.result="NG")
			$ng:=$ng+1
	End case 
End for each 
$machine:=ds.Machines.query("name = :1"; Form.machineDrop.values[Form.machineDrop.index-1]).first()
$inspection:=ds.Inspections.new()
$inspection.id:=Generate UUID
$inspection.machineID:=$machine.getKey()
$inspection.title:=Form.title
$inspection.inspector:=Form.inspector
$inspection.status:="完了"
$inspection.okCount:=$ok
$inspection.ngCount:=$ng
$inspection.itemCount:=Form.results.length
$inspection.createdAt:=Stamp_Now()
$inspection.modifiedAt:=$inspection.createdAt
$status:=$inspection.save()
If (Not($status.success))
	ALERT("点検の保存に失敗しました: "+$status.errors[0].message)
	return 
End if 
For each ($result; Form.results)
	$result.inspectionID:=$inspection.getKey()
	$result.createdAt:=$inspection.createdAt
	$result.modifiedAt:=$result.createdAt
	$status:=$result.save()
	If (Not($status.success))
		ALERT("点検結果の保存に失敗しました: "+$status.errors[0].message)
	End if 
End for each 
CANCEL
