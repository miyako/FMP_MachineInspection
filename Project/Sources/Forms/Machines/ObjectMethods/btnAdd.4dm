// 機械を追加 — open MachineDetail for a new machine

var $machine : cs.MachinesEntity

$machine:=ds.Machines.new()
$machine.id:=Generate UUID
OpenWindow("MachineDetail"; "機械を追加"; New object("machine"; $machine); True)
Machines_reload()
