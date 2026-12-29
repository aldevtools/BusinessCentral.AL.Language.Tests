// Cross-app fixture for al-runner issue 10582, order cells: this app is the extending app "b".
reportextension 98351 "RXI b W1" extends "RXI W1" { dataset { add(Head) { column(b; 1) { } } } trigger OnPreReport() begin T.Add('b'); end; var T: Codeunit "RXI Log"; }
reportextension 98352 "RXI b W2" extends "RXI W2" { dataset { add(Head) { column(b; 1) { } } } trigger OnPreReport() begin T.Add('b'); end; var T: Codeunit "RXI Log"; }
reportextension 98353 "RXI b W3" extends "RXI W3" { dataset { add(Head) { column(b; 1) { } } } trigger OnPreReport() begin T.Add('b'); end; var T: Codeunit "RXI Log"; }
reportextension 98354 "RXI b W4" extends "RXI W4" { dataset { add(Head) { column(b; 1) { } } } trigger OnPreReport() begin T.Add('b'); end; var T: Codeunit "RXI Log"; }
reportextension 98355 "RXI b W5" extends "RXI W5" { dataset { add(Head) { column(b; 1) { } } } trigger OnPreReport() begin T.Add('b'); end; var T: Codeunit "RXI Log"; }
reportextension 98356 "RXI b W6" extends "RXI W6" { dataset { add(Head) { column(b; 1) { } } } trigger OnPreReport() begin T.Add('b'); end; var T: Codeunit "RXI Log"; }
reportextension 98357 "RXI b W9" extends "RXI W9" { dataset { add(Head) { column(b; 1) { } } } trigger OnPreReport() begin T.Add('b'); end; var T: Codeunit "RXI Log"; }
reportextension 98358 "RXI b W13" extends "RXI W13" { dataset { add(Head) { column(b; 1) { } } } trigger OnPreReport() begin T.Add('b'); end; var T: Codeunit "RXI Log"; }
