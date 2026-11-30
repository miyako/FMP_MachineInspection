// MachinesEntity — computed attributes for the 機械 table

Class extends Entity

// 点検項目：項目数 (FileMaker stored calculation) — number of inspection items
Function get itemCount($event : Object) : Integer
	return This.inspectionItems.length
