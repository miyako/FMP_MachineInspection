// 削除 — delete the machine (and its items, inspections, results)
// safe action on the OK/default button, destructive action on the cancel
// button (button position is platform dependent; the text carries the meaning)

var $item : cs.InspectionItemsEntity
var $inspection : cs.InspectionsEntity

CONFIRM("この機械と関連する点検項目・点検履歴をすべて削除しますか？"; "キャンセル"; "削除")
If (OK=0)
	// children first: FKs are reject / delete
	For each ($item; Form.machine.inspectionItems)
		$item.results.all().drop().save()
	End for each 
	Form.machine.inspectionItems.drop().save()
	For each ($inspection; Form.machine.inspections)
		$inspection.results.all().drop().save()
	End for each 
	Form.machine.inspections.drop().save()
	Form.machine.drop()
	CANCEL
End if 
