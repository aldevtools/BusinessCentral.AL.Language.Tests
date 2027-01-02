// Cross-app fixture for al-runner issue 10582: the second app of the second chain (depends on XApp R). It extends O reports of
// tests/al-language-xapp-a/R10582XaOtherAppDataItems.al.

reportextension 66886 "RXI Q2 O1" extends "RXI O1" { dataset { add(Head) { column(Q2c; 1) { } } addlast(Head) { dataitem(Q2i; Integer) { DataItemTableView = where(Number = const(1)); column(Q2n; Number) { } } } } labels { Q2l = 'Q2'; } trigger OnPreReport() begin T.Add('Q2'); end; var T: Codeunit "RXI Log"; }
reportextension 66887 "RXI Q2 O2" extends "RXI O2" { dataset { add(Head) { column(Q2c; 1) { } } } trigger OnPreReport() begin T.Add('Q2'); end; var T: Codeunit "RXI Log"; }
reportextension 66888 "RXI Q2 O3" extends "RXI O3" { dataset { add(Head) { column(Q2c; 1) { } } } trigger OnPreReport() begin T.Add('Q2'); end; var T: Codeunit "RXI Log"; }
reportextension 66889 "RXI Q2 O4" extends "RXI O4" { dataset { add(Head) { column(Q2c; 1) { } } } trigger OnPreReport() begin T.Add('Q2'); end; var T: Codeunit "RXI Log"; }
