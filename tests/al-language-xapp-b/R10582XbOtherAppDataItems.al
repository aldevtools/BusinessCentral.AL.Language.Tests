// Cross-app fixture for al-runner issue 10582: the owner of the data item of report "RXI I19"
// (tests/al-language-xapp-a/R10582XaOtherAppDataItems.al). The consumer, XApp Z, sees this app only through XApp V,
// which propagates its dependencies.

reportextension 66833 "RXI P1 I19" extends "RXI I19" { dataset { addlast(Line) { dataitem(Itm; Integer) { DataItemTableView = where(Number = const(1)); column(N; Number) { } trigger OnAfterGetRecord() begin T.Add('o'); end; } } } var T: Codeunit "RXI Log"; }
