// Seeds the database from Resources/sampleData.json, which was generated from
// the original 機械点検システム.fmp12 dump (fmp2sqlite; see Documentation/Port-mapping.md).
// Record ids are the original FileMaker UUIDs, so foreign keys match the dump
// and the port can be verified against it. Runs only when the database is empty.

#DECLARE($silent : Boolean)

var $data : Object
var $file : 4D.File

If (ds.Machines.all().length>0)
	If (Not($silent))
		ALERT("サンプルデータは既に登録されています。")
	End if 
	return 
End if 

$file:=File("/RESOURCES/sampleData.json")
If (Null($file) || Not($file.exists))
	If (Not($silent))
		ALERT("sampleData.json が見つかりません。")
	End if 
	return 
End if 

$data:=JSON Parse($file.getText())

// parents first: foreign keys are enforced (integrity reject)
ds.AnswerChoices.fromCollection($data.answerChoices)
ds.Machines.fromCollection($data.machines)
ds.InspectionItems.fromCollection($data.inspectionItems)
ds.Inspections.fromCollection($data.inspections)
ds.InspectionResults.fromCollection($data.inspectionResults)
ds.AppSettings.fromCollection($data.appSettings)

If (Not($silent))
	ALERT("サンプルデータを登録しました。")
End if 
