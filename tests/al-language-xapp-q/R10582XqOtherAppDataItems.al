// Cross-app fixture for al-runner issue 10582: an app that no chain holds. It extends O reports of
// tests/al-language-xapp-a/R10582XaOtherAppDataItems.al.

reportextension 66890 "RXI I O1" extends "RXI O1" { dataset { add(Head) { column(Ic; 1) { } } addlast(Head) { dataitem(Ii; Integer) { DataItemTableView = where(Number = const(1)); column(Inr; Number) { } } } } labels { Il = 'I'; } trigger OnPreReport() begin T.Add('I'); end; var T: Codeunit "RXI Log"; }
reportextension 66891 "RXI I O5" extends "RXI O5" { dataset { add(Head) { column(Ic; 1) { } } } trigger OnPreReport() begin T.Add('I'); end; var T: Codeunit "RXI Log"; }
reportextension 66892 "RXI I O6" extends "RXI O6" { dataset { add(Head) { column(Ic; 1) { } } } trigger OnPreReport() begin T.Add('I'); end; var T: Codeunit "RXI Log"; }
reportextension 66893 "RXI I O9" extends "RXI O9" { dataset { add(Head) { column(Ic; 1) { } } } trigger OnPreReport() begin T.Add('I'); end; var T: Codeunit "RXI Log"; }
