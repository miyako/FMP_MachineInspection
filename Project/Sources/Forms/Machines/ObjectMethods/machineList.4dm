// list box: live filter while typing, double click opens the machine

Case of 
	: (FORM Event.code=On Data Change)
		Machines_applySearch(Form.searchText)
	: (FORM Event.code=On Double Clicked)
		If (Form.selectedMachine#Null)
			OpenWindow("MachineDetail"; String(Form.selectedMachine.name); New object("machine"; Form.selectedMachine); True)
			Machines_reload()
		End if 
End case 
