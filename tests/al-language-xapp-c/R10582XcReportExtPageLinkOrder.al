// Cross-app fixture for al-runner issue 10582. The reports are in tests/al-language-xapp-a/R10582XaReportExtPageLinkOrder.al.
// This app depends on XApp D: it has the second extension of the "RXI A .." reports, and the extension of "RXI B2" next to
// XApp D's extension that adds the data item F0.
reportextension 61156 "RXI C LoNN" extends "RXI A LoNN" { dataset { add(Head) { column(C2; 22) { } } addlast(Head) { dataitem(I2; Integer) { DataItemTableView = where(Number = const(1)); column(N2; Number) { } trigger OnAfterGetRecord() begin T.Add('i2'); end; } } } trigger OnPreReport() begin T.Add('pre2'); end; var T: Codeunit "RXI A Log"; }
reportextension 61157 "RXI C LoBN" extends "RXI A LoBN" { dataset { add(Head) { column(C2; 22) { } } addlast(Head) { dataitem(I2; Integer) { DataItemTableView = where(Number = const(1)); column(N2; Number) { } trigger OnAfterGetRecord() begin T.Add('i2'); end; } } } trigger OnPreReport() begin T.Add('pre2'); end; var T: Codeunit "RXI A Log"; }
reportextension 61158 "RXI C LoDN" extends "RXI A LoDN" { dataset { add(Head) { column(C2; 22) { } } addlast(Head) { dataitem(I2; Integer) { DataItemTableView = where(Number = const(1)); column(N2; Number) { } trigger OnAfterGetRecord() begin T.Add('i2'); end; } } } requestpage { layout { addlast(Content) { field(F2; V2) { ApplicationArea = All; } } } trigger OnOpenPage() begin T.Add('open2'); end; } trigger OnPreReport() begin T.Add('pre2'); end; var T: Codeunit "RXI A Log"; V2: Integer; }
reportextension 61159 "RXI C LoBB" extends "RXI A LoBB" { dataset { add(Head) { column(C2; 22) { } } addlast(Head) { dataitem(I2; Integer) { DataItemTableView = where(Number = const(1)); column(N2; Number) { } trigger OnAfterGetRecord() begin T.Add('i2'); end; } } } requestpage { layout { addlast(Content) { field(F2; V2) { ApplicationArea = All; } } } trigger OnOpenPage() begin T.Add('open2'); end; } trigger OnPreReport() begin T.Add('pre2'); end; var T: Codeunit "RXI A Log"; V2: Integer; }
reportextension 98171 "RXI C HiNN" extends "RXI A HiNN" { dataset { add(Head) { column(C2; 22) { } } addlast(Head) { dataitem(I2; Integer) { DataItemTableView = where(Number = const(1)); column(N2; Number) { } trigger OnAfterGetRecord() begin T.Add('i2'); end; } } } trigger OnPreReport() begin T.Add('pre2'); end; var T: Codeunit "RXI A Log"; }
reportextension 98172 "RXI C HiBN" extends "RXI A HiBN" { dataset { add(Head) { column(C2; 22) { } } addlast(Head) { dataitem(I2; Integer) { DataItemTableView = where(Number = const(1)); column(N2; Number) { } trigger OnAfterGetRecord() begin T.Add('i2'); end; } } } trigger OnPreReport() begin T.Add('pre2'); end; var T: Codeunit "RXI A Log"; }
reportextension 98173 "RXI C HiDN" extends "RXI A HiDN" { dataset { add(Head) { column(C2; 22) { } } addlast(Head) { dataitem(I2; Integer) { DataItemTableView = where(Number = const(1)); column(N2; Number) { } trigger OnAfterGetRecord() begin T.Add('i2'); end; } } } requestpage { layout { addlast(Content) { field(F2; V2) { ApplicationArea = All; } } } trigger OnOpenPage() begin T.Add('open2'); end; } trigger OnPreReport() begin T.Add('pre2'); end; var T: Codeunit "RXI A Log"; V2: Integer; }
reportextension 98174 "RXI C HiBB" extends "RXI A HiBB" { dataset { add(Head) { column(C2; 22) { } } addlast(Head) { dataitem(I2; Integer) { DataItemTableView = where(Number = const(1)); column(N2; Number) { } trigger OnAfterGetRecord() begin T.Add('i2'); end; } } } requestpage { layout { addlast(Content) { field(F2; V2) { ApplicationArea = All; } } } trigger OnOpenPage() begin T.Add('open2'); end; } trigger OnPreReport() begin T.Add('pre2'); end; var T: Codeunit "RXI A Log"; V2: Integer; }

