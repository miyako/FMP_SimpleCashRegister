// Reg_PrintFormToPDF — prints a form to a PDF file and waits for the write.
// The 4D print job is non-blocking since 20 R4: the PDF file is written
// asynchronously AFTER CLOSE PRINTING JOB, so the caller must poll for the
// file before quitting or reading it (quitting immediately leaves the file
// missing or 0 bytes).
#DECLARE($formName : Text; $data : Object; $path : Text) -> $ok : Boolean

SET PRINT OPTION(Destination option; 3; $path)
OPEN PRINTING JOB
FORM LOAD($formName; $data)
PRINT FORM($formName)
CLOSE PRINTING JOB

// poll for the asynchronous PDF write (up to ~5 s)
var $size : Integer
var $i : Integer
$size:=0
For ($i; 1; 50)
	$size:=Get document size($path)
	If ($size>0)
		$i:=1000
	Else
		DELAY PROCESS(Current process; 6) // ~0.1 s
	End if
End for

$ok:=($size>0)
