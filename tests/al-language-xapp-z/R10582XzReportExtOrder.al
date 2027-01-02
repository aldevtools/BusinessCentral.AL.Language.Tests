// Cross-app fixture for al-runner issue 10582, order cells: this app is the extending app "d" of "RXI W1".
reportextension 98231 "RXI d W1" extends "RXI W1" { dataset { add(Head) { column(d; 1) { } } } trigger OnPreReport() begin T.Add('d'); end; var T: Codeunit "RXI Log"; }
