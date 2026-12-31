// Host pages of codeunit "HNT Tests". Every host has a key field, a non-key field, one linked part and an action that dumps the part's
// row. "HNT H0" is the control: a Document with part "HNT P0" linked by field("No."). Every other host differs from it in one thing.
// local object: the host page type, its layout, the part's link and properties and the host's actions are under test.

page 77203 "HNT H0"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT P0") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

page 77204 "HNT HP1"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT P1") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

page 77205 "HNT HP2"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT P2") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

// The part control has Editable = false.
page 77206 "HNT HCE"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT P0") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); Editable = false; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

// The part is in the FactBoxes.
page 77207 "HNT HFB"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "HNT P0") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

// The part control's Editable is a variable, set from the log's flag at open.
page 77208 "HNT HEVar"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT P0") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); Editable = PartEditable; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnOpenPage() begin PartEditable := Log.GetFlag(); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
        PartEditable: Boolean;
}

// The part is inside a group with Editable = false.
page 77209 "HNT HGrp"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            group(Grp)
            {
                Editable = false;
                part(Lines; "HNT P0") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

// The part control's Visible is a variable, false until the action ShowAct.
page 77210 "HNT HVVar"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT P0") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); Visible = PartVisible; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
            action(ShowAct) { ApplicationArea = All; trigger OnAction() begin PartVisible := true; CurrPage.Update(false); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
        PartVisible: Boolean;
}

// The part control has the constant Visible = false.
page 77211 "HNT HVis"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT P0") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); Visible = false; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

page 77212 "HNT HPN"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT PN") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

page 77213 "HNT HPS"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT PS") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

page 77214 "HNT LP"
{
    PageType = ListPlus;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT P0") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

page 77215 "HNT List"
{
    PageType = List;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "HNT P0") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

page 77216 "HNT Ws"
{
    PageType = Worksheet;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "HNT P0") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

page 77217 "HNT HConst"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT P0") { ApplicationArea = All; SubPageLink = "Host No." = const('H1'); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

page 77218 "HNT HFilt"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT P0") { ApplicationArea = All; SubPageLink = "Host No." = filter('H*'); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

// Actions that move the host and update the page.
page 77219 "HNT HMove"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT P0") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
            action(NextAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Steps: Integer;
                begin
                    Steps := Rec.Next();
                    Log.Add('next=' + Format(Steps) + '/' + Rec."No.");
                    CurrPage.Update(false);
                end;
            }
            action(LastAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Found: Boolean;
                begin
                    Found := Rec.FindLast();
                    Log.Add('last=' + Format(Found, 0, 9) + '/' + Rec."No.");
                    CurrPage.Update(false);
                end;
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

// Two link entries, field and field.
page 77220 "HNT HL2"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT P0") { ApplicationArea = All; SubPageLink = "Host No." = field("No."), Descr = field(Name); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

// Two link entries, field and const.
page 77221 "HNT HL2C"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT P0") { ApplicationArea = All; SubPageLink = "Host No." = field("No."), Kind = const('A'); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

// Three link entries.
page 77222 "HNT HL3"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT P0") { ApplicationArea = All; SubPageLink = "Host No." = field("No."), Descr = field(Name), Kind = const('A'); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

page 77223 "HNT HFN"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT FN") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

page 77224 "HNT HFC"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT FC") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

page 77225 "HNT HFNC"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT FNC") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

page 77226 "HNT HEN"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT EN") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

page 77227 "HNT HEC"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT EC") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}

page 77228 "HNT HENC"
{
    PageType = Document;
    SourceTable = "HNT Host";
    layout
    {
        area(Content)
        {
            field(NoCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "HNT ENC") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DumpAct) { ApplicationArea = All; trigger OnAction() begin CurrPage.Lines.Page.Dump('proc'); end; }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;

    var
        Log: Codeunit "HNT Log";
}
