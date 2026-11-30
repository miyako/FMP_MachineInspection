// 削除 — delete the item

If (Form.item.getKey()=Null)
	// not saved yet: just close
	CANCEL
	return 
End if 
CONFIRM("点検項目「"+Form.item.name+"」を削除しますか？"; "削除"; "キャンセル")
If (OK=1)
	Form.item.results.all().drop().save()
	Form.item.drop()
	CANCEL
End if 
