// Cross-app fixture for al-runner issue 10582. The reports are in tests/al-language-xapp-a/R10582XaReportExtPageLinkOrder.al.
// This app owns the first of the two extensions of the "RXI A .." reports (XApp C has the second and depends on this app);
// the object ids of its extensions are above XApp C's for the "Lo" reports and below them for the "Hi" reports.
reportextension 98811 "RXI D LoNN" extends "RXI A LoNN" { dataset { add(Head) { column(C1; 11) { } } addlast(Head) { dataitem(I1; Integer) { DataItemTableView = where(Number = const(1)); column(N1; Number) { } trigger OnAfterGetRecord() begin T.Add('i1'); end; } } } trigger OnPreReport() begin T.Add('pre1'); end; var T: Codeunit "RXI A Log"; }
reportextension 98812 "RXI D LoBN" extends "RXI A LoBN" { dataset { add(Head) { column(C1; 11) { } } addlast(Head) { dataitem(I1; Integer) { DataItemTableView = where(Number = const(1)); column(N1; Number) { } trigger OnAfterGetRecord() begin T.Add('i1'); end; } } } requestpage { layout { addlast(Content) { field(F1; V1) { ApplicationArea = All; } } } trigger OnOpenPage() begin T.Add('open1'); end; } trigger OnPreReport() begin T.Add('pre1'); end; var T: Codeunit "RXI A Log"; V1: Integer; }
reportextension 98813 "RXI D LoDN" extends "RXI A LoDN" { dataset { add(Head) { column(C1; 11) { } } addlast(Head) { dataitem(I1; Integer) { DataItemTableView = where(Number = const(1)); column(N1; Number) { } trigger OnAfterGetRecord() begin T.Add('i1'); end; } } } trigger OnPreReport() begin T.Add('pre1'); end; var T: Codeunit "RXI A Log"; }
reportextension 98814 "RXI D LoBB" extends "RXI A LoBB" { dataset { add(Head) { column(C1; 11) { } } addlast(Head) { dataitem(I1; Integer) { DataItemTableView = where(Number = const(1)); column(N1; Number) { } trigger OnAfterGetRecord() begin T.Add('i1'); end; } } } requestpage { layout { addlast(Content) { field(F1; V1) { ApplicationArea = All; } } } trigger OnOpenPage() begin T.Add('open1'); end; } trigger OnPreReport() begin T.Add('pre1'); end; var T: Codeunit "RXI A Log"; V1: Integer; }
reportextension 52516 "RXI D HiNN" extends "RXI A HiNN" { dataset { add(Head) { column(C1; 11) { } } addlast(Head) { dataitem(I1; Integer) { DataItemTableView = where(Number = const(1)); column(N1; Number) { } trigger OnAfterGetRecord() begin T.Add('i1'); end; } } } trigger OnPreReport() begin T.Add('pre1'); end; var T: Codeunit "RXI A Log"; }
reportextension 52517 "RXI D HiBN" extends "RXI A HiBN" { dataset { add(Head) { column(C1; 11) { } } addlast(Head) { dataitem(I1; Integer) { DataItemTableView = where(Number = const(1)); column(N1; Number) { } trigger OnAfterGetRecord() begin T.Add('i1'); end; } } } requestpage { layout { addlast(Content) { field(F1; V1) { ApplicationArea = All; } } } trigger OnOpenPage() begin T.Add('open1'); end; } trigger OnPreReport() begin T.Add('pre1'); end; var T: Codeunit "RXI A Log"; V1: Integer; }
reportextension 52518 "RXI D HiDN" extends "RXI A HiDN" { dataset { add(Head) { column(C1; 11) { } } addlast(Head) { dataitem(I1; Integer) { DataItemTableView = where(Number = const(1)); column(N1; Number) { } trigger OnAfterGetRecord() begin T.Add('i1'); end; } } } trigger OnPreReport() begin T.Add('pre1'); end; var T: Codeunit "RXI A Log"; }
reportextension 52519 "RXI D HiBB" extends "RXI A HiBB" { dataset { add(Head) { column(C1; 11) { } } addlast(Head) { dataitem(I1; Integer) { DataItemTableView = where(Number = const(1)); column(N1; Number) { } trigger OnAfterGetRecord() begin T.Add('i1'); end; } } } requestpage { layout { addlast(Content) { field(F1; V1) { ApplicationArea = All; } } } trigger OnOpenPage() begin T.Add('open1'); end; } trigger OnPreReport() begin T.Add('pre1'); end; var T: Codeunit "RXI A Log"; V1: Integer; }
reportextension 98815 "RXI D Ind" extends "RXI A Ind" { dataset { add(Head) { column(C2; 22) { } } addlast(Head) { dataitem(I2; Integer) { DataItemTableView = where(Number = const(1)); column(N2; Number) { } trigger OnAfterGetRecord() begin T.Add('i2'); end; } } } trigger OnPreReport() begin T.Add('pre2'); end; var T: Codeunit "RXI A Log"; }
reportextension 98816 "RXI D One" extends "RXI A One" { dataset { add(Head) { column(C1; 11) { } } addlast(Head) { dataitem(I1; Integer) { DataItemTableView = where(Number = const(1)); column(N1; Number) { } trigger OnAfterGetRecord() begin T.Add('i1'); end; } } } trigger OnPreReport() begin T.Add('pre1'); end; var T: Codeunit "RXI A Log"; }
reportextension 98817 "RXI D OneP" extends "RXI A OneP" { dataset { add(Head) { column(C1; 11) { } } addlast(Head) { dataitem(I1; Integer) { DataItemTableView = where(Number = const(1)); column(N1; Number) { } trigger OnAfterGetRecord() begin T.Add('i1'); end; } } } requestpage { layout { addlast(Content) { field(F1; V1) { ApplicationArea = All; } } } trigger OnOpenPage() begin T.Add('open1'); end; } trigger OnPreReport() begin T.Add('pre1'); end; var T: Codeunit "RXI A Log"; V1: Integer; }

