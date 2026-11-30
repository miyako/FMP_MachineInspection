// 保存 — save the item

var $status : Object
var $machine : cs.MachinesEntity

If (Form.machineDrop.index<1)
	ALERT("機械を選択してください。")
	return 
End if 
$machine:=ds.Machines.query("name = :1"; Form.machineDrop.values[Form.machineDrop.index-1]).first()
Form.item.machineID:=$machine.getKey()
Form.item.modifiedAt:=Stamp_Now()
If (Form.item.createdAt="")
	Form.item.createdAt:=Form.item.modifiedAt
End if 
$status:=Form.item.save()
If (Not($status.success))
	ALERT("保存に失敗しました: "+$status.errors[0].message)
	return 
End if 
CANCEL
