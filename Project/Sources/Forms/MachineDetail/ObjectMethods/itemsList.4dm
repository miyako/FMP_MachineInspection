// items list box: double click opens the item

If (FORM Event.code=On Double Clicked)
	If (Form.selectedItem#Null)
		OpenWindow("ItemDetail"; String(Form.selectedItem.name); New object("item"; Form.selectedItem); True)
		Form.items:=Form.machine.inspectionItems.orderBy("sortOrder asc")
	End if 
End if 
