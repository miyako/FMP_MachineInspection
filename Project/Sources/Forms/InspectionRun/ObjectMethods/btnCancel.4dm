// キャンセル — discard the run

CONFIRM("点検を破棄しますか？"; "破棄"; "キャンセル")
If (OK=1)
	CANCEL
End if 
