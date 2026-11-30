#DECLARE($params : Object) -> $out : Text
// headless test suite: seed + assertions; prints PASS/FAIL lines, ends with QUIT 4D
ON ERR CALL("dump_on_err"; ek local)

var $pass; $fail : Integer
var $log : Text

SeedData(True)

// --- counts
var $c : Object
$c:=New object()
$c.machines:=ds.Machines.all().length
$c.items:=ds.InspectionItems.all().length
$c.inspections:=ds.Inspections.all().length
$c.results:=ds.InspectionResults.all().length
$c.choices:=ds.AnswerChoices.all().length
$c.settings:=ds.AppSettings.all().length
If (($c.machines=11) & ($c.items=50) & ($c.inspections=9) & ($c.results=45) & ($c.choices=2) & ($c.settings=1))
	$pass+=1
	$log:="PASS counts "+JSON Stringify($c)
Else
	$fail+=1
	$log:="FAIL counts "+JSON Stringify($c)
End if
LOG EVENT(Into system standard outputs; $log)

// --- relation traversal 1toN
var $m : cs.MachinesEntity
$m:=ds.Machines.query("name = :1"; "ポンプA").first()
If ($m#Null)
	var $n : Integer
	$n:=$m.inspectionItems.length
	If ($n>0)
		$pass+=1
		LOG EVENT(Into system standard outputs; "PASS 1toN inspectionItems="+String($n))
	Else
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL 1toN inspectionItems="+String($n))
	End if
	// computed attribute
	If ($m.itemCount=$n)
		$pass+=1
		LOG EVENT(Into system standard outputs; "PASS itemCount")
	Else
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL itemCount="+String($m.itemCount)+" expected "+String($n))
	End if
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL machine not found")
End if

// --- relation traversal Nto1
var $it : cs.InspectionItemsEntity
$it:=ds.InspectionItems.query("machine.name = :1"; "ポンプA").first()
If ($it#Null)
	If ($it.machine.name="ポンプA")
		$pass+=1
		LOG EVENT(Into system standard outputs; "PASS Nto1 machine.name")
	Else
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL Nto1 machine.name="+$it.machine.name)
	End if
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL item not found via relation query")
End if

// --- contains query
var $sel : cs.MachinesSelection
$sel:=ds.Machines.query("name = :1 or model = :2"; "@ポンプ@"; "@CB-456@")
If ($sel.length=2)
	$pass+=1
	LOG EVENT(Into system standard outputs; "PASS contains query="+String($sel.length))
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL contains query="+String($sel.length))
End if

// --- text PK without store_as_UUID: autogenerate does NOT fill a UUID at
// runtime, so new entities must set id := Generate UUID explicitly
var $e : cs.MachinesEntity
$e:=ds.Machines.new()
$e.name:="テスト機械"
var $st : Object
$st:=$e.save()
If (Not($st.success))
	$pass+=1
	LOG EVENT(Into system standard outputs; "PASS text PK is not auto-filled (save fails without id)")
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL text PK was auto-filled id=["+$e.id+"]")
End if
$e.id:=Generate UUID
$st:=$e.save()
If (($st.success) & (Length($e.id)=32))
	$pass+=1
	LOG EVENT(Into system standard outputs; "PASS explicit Generate UUID id="+$e.id)
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL explicit uuid status="+JSON Stringify($st))
End if

// --- save + drop round trip
var $ok : Boolean
$ok:=$e.drop().success
If ($ok)
	$pass+=1
	LOG EVENT(Into system standard outputs; "PASS drop")
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL drop")
End if

// --- fromCollection bulk import (empty then reseed)
ds.InspectionResults.all().drop()
If (ds.InspectionResults.all().length=0)
	$pass+=1
	LOG EVENT(Into system standard outputs; "PASS clear results")
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL clear results")
End if
var $data : Object
$data:=JSON Parse(File("/RESOURCES/sampleData.json").getText())
ds.InspectionResults.fromCollection($data.inspectionResults)
If (ds.InspectionResults.all().length=45)
	$pass+=1
	LOG EVENT(Into system standard outputs; "PASS reimport results=45")
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL reimport results="+String(ds.InspectionResults.all().length))
End if

// --- idempotent seed guard
SeedData(True)
If (ds.Machines.all().length=11)
	$pass+=1
	LOG EVENT(Into system standard outputs; "PASS seed guard (no double import)")
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL seed guard machines="+String(ds.Machines.all().length))
End if

// --- inspection run write path (replicates InspectionRun btnStart/btnOK/btnFinish)
var $runMachine : cs.MachinesEntity
var $runItem : cs.InspectionItemsEntity
var $runResult : cs.InspectionResultsEntity
var $runInspection : cs.InspectionsEntity
var $runStatus : Object
var $runOk; $runNg : Integer
var $beforeInspections; $beforeResults : Integer
var $runResults : Collection

$beforeInspections:=ds.Inspections.all().length
$beforeResults:=ds.InspectionResults.all().length
$runMachine:=ds.Machines.query("name = :1"; "エレベータE").first()
$runResults:=New collection()
For each ($runItem; $runMachine.inspectionItems.orderBy("sortOrder asc"))
	$runResult:=ds.InspectionResults.new()
	$runResult.id:=Generate UUID
	$runResult.itemID:=$runItem.getKey()
	$runResult.itemName:=$runItem.name
	$runResult.result:="OK"
	$runResults.push($runResult)
End for each 
If ($runResults.length=5)
	$pass+=1
	LOG EVENT(Into system standard outputs; "PASS run flow results created=5")
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL run flow results="+String($runResults.length))
End if 
LOG EVENT(Into system standard outputs; "M1 counting")
$runOk:=0
$runNg:=0
For each ($runResult; $runResults)
	Case of 
		: ($runResult.result="OK")
			$runOk:=$runOk+1
		: ($runResult.result="NG")
			$runNg:=$runNg+1
	End case 
End for each 
LOG EVENT(Into system standard outputs; "M2 new inspection")
$runInspection:=ds.Inspections.new()
$runInspection.id:=Generate UUID
$runInspection.machineID:=$runMachine.getKey()
$runInspection.title:="夜間巡回点検"
$runInspection.inspector:="田中"
$runInspection.status:="完了"
$runInspection.okCount:=$runOk
$runInspection.ngCount:=$runNg
$runInspection.itemCount:=$runResults.length
$runInspection.createdAt:=Stamp_Now()
$runInspection.modifiedAt:=$runInspection.createdAt
ON ERR CALL("dump_on_err"; ek local)
LOG EVENT(Into system standard outputs; "M3 saving")
$runStatus:=$runInspection.save()
If ($runStatus.success)
	For each ($runResult; $runResults)
		$runResult.inspectionID:=$runInspection.getKey()
		$runResult.createdAt:=$runInspection.createdAt
		$runResult.modifiedAt:=$runResult.createdAt
		$runResult.save()
	End for each 
End if 
If ($runStatus.success)
	If (ds.Inspections.all().length=($beforeInspections+1))
		If (ds.InspectionResults.all().length=($beforeResults+5))
			$pass+=1
			LOG EVENT(Into system standard outputs; "PASS run flow inspection saved (ok="+String($runOk)+" ng="+String($runNg)+")")
		Else
			$fail+=1
			LOG EVENT(Into system standard outputs; "FAIL run flow results count="+String(ds.InspectionResults.all().length))
		End if 
	Else
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL run flow inspections count="+String(ds.Inspections.all().length))
	End if 
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL run flow save success="+String($runStatus.success))
End if 
LOG EVENT(Into system standard outputs; "M4 saved")
// clean up the test inspection and its results
For each ($runResult; ds.InspectionResults.query("inspectionID = :1"; $runInspection.getKey()))
	$runResult.drop()
End for each 
$runInspection.drop()
If (ds.Inspections.all().length=$beforeInspections)
	If (ds.InspectionResults.all().length=$beforeResults)
		$pass+=1
		LOG EVENT(Into system standard outputs; "PASS run flow cleanup")
	Else
		$fail+=1
		LOG EVENT(Into system standard outputs; "FAIL run flow cleanup results="+String(ds.InspectionResults.all().length))
	End if 
Else
	$fail+=1
	LOG EVENT(Into system standard outputs; "FAIL run flow cleanup inspections="+String(ds.Inspections.all().length))
End if

LOG EVENT(Into system standard outputs; "RESULT pass="+String($pass)+" fail="+String($fail))
If ($fail=0)
	LOG EVENT(Into system standard outputs; "PASS test_all")
End if
QUIT 4D
