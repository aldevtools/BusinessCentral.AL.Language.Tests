// Cross-app fixture for al-runner issue 10582: the independent second extension of "RXI A Ind" and the extending app "c" of
// "RXI W13".
reportextension 54466 "RXI Q Ind" extends "RXI A Ind" { dataset { add(Head) { column(C1; 11) { } } addlast(Head) { dataitem(I1; Integer) { DataItemTableView = where(Number = const(1)); column(N1; Number) { } trigger OnAfterGetRecord() begin T.Add('i1'); end; } } } trigger OnPreReport() begin T.Add('pre1'); end; var T: Codeunit "RXI A Log"; }
reportextension 54467 "RXI c W13" extends "RXI W13" { dataset { add(Head) { column(c; 1) { } } } trigger OnPreReport() begin T.Add('c'); end; var T: Codeunit "RXI Log"; }
