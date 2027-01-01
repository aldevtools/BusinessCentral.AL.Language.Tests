// Fixtures: a card or list over temporary or database rows. Page names: first letter L list, C card, B card over the
// database table, A card with OnAfterGetRecord, G card with OnAfterGetCurrRecord, E card with a page extension that has
// both triggers, P card with one ListPart. Second letter: S saves (ModifyAllowed default), R refuses (ModifyAllowed =
// false), X records at Close (also InsertAllowed = false). A third letter N: the same page without OnQueryClosePage.
table 95003 "LT CRN Row"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Status; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }

    trigger OnModify()
    var
        L: Codeunit "LT CRN Log";
    begin
        L.Add('TM' + Format("No.") + '=' + Status);
    end;
}

codeunit 95000 "LT CRN Log"
{
    SingleInstance = true;

    var
        T: Text;
        Open_: Boolean;
        OnLast: Boolean;

    procedure Start()
    begin
        T := '';
        Open_ := false;
        OnLast := false;
        ClearLastError();
    end;

    procedure OpenOnLast()
    begin
        OnLast := true;
    end;

    procedure Add(Line: Text)
    begin
        T += Line + '|';
    end;

    procedure Err()
    begin
        if GetLastErrorText() <> '' then
            Add('E ' + GetLastErrorCode() + ': ' + GetLastErrorText());
        ClearLastError();
    end;

    procedure Trace(): Text
    begin
        exit(T);
    end;

    procedure IsOpen(): Boolean
    begin
        exit(Open_);
    end;

    procedure SetOpen(New: Boolean)
    begin
        Open_ := New;
    end;

    procedure After_(IsClose: Boolean)
    begin
        if GetLastErrorText() = '~' then begin
            if IsClose then
                Open_ := false;
        end else
            Add('RAISE ' + GetLastErrorText());
        ClearLastError();
    end;

    procedure Go(var Rec: Record "LT CRN Row")
    begin
        Add('t');
        Rec.Status := 'changed';
        Rec.Modify(true);
    end;

    procedure GoAgain(var Rec: Record "LT CRN Row")
    begin
        Add('t');
        Rec.Status := 'again';
        Rec.Modify(true);
    end;

    procedure GoUnsaved(var Rec: Record "LT CRN Row")
    begin
        Add('t');
        Rec.Status := 'unsaved';
    end;

    procedure GoQuiet()
    begin
        Add('t');
    end;

    procedure Fill(var Rec: Record "LT CRN Row")
    var
        I: Integer;
    begin
        for I := 1 to 3 do begin
            Rec.Init();
            Rec."No." := I;
            Rec.Status := 'new' + Format(I);
            Rec.Insert();
        end;
        if OnLast then
            Rec.FindLast()
        else
            Rec.FindFirst();
    end;

    procedure FillDb()
    var
        Row: Record "LT CRN Row";
    begin
        Row.DeleteAll();
        Fill(Row);
        Commit();
    end;

    procedure Rows(var Row: Record "LT CRN Row")
    var
        S: Text;
    begin
        Row.Reset();
        if Row.FindSet() then
            repeat
                S += Format(Row."No.") + '=' + Row.Status + ' ';
            until Row.Next() = 0;
        Add('rows ' + S);
    end;

    procedure Db()
    var
        Row: Record "LT CRN Row";
        S: Text;
    begin
        if Row.FindSet() then
            repeat
                S += Format(Row."No.") + '=' + Row.Status + ' ';
            until Row.Next() = 0;
        Add('db ' + S);
    end;
}

page 95005 "LT CRN Part"
{
    PageType = ListPart;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No.") { }
                field(Status; Rec.Status) { }
            }
        }
    }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('PR' + Format(Rec."No.")); end;
    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('PC' + Format(Rec."No.")); end;
}

page 95006 "LT CRN LR"
{
    PageType = List;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No.") { }
                field(Status; Rec.Status) { }
                field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
                field(DM; 'dm') { trigger OnDrillDown() begin L.GoAgain(Rec); end; }
                field(DN; 'dn') { trigger OnDrillDown() begin L.GoQuiet(); end; }
                field(DU; 'du') { trigger OnDrillDown() begin L.GoUnsaved(Rec); end; }
                field(AM; V1) { trigger OnAssistEdit() begin L.GoAgain(Rec); end; }
                field(AN; V2) { trigger OnAssistEdit() begin L.GoQuiet(); end; }
                field(AU; V3) { trigger OnAssistEdit() begin L.GoUnsaved(Rec); end; }
                field(KM; V4) { trigger OnLookup(var Text: Text): Boolean begin L.GoAgain(Rec); exit(false); end; }
                field(KN; V5) { trigger OnLookup(var Text: Text): Boolean begin L.GoQuiet(); exit(false); end; }
                field(KU; V6) { trigger OnLookup(var Text: Text): Boolean begin L.GoUnsaved(Rec); exit(false); end; }
            }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";
        V1: Text;
        V2: Text;
        V3: Text;
        V4: Text;
        V5: Text;
        V6: Text;

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95007 "LT CRN CS"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95008 "LT CRN BS"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() begin L.Add('closed' + Format(Rec."No.")); end;
}

