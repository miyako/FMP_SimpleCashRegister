// Reg_FormatYen — formats a longint as a yen amount, e.g. 1590 → "¥1,590".
// The format holds 9 digit positions, matching the 9-digit keypad buffer cap
// in Reg_AppendDigits: a narrower format renders overflow as <<<<<<<.
#DECLARE($amount : Integer) -> $text : Text

$text:="¥"+String($amount; "###,###,##0")
