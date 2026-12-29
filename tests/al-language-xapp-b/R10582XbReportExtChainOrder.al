// Cross-app fixture for al-runner issue 10582, chain order cells: XApp B.

reportextension 98287 "RXI B K09E" extends "RXI K09E" { dataset { modify(Head) { trigger OnAfterAfterGetRecord() begin T.Add('aB'); end; } } trigger OnPreReport() begin T.Add('pB'); end; trigger OnPostReport() begin T.Add('zB'); end; var T: Codeunit "RXI Log"; }
reportextension 98288 "RXI B K09F" extends "RXI K09F" { dataset { modify(Head) { trigger OnAfterAfterGetRecord() begin T.Add('aB'); end; } } trigger OnPreReport() begin T.Add('pB'); end; trigger OnPostReport() begin T.Add('zB'); end; var T: Codeunit "RXI Log"; }
reportextension 98289 "RXI B K10" extends "RXI K10" { dataset { modify(Head) { trigger OnAfterAfterGetRecord() begin T.Add('aB'); end; } } trigger OnPreReport() begin T.Add('pB'); end; trigger OnPostReport() begin T.Add('zB'); end; var T: Codeunit "RXI Log"; }
reportextension 98290 "RXI B D8" extends "RXI D8" { dataset { modify(Head) { trigger OnAfterAfterGetRecord() begin T.Add('aB'); end; } } trigger OnPreReport() begin T.Add('pB'); end; trigger OnPostReport() begin T.Add('zB'); end; var T: Codeunit "RXI Log"; }
reportextension 98291 "RXI B D12" extends "RXI D12" { dataset { modify(Head) { trigger OnAfterAfterGetRecord() begin T.Add('aB'); end; } } trigger OnPreReport() begin T.Add('pB'); end; trigger OnPostReport() begin T.Add('zB'); end; var T: Codeunit "RXI Log"; }
