// Cross-app fixture for al-runner issue 10582, order cells: this app is the extending app "d".
reportextension 98235 "RXI d W2" extends "RXI W2" { dataset { add(Head) { column(d; 1) { } } } trigger OnPreReport() begin T.Add('d'); end; var T: Codeunit "RXI Log"; }
