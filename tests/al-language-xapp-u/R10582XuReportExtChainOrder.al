// Cross-app fixture for al-runner issue 10582, chain order cells: XApp U.

reportextension 98300 "RXI U K09F" extends "RXI K09F" { dataset { modify(Head) { trigger OnAfterAfterGetRecord() begin T.Add('aU'); end; } } trigger OnPreReport() begin T.Add('pU'); end; trigger OnPostReport() begin T.Add('zU'); end; var T: Codeunit "RXI Log"; }
reportextension 98301 "RXI U K10" extends "RXI K10" { dataset { modify(Head) { trigger OnAfterAfterGetRecord() begin T.Add('aU'); end; } } trigger OnPreReport() begin T.Add('pU'); end; trigger OnPostReport() begin T.Add('zU'); end; var T: Codeunit "RXI Log"; }
