// items list box: double click opens the item

If (FORM Event.code=On Double Clicked)
	If (Form.selectedItem#Null)
		OpenWindow("ItemDetail"; String(Form.selectedItem.name); New object("item"; Form.selectedItem); True)
		Items_reload()
	End if 
End if 
