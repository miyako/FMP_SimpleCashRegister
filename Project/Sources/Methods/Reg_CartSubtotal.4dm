// Reg_CartSubtotal — sum of qty × unitPrice over the cart lines.
#DECLARE($lines : Collection) -> $subtotal : Integer

var $i : Integer
var $line : Object

$subtotal:=0
If ($lines#Null)
	For ($i; 0; $lines.length-1)
		$line:=$lines[$i]
		$subtotal:=$subtotal+($line.unitPrice*$line.qty)
	End for
End if
