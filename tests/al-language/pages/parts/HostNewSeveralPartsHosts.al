// Fixtures of HostNewSeveralParts.Codeunit.al: the host pages (D0 to D8 and DF are Documents, C0 and CF are Cards) and their list pages.
// local object: which parts the host has and their properties are under test.
// BC versions: 27.5, 28.5, 29.0

page 99210 "HNV D0"
{
    PageType = Document;
    SourceTable = "HNV Host";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(CustCtl; Rec.Cust) { ApplicationArea = All; trigger OnValidate() begin CurrPage.Update(); end; }
            }
            part(Lines; "HNV Lines") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    var
        Log: Codeunit "SH Trace";
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;
}

page 99211 "HNV D1"
{
    PageType = Document;
    SourceTable = "HNV Host";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(CustCtl; Rec.Cust) { ApplicationArea = All; trigger OnValidate() begin CurrPage.Update(); end; }
            }
            part(Lines; "HNV Lines Const") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    var
        Log: Codeunit "SH Trace";
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;
}

page 99212 "HNV D2"
{
    PageType = Document;
    SourceTable = "HNV Host";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(CustCtl; Rec.Cust) { ApplicationArea = All; trigger OnValidate() begin CurrPage.Update(); end; }
            }
            part(Lines; "HNV Lines Sort") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    var
        Log: Codeunit "SH Trace";
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;
}

page 99213 "HNV D3"
{
    PageType = Document;
    SourceTable = "HNV Host";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(CustCtl; Rec.Cust) { ApplicationArea = All; trigger OnValidate() begin CurrPage.Update(); end; }
            }
            part(Lines; "HNV Lines Both") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    var
        Log: Codeunit "SH Trace";
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;
}

page 99214 "HNV D4"
{
    PageType = Document;
    SourceTable = "HNV Host";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(CustCtl; Rec.Cust) { ApplicationArea = All; trigger OnValidate() begin CurrPage.Update(); end; }
            }
            part(Lines; "HNV Lines Const") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Side; "HNV Side List") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    var
        Log: Codeunit "SH Trace";
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;
}

page 99215 "HNV D5"
{
    PageType = Document;
    SourceTable = "HNV Host";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(CustCtl; Rec.Cust) { ApplicationArea = All; trigger OnValidate() begin CurrPage.Update(); end; }
            }
            part(Lines; "HNV Lines") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(Prov; "HNV Prov Card") { ApplicationArea = All; Provider = Lines; SubPageLink = "Host No." = field("Host No."), "Entry No." = field("Line No."); }
        }
    }
    var
        Log: Codeunit "SH Trace";
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;
}

page 99216 "HNV D6"
{
    PageType = Document;
    SourceTable = "HNV Host";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(CustCtl; Rec.Cust) { ApplicationArea = All; trigger OnValidate() begin CurrPage.Update(); end; }
            }
            part(Lines; "HNV Lines") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
            part(Card; "HNV Side Card") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    var
        Log: Codeunit "SH Trace";
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;
}

page 99217 "HNV D7"
{
    PageType = Document;
    SourceTable = "HNV Host";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(CustCtl; Rec.Cust) { ApplicationArea = All; trigger OnValidate() begin CurrPage.Update(); end; }
            }
            part(Lines; "HNV Lines") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
        area(FactBoxes)
        {
            systempart(Notes; Notes) { ApplicationArea = All; }
        }
    }
    var
        Log: Codeunit "SH Trace";
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;
}

page 99218 "HNV D8"
{
    PageType = Document;
    SourceTable = "HNV Host";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(CustCtl; Rec.Cust) { ApplicationArea = All; trigger OnValidate() begin LinesEditable := Rec.Cust <> ''; CurrPage.Update(); end; }
            }
            part(Lines; "HNV Lines") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); Editable = LinesEditable; Enabled = LinesEditable; }
        }
    }
    var
        Log: Codeunit "SH Trace";
        LinesEditable: Boolean;
    trigger OnNewRecord(BelowxRec: Boolean) begin LinesEditable := Rec.Cust <> ''; Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin LinesEditable := Rec.Cust <> ''; Log.Add('C:' + Rec."No."); end;
}

page 99219 "HNV DF"
{
    PageType = Document;
    SourceTable = "HNV Host";
    RefreshOnActivate = true;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(CustCtl; Rec.Cust) { ApplicationArea = All; trigger OnValidate() begin LinesEditable := Rec.Cust <> ''; CurrPage.Update(); end; }
            }
            part(Lines; "HNV Lines Full") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); Editable = LinesEditable; Enabled = LinesEditable; UpdatePropagation = Both; }
        }
        area(FactBoxes)
        {
            part(Side; "HNV Side List") { ApplicationArea = All; UpdatePropagation = Both; SubPageLink = Grp = const(B), "Host No." = field("No."); }
            part(Card; "HNV Side Card") { ApplicationArea = All; SubPageLink = "Host No." = field(Cust); }
            part(Prov; "HNV Prov Card") { ApplicationArea = All; Provider = Lines; SubPageLink = "Host No." = field("Host No."), "Entry No." = field("Line No."); }
            part(Hidden; "HNV Hidden Card") { ApplicationArea = All; Visible = false; SubPageLink = "Host No." = field("No."); }
            systempart(Notes; Notes) { ApplicationArea = All; }
        }
    }
    var
        Log: Codeunit "SH Trace";
        LinesEditable: Boolean;
    trigger OnNewRecord(BelowxRec: Boolean) begin LinesEditable := Rec.Cust <> ''; Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin LinesEditable := Rec.Cust <> ''; Log.Add('C:' + Rec."No."); end;
}

