// 点検詳細 — form method

Case of 
	: (FORM Event.code=On Load)
		Form.results:=Form.inspection.results.orderBy("id asc")
End case 
