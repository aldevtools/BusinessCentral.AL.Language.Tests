// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-events
// Scope: in-scope
// Used by: GoneRowRouteTests.al (codeunit "LT GRK Tests"), which holds the description of the cells.
// local object: the pages are what the cells measure (page type, own triggers, page extension, temporary source,
//   SourceTableView) with their subscribers, the codeunits an action runs, and the single-instance log. Only that test
//   codeunit uses the log.
// Page names: N no close code, B own close triggers, X only the close triggers of an extension, S own triggers and
//   subscribers, U own triggers and a subscriber whose codeunit uses `continue`, D a Document with own triggers; a T at
//   the end: temporary source. "V" pages: C logs the read and close triggers, K has OnClosePage and subscribers, X has own
//   triggers, an extension's and subscribers.
// BC versions: 27 to 29 (CI matrix)

table 91182 "LT GRK Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Num; Integer) { }
    }
    keys { key(PK; Id) { } }
}

codeunit 91185 "LT GRK Trace"
{
    SingleInstance = true;

    var
        Log: Text;
        Act: Text;
        Mode: Text;
        Rows: Integer;

    procedure Start(NewAct: Text; NewRows: Integer)
    var
        Row: Record "LT GRK Row";
    begin
        Log := '';
        Mode := '';
        Act := NewAct;
        Rows := NewRows;
        Row.DeleteAll();
        Fill(Row);
    end;

    procedure Fill(var Row: Record "LT GRK Row")
    var
        I: Integer;
    begin
        for I := 1 to Rows do begin
            Row.Id := I;
            Row.Num := 7;
            Row.Insert();
        end;
        if Row.FindFirst() then;
    end;

    procedure Which(): Text
    begin
        exit(Act);
    end;

    // V: the subscriber vetoes. E: it raises. W: the page extension vetoes. Empty: nobody does.
    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;

    procedure Is(Asked: Text): Boolean
    begin
        exit(Mode = Asked);
    end;

    procedure Query(var Row: Record "LT GRK Row"; var AllowClose: Boolean)
    begin
        Add('E.query ' + State(Row));
        if Mode = 'V' then
            AllowClose := false;
        if Mode = 'E' then
            Error('boom');
    end;

    procedure Add(Line: Text)
    begin
        Log += Line + ';';
    end;

    procedure Take(): Text
    begin
        exit(Log);
    end;

    procedure State(var Row: Record "LT GRK Row"): Text
    begin
        exit(Format(Row.Id) + ':' + Format(Row.Num) + ' c' + Format(Row.Count()));
    end;
}

codeunit 91186 "LT GRK Delete"
{
    TableNo = "LT GRK Row";

    trigger OnRun()
    var
        T: Codeunit "LT GRK Trace";
    begin
        T.Add('run ' + T.State(Rec) + ' ' + Format(Rec.IsTemporary(), 0, 9));
        Rec.Delete();
    end;
}

codeunit 91187 "LT GRK Leave"
{
    TableNo = "LT GRK Row";

    trigger OnRun()
    var
        T: Codeunit "LT GRK Trace";
    begin
        T.Add('run ' + T.State(Rec) + ' ' + Format(Rec.IsTemporary(), 0, 9));
        Rec.Num := 8;
        Rec.Modify();
    end;
}

