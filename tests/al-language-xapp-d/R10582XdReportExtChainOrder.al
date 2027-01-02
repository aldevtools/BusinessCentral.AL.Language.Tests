// Cross-app fixture for al-runner issue 10582, chain order cells: XApp D.

reportextension 98292 "RXI D K09E" extends "RXI K09E" { dataset { modify(Head) { trigger OnAfterAfterGetRecord() begin T.Add('aD'); end; } } trigger OnPreReport() begin T.Add('pD'); end; trigger OnPostReport() begin T.Add('zD'); end; var T: Codeunit "RXI Log"; }
reportextension 98293 "RXI D K09F" extends "RXI K09F" { dataset { modify(Head) { trigger OnAfterAfterGetRecord() begin T.Add('aD'); end; } } trigger OnPreReport() begin T.Add('pD'); end; trigger OnPostReport() begin T.Add('zD'); end; var T: Codeunit "RXI Log"; }
reportextension 98294 "RXI D K10" extends "RXI K10" { dataset { modify(Head) { trigger OnAfterAfterGetRecord() begin T.Add('aD'); end; } } trigger OnPreReport() begin T.Add('pD'); end; trigger OnPostReport() begin T.Add('zD'); end; var T: Codeunit "RXI Log"; }
reportextension 98295 "RXI D D12" extends "RXI D12" { dataset { modify(Head) { trigger OnAfterAfterGetRecord() begin T.Add('aD'); end; } } trigger OnPreReport() begin T.Add('pD'); end; trigger OnPostReport() begin T.Add('zD'); end; var T: Codeunit "RXI Log"; }
