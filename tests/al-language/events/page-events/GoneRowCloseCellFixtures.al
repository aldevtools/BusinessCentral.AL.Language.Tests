// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-events
// Scope: in-scope
// Used by: GoneRowCloseCellTests.al (codeunit "LT GRC Tests"), which holds the description of the cells.
// local object: the pages are what the cells measure (page type, own triggers, temporary source, SourceTableView) with their
//   subscribers, the codeunits an action runs, and the single-instance log. Only that one test codeunit uses the log.
// Page names: N no close code, B own close triggers, S own triggers and subscribers, D a Document with own triggers; a T at
//   the end: temporary source. "V" pages: C logs the read and close triggers, K has OnClosePage and subscribers, X has own
//   triggers, an extension's and subscribers.
// BC versions: 27 to 29 (CI matrix)

table 91580 "LT GRC Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Num; Integer) { }
    }
    keys { key(PK; Id) { } }
}

codeunit 91580 "LT GRC Trace"
{
    SingleInstance = true;

    var
        Log: Text;
        Act: Text;
        Mode: Text;
        Rows: Integer;

    procedure Start(NewAct: Text; NewRows: Integer)
    var
        Row: Record "LT GRC Row";
    begin
        Log := '';
        Mode := '';
        Act := NewAct;
        Rows := NewRows;
        Row.DeleteAll();
        Fill(Row);
    end;

    procedure Fill(var Row: Record "LT GRC Row")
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

    procedure Query(var Row: Record "LT GRC Row"; var AllowClose: Boolean)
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

    procedure State(var Row: Record "LT GRC Row"): Text
    begin
        exit(Format(Row.Id) + ':' + Format(Row.Num) + ' c' + Format(Row.Count()));
    end;
}

codeunit 91581 "LT GRC Delete"
{
    TableNo = "LT GRC Row";

    trigger OnRun()
    var
        T: Codeunit "LT GRC Trace";
    begin
        T.Add('run ' + T.State(Rec) + ' ' + Format(Rec.IsTemporary(), 0, 9));
        Rec.Delete();
    end;
}

codeunit 91582 "LT GRC Leave"
{
    TableNo = "LT GRC Row";

    trigger OnRun()
    var
        T: Codeunit "LT GRC Trace";
    begin
        T.Add('run ' + T.State(Rec) + ' ' + Format(Rec.IsTemporary(), 0, 9));
        Rec.Num := 8;
        Rec.Modify();
    end;
}

codeunit 91583 "LT GRC Subs"
{
    var
        T: Codeunit "LT GRC Trace";

    [EventSubscriber(ObjectType::Page, Page::"LT GRC S", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryS(var Rec: Record "LT GRC Row"; var AllowClose: Boolean)
    begin
        T.Add('E.query ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRC S", 'OnClosePageEvent', '', false, false)]
    local procedure CloseS(var Rec: Record "LT GRC Row")
    begin
        T.Add('E.close ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRC ST", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryST(var Rec: Record "LT GRC Row"; var AllowClose: Boolean)
    begin
        T.Add('E.query ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRC ST", 'OnClosePageEvent', '', false, false)]
    local procedure CloseST(var Rec: Record "LT GRC Row")
    begin
        T.Add('E.close ' + T.State(Rec));
    end;
}

codeunit 91584 "LT GRC V Delete All"
{
    trigger OnRun()
    var
        Row: Record "LT GRC Row";
    begin
        Row.DeleteAll();
    end;
}

codeunit 91585 "LT GRC V Delete Other"
{
    TableNo = "LT GRC Row";

    trigger OnRun()
    var
        Row: Record "LT GRC Row";
    begin
        Row.Get(Rec.Id);
        Row.Delete();
    end;
}

codeunit 91586 "LT GRC V Subs"
{
    var
        T: Codeunit "LT GRC Trace";

    [EventSubscriber(ObjectType::Page, Page::"LT GRC V K", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryK(var Rec: Record "LT GRC Row"; var AllowClose: Boolean) begin T.Query(Rec, AllowClose); end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRC V K", 'OnClosePageEvent', '', false, false)]
    local procedure CloseK(var Rec: Record "LT GRC Row") begin T.Add('E.close ' + T.State(Rec)); end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRC V KT", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryKT(var Rec: Record "LT GRC Row"; var AllowClose: Boolean) begin T.Query(Rec, AllowClose); end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRC V KT", 'OnClosePageEvent', '', false, false)]
    local procedure CloseKT(var Rec: Record "LT GRC Row") begin T.Add('E.close ' + T.State(Rec)); end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRC V X", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryX(var Rec: Record "LT GRC Row"; var AllowClose: Boolean) begin T.Query(Rec, AllowClose); end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRC V X", 'OnClosePageEvent', '', false, false)]
    local procedure CloseX(var Rec: Record "LT GRC Row") begin T.Add('E.close ' + T.State(Rec)); end;
}

page 91580 "LT GRC N"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRC Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(OutA) { trigger OnAction() begin Rec.Num := 8; Rec.Modify(); end; }
            action(DelR) { RunObject = codeunit "LT GRC Delete"; }
            action(OutR) { RunObject = codeunit "LT GRC Leave"; }
        }
    }
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRC Trace";
}