codeunit 91188 "LT GRK Subs"
{
    var
        T: Codeunit "LT GRK Trace";

    [EventSubscriber(ObjectType::Page, Page::"LT GRK S", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryS(var Rec: Record "LT GRK Row"; var AllowClose: Boolean)
    begin
        T.Add('E.query ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRK S", 'OnClosePageEvent', '', false, false)]
    local procedure CloseS(var Rec: Record "LT GRK Row")
    begin
        T.Add('E.close ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRK ST", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryST(var Rec: Record "LT GRK Row"; var AllowClose: Boolean)
    begin
        T.Add('E.query ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRK ST", 'OnClosePageEvent', '', false, false)]
    local procedure CloseST(var Rec: Record "LT GRK Row")
    begin
        T.Add('E.close ' + T.State(Rec));
    end;
}

// This subscriber uses `continue` beside a TryFunction named Continue.
codeunit 91189 "LT GRK Subs No Code"
{
    var
        T: Codeunit "LT GRK Trace";

    [EventSubscriber(ObjectType::Page, Page::"LT GRK U", 'OnClosePageEvent', '', false, false)]
    local procedure CloseU(var Rec: Record "LT GRK Row")
    var
        I: Integer;
    begin
        T.Add('E.close ' + T.State(Rec));
        for I := 1 to 1 do
            if I = 2 then
                continue;
    end;

    [TryFunction]
    local procedure Continue()
    begin
    end;
}

page 91196 "LT GRK N"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRK Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(OutA) { trigger OnAction() begin Rec.Num := 8; Rec.Modify(); end; }
            action(DelR) { RunObject = codeunit "LT GRK Delete"; }
            action(OutR) { RunObject = codeunit "LT GRK Leave"; }
        }
    }
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRK Trace";
}

page 91197 "LT GRK B"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRK Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(OutA) { trigger OnAction() begin Rec.Num := 8; Rec.Modify(); end; }
            action(DelR) { RunObject = codeunit "LT GRK Delete"; }
            action(OutR) { RunObject = codeunit "LT GRK Leave"; }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRK Trace";
}

page 91198 "LT GRK X"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRK Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(OutA) { trigger OnAction() begin Rec.Num := 8; Rec.Modify(); end; }
            action(DelR) { RunObject = codeunit "LT GRK Delete"; }
            action(OutR) { RunObject = codeunit "LT GRK Leave"; }
        }
    }
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRK Trace";
}

pageextension 91180 "LT GRK X Ext" extends "LT GRK X"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin TX.Add('X.query ' + Format(CloseAction) + ' ' + TX.State(Rec)); exit(true); end;
    trigger OnClosePage() begin TX.Add('X.close ' + TX.State(Rec)); end;

    var
        TX: Codeunit "LT GRK Trace";
}

page 91199 "LT GRK S"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRK Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(OutA) { trigger OnAction() begin Rec.Num := 8; Rec.Modify(); end; }
            action(DelR) { RunObject = codeunit "LT GRK Delete"; }
            action(OutR) { RunObject = codeunit "LT GRK Leave"; }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRK Trace";
}

page 91200 "LT GRK U"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRK Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(OutA) { trigger OnAction() begin Rec.Num := 8; Rec.Modify(); end; }
            action(DelR) { RunObject = codeunit "LT GRK Delete"; }
            action(OutR) { RunObject = codeunit "LT GRK Leave"; }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRK Trace";
}

page 91201 "LT GRK D"
{
    PageType = Document;
    ApplicationArea = All;
    SourceTable = "LT GRK Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(OutA) { trigger OnAction() begin Rec.Num := 8; Rec.Modify(); end; }
            action(DelR) { RunObject = codeunit "LT GRK Delete"; }
            action(OutR) { RunObject = codeunit "LT GRK Leave"; }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRK Trace";
}

page 91202 "LT GRK NT"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRK Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(OutA) { trigger OnAction() begin Rec.Num := 8; Rec.Modify(); end; }
            action(DelR) { RunObject = codeunit "LT GRK Delete"; }
            action(OutR) { RunObject = codeunit "LT GRK Leave"; }
        }
    }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRK Trace";
}

page 91203 "LT GRK BT"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRK Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(OutA) { trigger OnAction() begin Rec.Num := 8; Rec.Modify(); end; }
            action(DelR) { RunObject = codeunit "LT GRK Delete"; }
            action(OutR) { RunObject = codeunit "LT GRK Leave"; }
        }
    }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRK Trace";
}

page 91204 "LT GRK XT"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRK Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(OutA) { trigger OnAction() begin Rec.Num := 8; Rec.Modify(); end; }
            action(DelR) { RunObject = codeunit "LT GRK Delete"; }
            action(OutR) { RunObject = codeunit "LT GRK Leave"; }
        }
    }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRK Trace";
}

pageextension 91181 "LT GRK XT Ext" extends "LT GRK XT"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin TX.Add('X.query ' + Format(CloseAction) + ' ' + TX.State(Rec)); exit(true); end;
    trigger OnClosePage() begin TX.Add('X.close ' + TX.State(Rec)); end;

    var
        TX: Codeunit "LT GRK Trace";
}

page 91205 "LT GRK ST"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRK Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(OutA) { trigger OnAction() begin Rec.Num := 8; Rec.Modify(); end; }
            action(DelR) { RunObject = codeunit "LT GRK Delete"; }
            action(OutR) { RunObject = codeunit "LT GRK Leave"; }
        }
    }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRK Trace";
}

