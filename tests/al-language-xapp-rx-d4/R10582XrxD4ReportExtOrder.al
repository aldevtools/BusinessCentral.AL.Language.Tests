// Cross-app fixture for al-runner issue 10582, order cells: this app is the extending app "d".
reportextension 98237 "RXI d W4" extends "RXI W4" { dataset { add(Head) { column(d; 1) { } } } trigger OnPreReport() begin T.Add('d'); end; var T: Codeunit "RXI Log"; }
