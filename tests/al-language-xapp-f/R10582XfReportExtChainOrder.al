// Cross-app fixture for al-runner issue 10582, chain order cells: XApp F.

reportextension 98302 "RXI F K09F" extends "RXI K09F" { dataset { modify(Head) { trigger OnAfterAfterGetRecord() begin T.Add('aF'); end; } } trigger OnPreReport() begin T.Add('pF'); end; trigger OnPostReport() begin T.Add('zF'); end; var T: Codeunit "RXI Log"; }
reportextension 98303 "RXI F K10" extends "RXI K10" { dataset { modify(Head) { trigger OnAfterAfterGetRecord() begin T.Add('aF'); end; } } trigger OnPreReport() begin T.Add('pF'); end; trigger OnPostReport() begin T.Add('zF'); end; var T: Codeunit "RXI Log"; }
reportextension 98304 "RXI F K12" extends "RXI K12" { dataset { modify(Head) { trigger OnAfterAfterGetRecord() begin T.Add('aF'); end; } } trigger OnPreReport() begin T.Add('pF'); end; trigger OnPostReport() begin T.Add('zF'); end; var T: Codeunit "RXI Log"; }
