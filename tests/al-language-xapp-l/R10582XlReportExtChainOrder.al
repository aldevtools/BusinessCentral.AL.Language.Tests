// Cross-app fixture for al-runner issue 10582, chain order cells: XApp L.

reportextension 98296 "RXI L K09F" extends "RXI K09F" { dataset { modify(Head) { trigger OnAfterAfterGetRecord() begin T.Add('aL'); end; } } trigger OnPreReport() begin T.Add('pL'); end; trigger OnPostReport() begin T.Add('zL'); end; var T: Codeunit "RXI Log"; }
reportextension 98297 "RXI L K10" extends "RXI K10" { dataset { modify(Head) { trigger OnAfterAfterGetRecord() begin T.Add('aL'); end; } } trigger OnPreReport() begin T.Add('pL'); end; trigger OnPostReport() begin T.Add('zL'); end; var T: Codeunit "RXI Log"; }
reportextension 98298 "RXI L K12" extends "RXI K12" { dataset { modify(Head) { trigger OnAfterAfterGetRecord() begin T.Add('aL'); end; } } trigger OnPreReport() begin T.Add('pL'); end; trigger OnPostReport() begin T.Add('zL'); end; var T: Codeunit "RXI Log"; }
reportextension 98299 "RXI L D8" extends "RXI D8" { dataset { modify(Head) { trigger OnAfterAfterGetRecord() begin T.Add('aL'); end; } } trigger OnPreReport() begin T.Add('pL'); end; trigger OnPostReport() begin T.Add('zL'); end; var T: Codeunit "RXI Log"; }
