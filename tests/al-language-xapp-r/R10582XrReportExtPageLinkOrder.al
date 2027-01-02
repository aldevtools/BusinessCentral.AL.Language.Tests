// Cross-app fixture for al-runner issue 10582, order cells: this app is the extending app "b".
reportextension 98221 "RXI b W1" extends "RXI W1" { dataset { add(Head) { column(b; 1) { } } } trigger OnPreReport() begin T.Add('b'); end; var T: Codeunit "RXI Log"; }
reportextension 98222 "RXI b W2" extends "RXI W2" { dataset { add(Head) { column(b; 1) { } } } trigger OnPreReport() begin T.Add('b'); end; var T: Codeunit "RXI Log"; }
reportextension 98223 "RXI b W3" extends "RXI W3" { dataset { add(Head) { column(b; 1) { } } } trigger OnPreReport() begin T.Add('b'); end; var T: Codeunit "RXI Log"; }
reportextension 98224 "RXI b W4" extends "RXI W4" { dataset { add(Head) { column(b; 1) { } } } trigger OnPreReport() begin T.Add('b'); end; var T: Codeunit "RXI Log"; }
reportextension 98225 "RXI b W5" extends "RXI W5" { dataset { add(Head) { column(b; 1) { } } } trigger OnPreReport() begin T.Add('b'); end; var T: Codeunit "RXI Log"; }
reportextension 98226 "RXI b W6" extends "RXI W6" { dataset { add(Head) { column(b; 1) { } } } trigger OnPreReport() begin T.Add('b'); end; var T: Codeunit "RXI Log"; }
reportextension 98227 "RXI b W9" extends "RXI W9" { dataset { add(Head) { column(b; 1) { } } } trigger OnPreReport() begin T.Add('b'); end; var T: Codeunit "RXI Log"; }
reportextension 98228 "RXI b W13" extends "RXI W13" { dataset { add(Head) { column(b; 1) { } } } trigger OnPreReport() begin T.Add('b'); end; var T: Codeunit "RXI Log"; }
