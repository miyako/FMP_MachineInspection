// ソート解除 — restore the default order (name ascending)

Form.machines:=ds.Machines.all().orderBy("name asc")
Form.countText:=String(Form.machines.length)+" 台"
