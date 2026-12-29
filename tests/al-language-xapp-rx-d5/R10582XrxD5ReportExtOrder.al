// Cross-app fixture for al-runner issue 10582, order cells: this app is the extending app "d".
reportextension 98368 "RXI d W5" extends "RXI W5" { dataset { add(Head) { column(d; 1) { } } } trigger OnPreReport() begin T.Add('d'); end; var T: Codeunit "RXI Log"; }
reportextension 98369 "RXI d W13" extends "RXI W13" { dataset { add(Head) { column(d; 1) { } } } trigger OnPreReport() begin T.Add('d'); end; var T: Codeunit "RXI Log"; }
