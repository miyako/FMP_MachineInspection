// 削除 — delete the selected item
// safe action on the OK/default button, destructive action on the cancel
// button (button position is platform dependent; the text carries the meaning)

If (Form.selectedItem=Null)
	return 
End if 
CONFIRM("点検項目「"+Form.selectedItem.name+"」を削除しますか？"; "キャンセル"; "削除")
If (OK=0)
	Form.selectedItem.results.all().drop().save()
	Form.selectedItem.drop()
	Items_reload()
End if 
