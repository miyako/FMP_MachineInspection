// 削除 — delete the selected item

If (Form.selectedItem=Null)
	return 
End if 
If (CONFIRM("点検項目「"+Form.selectedItem.name+"」を削除しますか？"; "削除"; "キャンセル"))
	Form.selectedItem.results.all().drop().save()
	Form.selectedItem.drop()
	Items_reload()
End if 
