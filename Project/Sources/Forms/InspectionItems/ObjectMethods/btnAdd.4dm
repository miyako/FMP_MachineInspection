// 追加 — new inspection item, pre-linked when a machine is selected in the filter

var $item : cs.InspectionItemsEntity
var $machine : cs.MachinesEntity

$item:=ds.InspectionItems.new()
$item.id:=Generate UUID
If (Form.machineDrop.index>1)
	$machine:=ds.Machines.query("name = :1"; Form.machineDrop.values[Form.machineDrop.index-1]).first()
	$item.machineID:=$machine.getKey()
	$item.sortOrder:=$machine.inspectionItems.length+1
End if 
OpenWindow("ItemDetail"; "点検項目を追加"; New object("item"; $item); True)
Items_reload()
