// Cross-app fixture for al-runner issue 10582: the app with the lowest app id of the extending apps, which depends on the ends
// of both chains (XApp C and XApp L). It extends O reports of tests/al-language-xapp-a/R10582XaOtherAppDataItems.al, and modifies
// the data item of XApp B, which it sees only through XApp V.

reportextension 66894 "RXI D O1" extends "RXI O1" { dataset { add(Head) { column(Dc; 1) { } } addlast(Head) { dataitem(Di; Integer) { DataItemTableView = where(Number = const(1)); column(Dn; Number) { } } } } labels { Dl = 'D'; } trigger OnPreReport() begin T.Add('D'); end; var T: Codeunit "RXI Log"; }
reportextension 66895 "RXI D O8" extends "RXI O8" { dataset { add(Head) { column(Dc; 1) { } } } trigger OnPreReport() begin T.Add('D'); end; var T: Codeunit "RXI Log"; }
reportextension 66896 "RXI D O9" extends "RXI O9" { dataset { add(Head) { column(Dc; 1) { } } } trigger OnPreReport() begin T.Add('D'); end; var T: Codeunit "RXI Log"; }
reportextension 66897 "RXI D I19" extends "RXI I19" { dataset { add(Itm) { column(C; Itm.Number * 10) { } } modify(Itm) { trigger OnBeforeAfterGetRecord() begin T.Add('c'); end; trigger OnAfterAfterGetRecord() begin T.Add('d'); end; } } var T: Codeunit "RXI Log"; }
