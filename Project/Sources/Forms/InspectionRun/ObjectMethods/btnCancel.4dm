// キャンセル — discard the run
// safe action on the OK/default button, destructive action on the cancel
// button (button position is platform dependent; the text carries the meaning)

CONFIRM("点検を破棄しますか？"; "キャンセル"; "破棄")
If (OK=0)
	CANCEL
End if 