page 91206 "LT GRK DT"
{
    PageType = Document;
    ApplicationArea = All;
    SourceTable = "LT GRK Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(OutA) { trigger OnAction() begin Rec.Num := 8; Rec.Modify(); end; }
            action(DelR) { RunObject = codeunit "LT GRK Delete"; }
            action(OutR) { RunObject = codeunit "LT GRK Leave"; }
        }
    }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRK Trace";
}

codeunit 91190 "LT GRK V Delete All"
{
    trigger OnRun()
    var
        Row: Record "LT GRK Row";
    begin
        Row.DeleteAll();
    end;
}

codeunit 91191 "LT GRK V Delete Other"
{
    TableNo = "LT GRK Row";

    trigger OnRun()
    var
        Row: Record "LT GRK Row";
    begin
        Row.Get(Rec.Id);
        Row.Delete();
    end;
}

page 91207 "LT GRK V C"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRK Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(DelU) { trigger OnAction() begin Rec.Delete(); CurrPage.Update(false); end; }
            action(DelR) { RunObject = codeunit "LT GRK Delete"; }
            action(AllR) { RunObject = codeunit "LT GRK V Delete All"; }
            action(OthR) { RunObject = codeunit "LT GRK V Delete Other"; }
        }
    }
    trigger OnAfterGetRecord() begin T.Add('agr ' + Format(Rec.Id)); end;
    trigger OnAfterGetCurrRecord() begin T.Add('agcr ' + Format(Rec.Id)); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;

    var
        T: Codeunit "LT GRK Trace";
}

page 91208 "LT GRK V CT"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRK Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(DelU) { trigger OnAction() begin Rec.Delete(); CurrPage.Update(false); end; }
            action(DelR) { RunObject = codeunit "LT GRK Delete"; }
        }
    }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    trigger OnAfterGetRecord() begin T.Add('agr ' + Format(Rec.Id)); end;
    trigger OnAfterGetCurrRecord() begin T.Add('agcr ' + Format(Rec.Id)); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;

    var
        T: Codeunit "LT GRK Trace";
}

page 91209 "LT GRK V K"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRK Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(DelR) { RunObject = codeunit "LT GRK Delete"; }
        }
    }
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;

    var
        T: Codeunit "LT GRK Trace";
}

page 91210 "LT GRK V KT"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRK Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(DelR) { RunObject = codeunit "LT GRK Delete"; }
        }
    }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;

    var
        T: Codeunit "LT GRK Trace";
}

page 91211 "LT GRK V X"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRK Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(DelR) { RunObject = codeunit "LT GRK Delete"; }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;

    var
        T: Codeunit "LT GRK Trace";
}

pageextension 91182 "LT GRK V X Ext" extends "LT GRK V X"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin TX.Add('X.query ' + Format(CloseAction) + ' ' + TX.State(Rec)); exit(not TX.Is('W')); end;
    trigger OnClosePage() begin TX.Add('X.close ' + TX.State(Rec)); end;

    var
        TX: Codeunit "LT GRK Trace";
}

codeunit 91192 "LT GRK V Subs"
{
    var
        T: Codeunit "LT GRK Trace";

    [EventSubscriber(ObjectType::Page, Page::"LT GRK V K", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryK(var Rec: Record "LT GRK Row"; var AllowClose: Boolean) begin T.Query(Rec, AllowClose); end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRK V K", 'OnClosePageEvent', '', false, false)]
    local procedure CloseK(var Rec: Record "LT GRK Row") begin T.Add('E.close ' + T.State(Rec)); end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRK V KT", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryKT(var Rec: Record "LT GRK Row"; var AllowClose: Boolean) begin T.Query(Rec, AllowClose); end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRK V KT", 'OnClosePageEvent', '', false, false)]
    local procedure CloseKT(var Rec: Record "LT GRK Row") begin T.Add('E.close ' + T.State(Rec)); end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRK V X", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryX(var Rec: Record "LT GRK Row"; var AllowClose: Boolean) begin T.Query(Rec, AllowClose); end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRK V X", 'OnClosePageEvent', '', false, false)]
    local procedure CloseX(var Rec: Record "LT GRK Row") begin T.Add('E.close ' + T.State(Rec)); end;
}