page 99220 "HNV C0"
{
    PageType = Card;
    SourceTable = "HNV Host";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(CustCtl; Rec.Cust) { ApplicationArea = All; trigger OnValidate() begin CurrPage.Update(); end; }
            }
            part(Lines; "HNV Lines") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    var
        Log: Codeunit "SH Trace";
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;
}

page 99221 "HNV CF"
{
    PageType = Card;
    SourceTable = "HNV Host";
    RefreshOnActivate = true;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(CustCtl; Rec.Cust) { ApplicationArea = All; trigger OnValidate() begin LinesEditable := Rec.Cust <> ''; CurrPage.Update(); end; }
            }
            part(Lines; "HNV Lines Full") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); Editable = LinesEditable; Enabled = LinesEditable; UpdatePropagation = Both; }
        }
        area(FactBoxes)
        {
            part(Side; "HNV Side List") { ApplicationArea = All; UpdatePropagation = Both; SubPageLink = Grp = const(B), "Host No." = field("No."); }
            part(Card; "HNV Side Card") { ApplicationArea = All; SubPageLink = "Host No." = field(Cust); }
            part(Prov; "HNV Prov Card") { ApplicationArea = All; Provider = Lines; SubPageLink = "Host No." = field("Host No."), "Entry No." = field("Line No."); }
            part(Hidden; "HNV Hidden Card") { ApplicationArea = All; Visible = false; SubPageLink = "Host No." = field("No."); }
            systempart(Notes; Notes) { ApplicationArea = All; }
        }
    }
    var
        Log: Codeunit "SH Trace";
        LinesEditable: Boolean;
    trigger OnNewRecord(BelowxRec: Boolean) begin LinesEditable := Rec.Cust <> ''; Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin LinesEditable := Rec.Cust <> ''; Log.Add('C:' + Rec."No."); end;
}

page 99222 "HNV L D0" { PageType = List; SourceTable = "HNV Host"; CardPageId = "HNV D0"; layout { area(Content) { repeater(R) { field(NoCtl; Rec."No.") { ApplicationArea = All; } } } } }
page 99223 "HNV L D1" { PageType = List; SourceTable = "HNV Host"; CardPageId = "HNV D1"; layout { area(Content) { repeater(R) { field(NoCtl; Rec."No.") { ApplicationArea = All; } } } } }
page 99224 "HNV L D2" { PageType = List; SourceTable = "HNV Host"; CardPageId = "HNV D2"; layout { area(Content) { repeater(R) { field(NoCtl; Rec."No.") { ApplicationArea = All; } } } } }
page 99225 "HNV L D3" { PageType = List; SourceTable = "HNV Host"; CardPageId = "HNV D3"; layout { area(Content) { repeater(R) { field(NoCtl; Rec."No.") { ApplicationArea = All; } } } } }
page 99226 "HNV L D4" { PageType = List; SourceTable = "HNV Host"; CardPageId = "HNV D4"; layout { area(Content) { repeater(R) { field(NoCtl; Rec."No.") { ApplicationArea = All; } } } } }
page 99227 "HNV L D5" { PageType = List; SourceTable = "HNV Host"; CardPageId = "HNV D5"; layout { area(Content) { repeater(R) { field(NoCtl; Rec."No.") { ApplicationArea = All; } } } } }
page 99228 "HNV L D6" { PageType = List; SourceTable = "HNV Host"; CardPageId = "HNV D6"; layout { area(Content) { repeater(R) { field(NoCtl; Rec."No.") { ApplicationArea = All; } } } } }
page 99229 "HNV L D7" { PageType = List; SourceTable = "HNV Host"; CardPageId = "HNV D7"; layout { area(Content) { repeater(R) { field(NoCtl; Rec."No.") { ApplicationArea = All; } } } } }
page 99240 "HNV L D8" { PageType = List; SourceTable = "HNV Host"; CardPageId = "HNV D8"; layout { area(Content) { repeater(R) { field(NoCtl; Rec."No.") { ApplicationArea = All; } } } } }
page 99241 "HNV L DF" { PageType = List; SourceTable = "HNV Host"; CardPageId = "HNV DF"; layout { area(Content) { repeater(R) { field(NoCtl; Rec."No.") { ApplicationArea = All; } } } } }
page 99242 "HNV L C0" { PageType = List; SourceTable = "HNV Host"; CardPageId = "HNV C0"; layout { area(Content) { repeater(R) { field(NoCtl; Rec."No.") { ApplicationArea = All; } } } } }
page 99243 "HNV L CF" { PageType = List; SourceTable = "HNV Host"; CardPageId = "HNV CF"; layout { area(Content) { repeater(R) { field(NoCtl; Rec."No.") { ApplicationArea = All; } } } } }
