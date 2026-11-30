// 削除 — delete the item
// safe action on the OK/default button, destructive action on the cancel
// button (button position is platform dependent; the text carries the meaning)

If (Form.item.getKey()=Null)
	// not saved yet: just close
	CANCEL
	return 
End if 
CONFIRM("点検項目「"+Form.item.name+"」を削除しますか？"; "キャンセル"; "削除")
If (OK=0)
	Form.item.results.all().drop().save()
	Form.item.drop()
	CANCEL
End if 
