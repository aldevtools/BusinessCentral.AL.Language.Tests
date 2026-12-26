// Fixtures of NoSrcPartHostRows.al: hosts of four page types, each with two parts that have no SourceTable.

codeunit 59412 "LT SLH Trace"
{
    SingleInstance = true;
    var T: Text;
    procedure Reset() begin T := ''; end;
    procedure Add(S: Text) begin T += S + ';'; end;
    procedure Get(): Text begin exit(T); end;
}

table 59412 "LT SLH Head"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Integer) { } field(2; Descr; Text[30]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

page 59410 "LT SLH ListPart"
{
    PageType = ListPart;
    layout { area(Content) { field(V; Global) { ApplicationArea = All; } } }
    var
        Global: Text;
        Trace: Codeunit "LT SLH Trace";
    trigger OnOpenPage() begin Trace.Add('lp.open'); end;
    trigger OnAfterGetRecord() begin Trace.Add('lp.agr'); end;
    trigger OnAfterGetCurrRecord() begin Trace.Add('lp.agcr'); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Trace.Add('lp.qclose'); exit(true); end;
    trigger OnClosePage() begin Trace.Add('lp.close'); end;

    procedure SetV(NewValue: Text) begin Global := NewValue; Trace.Add('lp.setv'); end;
    procedure Refresh() begin CurrPage.Update(false); Trace.Add('lp.refresh'); end;
}

page 59411 "LT SLH CardPart"
{
    PageType = CardPart;
    layout { area(Content) { field(V; Global) { ApplicationArea = All; } } }
    var
        Global: Text;
        Trace: Codeunit "LT SLH Trace";
    trigger OnOpenPage() begin Trace.Add('cp.open'); end;
    trigger OnAfterGetRecord() begin Trace.Add('cp.agr'); end;
    trigger OnAfterGetCurrRecord() begin Trace.Add('cp.agcr'); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Trace.Add('cp.qclose'); exit(true); end;
    trigger OnClosePage() begin Trace.Add('cp.close'); end;

    procedure SetV(NewValue: Text) begin Global := NewValue; Trace.Add('cp.setv'); end;
    procedure Refresh() begin CurrPage.Update(false); Trace.Add('cp.refresh'); end;
}

page 59421 "LT SLH Card"
{
    PageType = Card;
    SourceTable = "LT SLH Head";
    layout { area(Content) {
        field("No."; Rec."No.") { ApplicationArea = All; } field(Descr; Rec.Descr) { ApplicationArea = All; }
        part(LP; "LT SLH ListPart") { ApplicationArea = All; }
        part(CP; "LT SLH CardPart") { ApplicationArea = All; }
    } }
    actions { area(Processing) { action(UpdFalse) { ApplicationArea = All; trigger OnAction() begin CurrPage.Update(false); end; } action(UpdTrue) { ApplicationArea = All; trigger OnAction() begin CurrPage.Update(true); end; } action(LPSet) { ApplicationArea = All; trigger OnAction() begin CurrPage.LP.Page.SetV('fromhost'); end; } action(CPSet) { ApplicationArea = All; trigger OnAction() begin CurrPage.CP.Page.SetV('fromhost'); end; } action(LPRefresh) { ApplicationArea = All; trigger OnAction() begin CurrPage.LP.Page.Refresh(); end; } action(LPUpd) { ApplicationArea = All; trigger OnAction() begin CurrPage.LP.Page.Update(false); end; } } }
    var HostGlobal: Text;
}

page 59422 "LT SLH Document"
{
    PageType = Document;
    SourceTable = "LT SLH Head";
    layout { area(Content) {
        field("No."; Rec."No.") { ApplicationArea = All; } field(Descr; Rec.Descr) { ApplicationArea = All; }
        part(LP; "LT SLH ListPart") { ApplicationArea = All; }
        part(CP; "LT SLH CardPart") { ApplicationArea = All; }
    } }
    actions { area(Processing) { action(UpdFalse) { ApplicationArea = All; trigger OnAction() begin CurrPage.Update(false); end; } action(UpdTrue) { ApplicationArea = All; trigger OnAction() begin CurrPage.Update(true); end; } action(LPSet) { ApplicationArea = All; trigger OnAction() begin CurrPage.LP.Page.SetV('fromhost'); end; } action(CPSet) { ApplicationArea = All; trigger OnAction() begin CurrPage.CP.Page.SetV('fromhost'); end; } action(LPRefresh) { ApplicationArea = All; trigger OnAction() begin CurrPage.LP.Page.Refresh(); end; } action(LPUpd) { ApplicationArea = All; trigger OnAction() begin CurrPage.LP.Page.Update(false); end; } } }
    var HostGlobal: Text;
}

page 59423 "LT SLH List"
{
    PageType = List;
    SourceTable = "LT SLH Head";
    layout { area(Content) {
        repeater(Rep) { field("No."; Rec."No.") { ApplicationArea = All; } field(Descr; Rec.Descr) { ApplicationArea = All; } }
        part(LP; "LT SLH ListPart") { ApplicationArea = All; }
        part(CP; "LT SLH CardPart") { ApplicationArea = All; }
    } }
    actions { area(Processing) { action(UpdFalse) { ApplicationArea = All; trigger OnAction() begin CurrPage.Update(false); end; } action(UpdTrue) { ApplicationArea = All; trigger OnAction() begin CurrPage.Update(true); end; } action(LPSet) { ApplicationArea = All; trigger OnAction() begin CurrPage.LP.Page.SetV('fromhost'); end; } action(CPSet) { ApplicationArea = All; trigger OnAction() begin CurrPage.CP.Page.SetV('fromhost'); end; } action(LPRefresh) { ApplicationArea = All; trigger OnAction() begin CurrPage.LP.Page.Refresh(); end; } action(LPUpd) { ApplicationArea = All; trigger OnAction() begin CurrPage.LP.Page.Update(false); end; } } }
    var HostGlobal: Text;
}

page 59424 "LT SLH Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT SLH Head";
    layout { area(Content) {
        repeater(Rep) { field("No."; Rec."No.") { ApplicationArea = All; } field(Descr; Rec.Descr) { ApplicationArea = All; } }
        part(LP; "LT SLH ListPart") { ApplicationArea = All; }
        part(CP; "LT SLH CardPart") { ApplicationArea = All; }
    } }
    actions { area(Processing) { action(UpdFalse) { ApplicationArea = All; trigger OnAction() begin CurrPage.Update(false); end; } action(UpdTrue) { ApplicationArea = All; trigger OnAction() begin CurrPage.Update(true); end; } action(LPSet) { ApplicationArea = All; trigger OnAction() begin CurrPage.LP.Page.SetV('fromhost'); end; } action(CPSet) { ApplicationArea = All; trigger OnAction() begin CurrPage.CP.Page.SetV('fromhost'); end; } action(LPRefresh) { ApplicationArea = All; trigger OnAction() begin CurrPage.LP.Page.Refresh(); end; } action(LPUpd) { ApplicationArea = All; trigger OnAction() begin CurrPage.LP.Page.Update(false); end; } } }
    var HostGlobal: Text;
}
