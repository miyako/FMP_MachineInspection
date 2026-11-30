// Moves to the next item of the run (stays on the last one).
// Must run inside the InspectionRun form.

If (Form.index<Form.results.length)
	Form.index:=Form.index+1
	InspectionRun_show()
End if 
