// 保存 — save the machine

var $status : Object

Form.machine.modifiedAt:=Stamp_Now()
If (Form.machine.createdAt="")
	Form.machine.createdAt:=Form.machine.modifiedAt
End if 
$status:=Form.machine.save()
If (Not($status.success))
	ALERT("保存に失敗しました: "+$status.errors[0].message)
	return 
End if 
Form.items:=Form.machine.inspectionItems.orderBy("sortOrder asc")
