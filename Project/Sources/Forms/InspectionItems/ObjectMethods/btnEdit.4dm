// 編集 — open the selected item

If (Form.selectedItem#Null)
	OpenWindow("ItemDetail"; String(Form.selectedItem.name); New object("item"; Form.selectedItem); True)
	Items_reload()
End if 