reportextension 98175 "RXI C B2" extends "RXI B2"
{
    dataset
    {
        add(F0) { column(xF0c; F0.Number * 10) { } }
        addbefore(Anchor)
        {
            dataitem(bbP; "RXI Doc") { DataItemLinkReference = Par; DataItemLink = HeadNo = field(No); column(xbbP; No) { } }
            dataitem(bbM; "RXI Doc") { DataItemLinkReference = Mid; DataItemLink = HeadNo = field(No); column(xbbM; No) { } }
            dataitem(bbR; "RXI Doc") { DataItemLinkReference = Root; DataItemLink = HeadNo = field(No); column(xbbR; No) { } }
        }
        addafter(Anchor)
        {
            dataitem(baP; "RXI Doc") { DataItemLinkReference = Par; DataItemLink = HeadNo = field(No); column(xbaP; No) { } }
            dataitem(baM; "RXI Doc") { DataItemLinkReference = Mid; DataItemLink = HeadNo = field(No); column(xbaM; No) { } }
            dataitem(baR; "RXI Doc") { DataItemLinkReference = Root; DataItemLink = HeadNo = field(No); column(xbaR; No) { } }
        }
        addfirst(Par)
        {
            dataitem(bfP; "RXI Doc") { DataItemLinkReference = Par; DataItemLink = HeadNo = field(No); column(xbfP; No) { } }
            dataitem(bfM; "RXI Doc") { DataItemLinkReference = Mid; DataItemLink = HeadNo = field(No); column(xbfM; No) { } }
            dataitem(bfR; "RXI Doc") { DataItemLinkReference = Root; DataItemLink = HeadNo = field(No); column(xbfR; No) { } }
        }
        addlast(Par)
        {
            dataitem(blP; "RXI Doc") { DataItemLinkReference = Par; DataItemLink = HeadNo = field(No); column(xblP; No) { } }
            dataitem(blM; "RXI Doc") { DataItemLinkReference = Mid; DataItemLink = HeadNo = field(No); column(xblM; No) { } }
            dataitem(blR; "RXI Doc") { DataItemLinkReference = Root; DataItemLink = HeadNo = field(No); column(xblR; No) { } }
            dataitem(Own; "RXI Doc")
            {
                DataItemLinkReference = Par;
                DataItemLink = HeadNo = field(No);
                column(xOwn; No) { }
                dataitem(nO; "RXI Doc") { DataItemLinkReference = Own; DataItemLink = HeadNo = field(No); column(xnO; No) { } }
                dataitem(nP; "RXI Doc") { DataItemLinkReference = Par; DataItemLink = HeadNo = field(No); column(xnP; No) { } }
                dataitem(nM; "RXI Doc") { DataItemLinkReference = Mid; DataItemLink = HeadNo = field(No); column(xnM; No) { } }
                dataitem(nR; "RXI Doc") { DataItemLinkReference = Root; DataItemLink = HeadNo = field(No); column(xnR; No) { } }
            }
        }
    }
}

// W9: the extending app "c" here depends on XApp D, which does not extend the report.
reportextension 98176 "RXI c W9" extends "RXI W9" { dataset { add(Head) { column(c; 1) { } } } trigger OnPreReport() begin T.Add('c'); end; var T: Codeunit "RXI Log"; }
