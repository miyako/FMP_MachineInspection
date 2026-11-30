// Shows the current item of the run.
// Must run inside the InspectionRun form.

Form.currentItem:=Form.results[Form.index]
Form.progressText:=String(Form.index)+" / "+String(Form.results.length)
