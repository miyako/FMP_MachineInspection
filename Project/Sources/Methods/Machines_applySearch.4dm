#DECLARE($search : Text)

// Applies the 機械検索 filter to the Machines list form.
// Must run inside the Machines form (uses Form.machines / Form.countText).

var $t : Text

If ($search="")
	Form.machines:=ds.Machines.all().orderBy("name asc")
Else 
	$t:="@"+$search+"@"
	Form.machines:=ds.Machines.query("name = :1 or model = :2 or location = :3 or manufacturer = :4"; $t; $t; $t; $t)
End if 
Form.countText:=String(Form.machines.length)+" 台"