reportextension 98818 "RXI D B1" extends "RXI B1"
{
    dataset
    {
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

// B2: the same items are added by XApp C; this app adds only the item F0, which XApp C also uses.
reportextension 98819 "RXI D B2 Owner" extends "RXI B2" { dataset { addlast(Root) { dataitem(F0; Integer) { DataItemTableView = where(Number = const(1)); column(xF0; Number) { } } } } }

// C: owner and consumer in this app; the owner has the lower object id.
reportextension 54175 "RXI D C1 Owner" extends "RXI C1" { dataset { addafter(Line) { dataitem(Itm; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(N; Number) { } trigger OnAfterGetRecord() begin T.Add('o' + Format(Itm.Number)); end; } } } trigger OnPreReport() begin T.Add('preO'); end; var T: Codeunit "RXI Log"; }
reportextension 54176 "RXI D C1 Cons" extends "RXI C1" { dataset { add(Itm) { column(C; Itm.Number * 10) { } } modify(Itm) { trigger OnBeforeAfterGetRecord() begin T.Add('c' + Format(Itm.Number)); end; trigger OnAfterAfterGetRecord() begin T.Add('d' + Format(Itm.Number)); end; } } trigger OnPreReport() begin T.Add('preC'); end; var T: Codeunit "RXI Log"; }
reportextension 54177 "RXI D C3 Owner" extends "RXI C3" { dataset { addafter(Line) { dataitem(Itm; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(N; Number) { } trigger OnAfterGetRecord() begin T.Add('o' + Format(Itm.Number)); end; } } } trigger OnPreReport() begin T.Add('preO'); end; var T: Codeunit "RXI Log"; }
reportextension 54178 "RXI D C3 Cons" extends "RXI C3" { dataset { addafter(Itm) { dataitem(Nx; Integer) { DataItemTableView = where(Number = const(1)); column(NX; Number) { } trigger OnAfterGetRecord() begin T.Add('n'); end; } } } trigger OnPreReport() begin T.Add('preC'); end; var T: Codeunit "RXI Log"; }
reportextension 54179 "RXI D C5 Owner" extends "RXI C5" { dataset { addafter(Line) { dataitem(Itm; "RXI Doc") { DataItemTableView = where(HeadNo = const(0)); column(N; No) { } trigger OnAfterGetRecord() begin T.Add('o' + Format(Itm.No)); end; } } } trigger OnPreReport() begin T.Add('preO'); end; var T: Codeunit "RXI Log"; }
reportextension 98805 "RXI D C5 Cons" extends "RXI C5" { dataset { addlast(Itm) { dataitem(Sub; "RXI Doc") { DataItemLinkReference = Itm; DataItemLink = HeadNo = field(No); column(S; No) { } trigger OnAfterGetRecord() begin T.Add('s' + Format(Sub.No)); end; } } } trigger OnPreReport() begin T.Add('preC'); end; var T: Codeunit "RXI Log"; }

// W: order. This app is the extending app "a".
reportextension 52520 "RXI a W1" extends "RXI W1" { dataset { add(Head) { column(a; 1) { } } } trigger OnPreReport() begin T.Add('a'); end; var T: Codeunit "RXI Log"; }
reportextension 52521 "RXI a W2" extends "RXI W2" { dataset { add(Head) { column(a; 1) { } } } trigger OnPreReport() begin T.Add('a'); end; var T: Codeunit "RXI Log"; }
reportextension 52522 "RXI a W3" extends "RXI W3" { dataset { add(Head) { column(a; 1) { } } } trigger OnPreReport() begin T.Add('a'); end; var T: Codeunit "RXI Log"; }
reportextension 52523 "RXI a W4" extends "RXI W4" { dataset { add(Head) { column(a; 1) { } } } trigger OnPreReport() begin T.Add('a'); end; var T: Codeunit "RXI Log"; }
reportextension 52524 "RXI a W5" extends "RXI W5" { dataset { add(Head) { column(a; 1) { } } } trigger OnPreReport() begin T.Add('a'); end; var T: Codeunit "RXI Log"; }
reportextension 52525 "RXI a W6" extends "RXI W6" { dataset { add(Head) { column(a; 1) { } } } trigger OnPreReport() begin T.Add('a'); end; var T: Codeunit "RXI Log"; }
