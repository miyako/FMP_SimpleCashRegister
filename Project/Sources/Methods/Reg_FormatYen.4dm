// Reg_FormatYen — formats a longint as a yen amount, e.g. 1590 → "¥1,590".
#DECLARE($amount : Integer) -> $text : Text

$text:="¥"+String($amount; "###,##0")
