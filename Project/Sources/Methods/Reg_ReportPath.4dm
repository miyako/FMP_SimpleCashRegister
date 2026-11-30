// Reg_ReportPath — builds the Desktop path for an exported report PDF.
#DECLARE($kind : Text; $day : Date) -> $path : Text

var $name : Text

$name:=$kind+"_"+String(Year of($day); "0000")+String(Month of($day); "00")+String(Day of($day); "00")+".pdf"
$path:=System folder(Desktop)+$name
