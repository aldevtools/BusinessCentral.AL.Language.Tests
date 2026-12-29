// Cross-app fixture for al-runner issue 10582, chain order cells: XApp C.

reportextension 98305 "RXI C K12" extends "RXI K12" { dataset { modify(Head) { trigger OnAfterAfterGetRecord() begin T.Add('aC'); end; } } trigger OnPreReport() begin T.Add('pC'); end; trigger OnPostReport() begin T.Add('zC'); end; var T: Codeunit "RXI Log"; }
