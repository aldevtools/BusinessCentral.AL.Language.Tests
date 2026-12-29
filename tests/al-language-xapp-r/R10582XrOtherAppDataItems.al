// Cross-app fixture for al-runner issue 10582: the first app of the second chain (XApp L depends on it). It extends O reports of
// tests/al-language-xapp-a/R10582XaOtherAppDataItems.al.

reportextension 66882 "RXI Q1 O1" extends "RXI O1" { dataset { add(Head) { column(Q1c; 1) { } } addlast(Head) { dataitem(Q1i; Integer) { DataItemTableView = where(Number = const(1)); column(Q1n; Number) { } } } } labels { Q1l = 'Q1'; } trigger OnPreReport() begin T.Add('Q1'); end; var T: Codeunit "RXI Log"; }
reportextension 66883 "RXI Q1 O2" extends "RXI O2" { dataset { add(Head) { column(Q1c; 1) { } } } trigger OnPreReport() begin T.Add('Q1'); end; var T: Codeunit "RXI Log"; }
reportextension 66884 "RXI Q1 O7" extends "RXI O7" { dataset { add(Head) { column(Q1c; 1) { } } } trigger OnPreReport() begin T.Add('Q1'); end; var T: Codeunit "RXI Log"; }
reportextension 66885 "RXI Q1 O8" extends "RXI O8" { dataset { add(Head) { column(Q1c; 1) { } } } trigger OnPreReport() begin T.Add('Q1'); end; var T: Codeunit "RXI Log"; }
