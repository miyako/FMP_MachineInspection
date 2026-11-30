// 項目を追加 — add an inspection item to this machine

var $item : cs.InspectionItemsEntity

// a new machine must be saved first: the item needs its id as foreign key
If (Form.machine.getKey()=Null)
	Form.machine.createdAt:=Stamp_Now()
	Form.machine.modifiedAt:=Form.machine.createdAt
	If (Not(Form.machine.save().success))
		ALERT("機械を保存できませんでした。先に機械を保存してください。")
		return 
	End if 
End if 

$item:=ds.InspectionItems.new()
$item.id:=Generate UUID
$item.machineID:=Form.machine.getKey()
$item.sortOrder:=Form.machine.inspectionItems.length+1
OpenWindow("ItemDetail"; "点検項目を追加"; New object("item"; $item); True)
Form.items:=Form.machine.inspectionItems.orderBy("sortOrder asc")