page 91581 "LT GRC B"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRC Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(OutA) { trigger OnAction() begin Rec.Num := 8; Rec.Modify(); end; }
            action(DelR) { RunObject = codeunit "LT GRC Delete"; }
            action(OutR) { RunObject = codeunit "LT GRC Leave"; }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRC Trace";
}

page 91582 "LT GRC S"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRC Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(OutA) { trigger OnAction() begin Rec.Num := 8; Rec.Modify(); end; }
            action(DelR) { RunObject = codeunit "LT GRC Delete"; }
            action(OutR) { RunObject = codeunit "LT GRC Leave"; }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRC Trace";
}

page 91583 "LT GRC D"
{
    PageType = Document;
    ApplicationArea = All;
    SourceTable = "LT GRC Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(OutA) { trigger OnAction() begin Rec.Num := 8; Rec.Modify(); end; }
            action(DelR) { RunObject = codeunit "LT GRC Delete"; }
            action(OutR) { RunObject = codeunit "LT GRC Leave"; }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRC Trace";
}

page 91584 "LT GRC NT"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRC Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(OutA) { trigger OnAction() begin Rec.Num := 8; Rec.Modify(); end; }
            action(DelR) { RunObject = codeunit "LT GRC Delete"; }
            action(OutR) { RunObject = codeunit "LT GRC Leave"; }
        }
    }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRC Trace";
}

page 91585 "LT GRC BT"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRC Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(OutA) { trigger OnAction() begin Rec.Num := 8; Rec.Modify(); end; }
            action(DelR) { RunObject = codeunit "LT GRC Delete"; }
            action(OutR) { RunObject = codeunit "LT GRC Leave"; }
        }
    }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRC Trace";
}

page 91586 "LT GRC ST"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRC Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(OutA) { trigger OnAction() begin Rec.Num := 8; Rec.Modify(); end; }
            action(DelR) { RunObject = codeunit "LT GRC Delete"; }
            action(OutR) { RunObject = codeunit "LT GRC Leave"; }
        }
    }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRC Trace";
}

page 91587 "LT GRC DT"
{
    PageType = Document;
    ApplicationArea = All;
    SourceTable = "LT GRC Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(OutA) { trigger OnAction() begin Rec.Num := 8; Rec.Modify(); end; }
            action(DelR) { RunObject = codeunit "LT GRC Delete"; }
            action(OutR) { RunObject = codeunit "LT GRC Leave"; }
        }
    }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRC Trace";
}

page 91588 "LT GRC V C"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRC Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(DelU) { trigger OnAction() begin Rec.Delete(); CurrPage.Update(false); end; }
            action(DelR) { RunObject = codeunit "LT GRC Delete"; }
            action(AllR) { RunObject = codeunit "LT GRC V Delete All"; }
            action(OthR) { RunObject = codeunit "LT GRC V Delete Other"; }
        }
    }
    trigger OnAfterGetRecord() begin T.Add('agr ' + Format(Rec.Id)); end;
    trigger OnAfterGetCurrRecord() begin T.Add('agcr ' + Format(Rec.Id)); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;

    var
        T: Codeunit "LT GRC Trace";
}

page 91589 "LT GRC V CT"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRC Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(DelU) { trigger OnAction() begin Rec.Delete(); CurrPage.Update(false); end; }
            action(DelR) { RunObject = codeunit "LT GRC Delete"; }
        }
    }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    trigger OnAfterGetRecord() begin T.Add('agr ' + Format(Rec.Id)); end;
    trigger OnAfterGetCurrRecord() begin T.Add('agcr ' + Format(Rec.Id)); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;

    var
        T: Codeunit "LT GRC Trace";
}

page 91590 "LT GRC V K"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRC Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(DelR) { RunObject = codeunit "LT GRC Delete"; }
        }
    }
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;

    var
        T: Codeunit "LT GRC Trace";
}

page 91591 "LT GRC V KT"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRC Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(DelR) { RunObject = codeunit "LT GRC Delete"; }
        }
    }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;

    var
        T: Codeunit "LT GRC Trace";
}

page 91592 "LT GRC V X"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRC Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Rec.Delete(); end; }
            action(DelR) { RunObject = codeunit "LT GRC Delete"; }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;

    var
        T: Codeunit "LT GRC Trace";
}

pageextension 91580 "LT GRC V X Ext" extends "LT GRC V X"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin TX.Add('X.query ' + Format(CloseAction) + ' ' + TX.State(Rec)); exit(not TX.Is('W')); end;
    trigger OnClosePage() begin TX.Add('X.close ' + TX.State(Rec)); end;

    var
        TX: Codeunit "LT GRC Trace";
}
