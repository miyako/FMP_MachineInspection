// 削除 — delete the item

If (Null(Form.item.getKey()))
	// not saved yet: just close
	CANCEL
	return 
End if 
If (CONFIRM("点検項目「"+Form.item.name+"」を削除しますか？"; "削除"; "キャンセル"))
	Form.item.results.all().drop().save()
	Form.item.drop()
	CANCEL
End if 