page 95009 "LT CRN AS"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GR' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95010 "LT CRN GS"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GC' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95011 "LT CRN ES"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

pageextension 95012 "LT CRN ES Ext" extends "LT CRN ES"
{
    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XR' + Format(Rec."No.")); end;
    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XC' + Format(Rec."No.")); end;
}

page 95013 "LT CRN PS"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
            part(Lines; "LT CRN Part") { }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95014 "LT CRN CR"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
            field(DM; 'dm') { trigger OnDrillDown() begin L.GoAgain(Rec); end; }
            field(DN; 'dn') { trigger OnDrillDown() begin L.GoQuiet(); end; }
            field(DU; 'du') { trigger OnDrillDown() begin L.GoUnsaved(Rec); end; }
            field(AM; V1) { trigger OnAssistEdit() begin L.GoAgain(Rec); end; }
            field(AN; V2) { trigger OnAssistEdit() begin L.GoQuiet(); end; }
            field(AU; V3) { trigger OnAssistEdit() begin L.GoUnsaved(Rec); end; }
            field(KM; V4) { trigger OnLookup(var Text: Text): Boolean begin L.GoAgain(Rec); exit(false); end; }
            field(KN; V5) { trigger OnLookup(var Text: Text): Boolean begin L.GoQuiet(); exit(false); end; }
            field(KU; V6) { trigger OnLookup(var Text: Text): Boolean begin L.GoUnsaved(Rec); exit(false); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";
        V1: Text;
        V2: Text;
        V3: Text;
        V4: Text;
        V5: Text;
        V6: Text;

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95015 "LT CRN BR"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    ModifyAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() begin L.Add('closed' + Format(Rec."No.")); end;
}

page 95016 "LT CRN AR"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GR' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95017 "LT CRN GR"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GC' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95018 "LT CRN ER"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

pageextension 95019 "LT CRN ER Ext" extends "LT CRN ER"
{
    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XR' + Format(Rec."No.")); end;
    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XC' + Format(Rec."No.")); end;
}

page 95020 "LT CRN PR"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
            part(Lines; "LT CRN Part") { }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95021 "LT CRN CX"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    InsertAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95022 "LT CRN BX"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    ModifyAllowed = false;
    InsertAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() begin L.Add('closed' + Format(Rec."No.")); end;
}

page 95023 "LT CRN AX"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    InsertAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GR' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95024 "LT CRN GX"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    InsertAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GC' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95025 "LT CRN EX"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    InsertAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

pageextension 95026 "LT CRN EX Ext" extends "LT CRN EX"
{
    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XR' + Format(Rec."No.")); end;
    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XC' + Format(Rec."No.")); end;
}

page 95027 "LT CRN PX"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    InsertAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
            part(Lines; "LT CRN Part") { }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95028 "LT CRN LRN"
{
    PageType = List;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No.") { }
                field(Status; Rec.Status) { }
                field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
            }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95029 "LT CRN CSN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95030 "LT CRN BSN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnClosePage() begin L.Add('closed' + Format(Rec."No.")); end;
}

page 95031 "LT CRN ASN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GR' + Format(Rec."No.")); end;
    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95032 "LT CRN GSN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GC' + Format(Rec."No.")); end;
    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95033 "LT CRN ESN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

pageextension 95034 "LT CRN ESN Ext" extends "LT CRN ESN"
{
    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XR' + Format(Rec."No.")); end;
    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XC' + Format(Rec."No.")); end;
}

page 95035 "LT CRN PSN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
            part(Lines; "LT CRN Part") { }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95036 "LT CRN CRN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95037 "LT CRN BRN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    ModifyAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnClosePage() begin L.Add('closed' + Format(Rec."No.")); end;
}

page 95038 "LT CRN ARN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GR' + Format(Rec."No.")); end;
    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95039 "LT CRN GRN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GC' + Format(Rec."No.")); end;
    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95040 "LT CRN ERN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

pageextension 95041 "LT CRN ERN Ext" extends "LT CRN ERN"
{
    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XR' + Format(Rec."No.")); end;
    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XC' + Format(Rec."No.")); end;
}

page 95042 "LT CRN PRN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
            part(Lines; "LT CRN Part") { }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95043 "LT CRN CXN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    InsertAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95044 "LT CRN BXN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    ModifyAllowed = false;
    InsertAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnClosePage() begin L.Add('closed' + Format(Rec."No.")); end;
}

page 95045 "LT CRN AXN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    InsertAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GR' + Format(Rec."No.")); end;
    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95046 "LT CRN GXN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    InsertAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GC' + Format(Rec."No.")); end;
    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 95047 "LT CRN EXN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    InsertAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

pageextension 95048 "LT CRN EXN Ext" extends "LT CRN EXN"
{
    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XR' + Format(Rec."No.")); end;
    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XC' + Format(Rec."No.")); end;
}

page 95049 "LT CRN PXN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    InsertAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
            part(Lines; "LT CRN Part") { }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}
