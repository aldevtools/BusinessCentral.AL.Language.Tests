// Tests that a page's Boolean OnQueryClosePage, OnInsertRecord and OnModifyRecord answer Yes when nothing states another
// answer: a bare `exit;`, and a named return value read before an assignment (al-runner issue 12341).
// Measured with a standalone app on a local BC before this file was written.
// Fixtures used: Assert (60021), and the table, pages, report and codeunits declared below.

table 96285 "PTA Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 96286 "PTA State"
{
    SingleInstance = true;

    var
        M: Text;
        T: Text;

    procedure Init(NewMode: Text)
    begin
        M := NewMode;
        T := '';
    end;

    procedure Mode(): Text
    begin
        exit(M);
    end;

    procedure Log(S: Text)
    begin
        T += S + ';';
    end;

    procedure LogVar(var B: Boolean)
    begin
        Log(Format(B));
    end;

    procedure Trace(): Text
    begin
        exit(T);
    end;
}

page 96287 "PTA Close"
{
    PageType = Card;
    SourceTable = "PTA Row";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        S: Codeunit "PTA State";
    begin
        S.Log('q');
        case S.Mode() of
            'bare':
                exit;
            'ifbare':
                begin
                    if S.Mode() <> '' then
                        exit;
                    exit(false);
                end;
            'false':
                exit(false);
        end;
    end;
}

page 96288 "PTA Close Base"
{
    PageType = Card;
    SourceTable = "PTA Row";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        S: Codeunit "PTA State";
    begin
        S.Log('q');
        exit;
    end;
}

pageextension 96288 "PTA Close Ext" extends "PTA Close Base"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        S: Codeunit "PTA State";
    begin
        S.Log('eq');
        exit;
    end;
}

report 96289 "PTA Report"
{
    ProcessingOnly = true;
    requestpage
    {
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            S: Codeunit "PTA State";
        begin
            S.Log('q');
            exit;
        end;
    }

    trigger OnPreReport()
    var
        S: Codeunit "PTA State";
    begin
        S.Log('pre');
    end;
}

page 96290 "PTA Value"
{
    PageType = Card;
    SourceTable = "PTA Row";
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        S: Codeunit "PTA State";
    begin
        S.Log('i');
        if S.Mode() = 'bare' then
            exit;
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "PTA State";
    begin
        S.Log('m');
        if S.Mode() = 'bare' then
            exit;
        exit(true);
    end;
}

page 96291 "PTA Only"
{
    PageType = Card;
    SourceTable = "PTA Row";
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        S: Codeunit "PTA State";
    begin
        S.Log('i');
        exit;
    end;

    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "PTA State";
    begin
        S.Log('m');
        exit;
    end;
}

page 96292 "PTA Ext Base"
{
    PageType = Card;
    SourceTable = "PTA Row";
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        S: Codeunit "PTA State";
    begin
        S.Log('i');
        if S.Mode() = 'bare' then
            exit;
        exit(true);
    end;
}

pageextension 96292 "PTA Ext Bare" extends "PTA Ext Base"
{
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        S: Codeunit "PTA State";
    begin
        S.Log('ei');
        if S.Mode() = 'bare' then
            exit;
        exit(true);
    end;
}

page 96293 "PTA Named Base"
{
    PageType = Card;
    SourceTable = "PTA Row";
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }
}

pageextension 96293 "PTA Named Ext" extends "PTA Named Base"
{
    trigger OnInsertRecord(BelowxRec: Boolean) Result: Boolean
    var
        S: Codeunit "PTA State";
    begin
        S.Log('i');
        if S.Mode() = 'read' then
            S.Log(Format(Result));
        if S.Mode() = 'not' then
            Result := not Result;
    end;

    trigger OnModifyRecord() Result: Boolean
    var
        S: Codeunit "PTA State";
    begin
        S.Log('m');
        if S.Mode() = 'read' then
            S.Log(Format(Result));
        if S.Mode() = 'not' then
            Result := not Result;
    end;
}

page 96294 "PTA Named"
{
    PageType = Card;
    SourceTable = "PTA Row";
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean) Result: Boolean
    var
        S: Codeunit "PTA State";
    begin
        S.Log('i');
        case S.Mode() of
            'read':
                S.Log(Format(Result));
            'untaken':
                if S.Mode() = 'zz' then
                    Result := false;
            'self':
                Result := Result;
            'exitread':
                exit(Result);
            'var':
                S.LogVar(Result);
            'not':
                Result := not Result;
        end;
    end;

    trigger OnModifyRecord() Result: Boolean
    var
        S: Codeunit "PTA State";
    begin
        S.Log('m');
        case S.Mode() of
            'read':
                S.Log(Format(Result));
            'untaken':
                if S.Mode() = 'zz' then
                    Result := false;
            'self':
                Result := Result;
            'exitread':
                exit(Result);
            'var':
                S.LogVar(Result);
            'not':
                Result := not Result;
            'clear':
                Clear(Result);
        end;
    end;
}

codeunit 96311 "PTA Trigger Answer Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        S: Codeunit "PTA State";

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure QueryClose_BareExit_Closes()
    var
        P: Page "PTA Close";
    begin
        S.Init('bare');
        Assert.AreEqual(Format(Action::OK), Format(P.RunModal()), 'action');
        Assert.AreEqual('q;', S.Trace(), 'trace');
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure QueryClose_BareExitInIf_Closes()
    var
        P: Page "PTA Close";
    begin
        S.Init('ifbare');
        Assert.AreEqual(Format(Action::OK), Format(P.RunModal()), 'action');
        Assert.AreEqual('q;', S.Trace(), 'trace');
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure QueryClose_ExitFalse_RunsTwiceAndReturnsNone()
    var
        P: Page "PTA Close";
    begin
        S.Init('false');
        Assert.AreEqual(Format(Action::None), Format(P.RunModal()), 'action');
        Assert.AreEqual('q;q;', S.Trace(), 'trace');
    end;

    [ModalPageHandler]
    procedure CloseHandler(var P: TestPage "PTA Close")
    begin
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('CloseExtHandler')]
    procedure QueryClose_BareExitOnPageAndExtension_Closes()
    var
        P: Page "PTA Close Base";
    begin
        S.Init('');
        Assert.AreEqual(Format(Action::OK), Format(P.RunModal()), 'action');
        Assert.AreEqual('q;eq;', S.Trace(), 'trace');
    end;

    [ModalPageHandler]
    procedure CloseExtHandler(var P: TestPage "PTA Close Base")
    begin
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('ReportHandler')]
    procedure QueryClose_BareExitOnRequestPage_RunsTheReport()
    begin
        S.Init('');
        Report.RunModal(Report::"PTA Report", true);
        Assert.AreEqual('q;pre;', S.Trace(), 'trace');
    end;

    [RequestPageHandler]
    procedure ReportHandler(var R: TestRequestPage "PTA Report")
    begin
        R.OK().Invoke();
    end;

    [Test]
    procedure Insert_BareExitBesideValueExit_Saves()
    var
        P: TestPage "PTA Value";
    begin
        Start('bare');
        P.OpenNew();
        P.Id.SetValue(1);
        P.Name.SetValue('b');
        P.Close();
        AssertName('b');
    end;

    [Test]
    procedure Modify_BareExitBesideValueExit_Saves()
    var
        P: TestPage "PTA Value";
    begin
        Start('bare');
        Seed();
        P.OpenEdit();
        P.Name.SetValue('b');
        P.Close();
        AssertName('b');
    end;

    [Test]
    procedure Insert_BareExitOnPageAndExtension_Saves()
    var
        P: TestPage "PTA Ext Base";
    begin
        Start('bare');
        P.OpenNew();
        P.Id.SetValue(1);
        P.Name.SetValue('b');
        P.Close();
        AssertName('b');
        Assert.AreEqual('i;ei;', S.Trace(), 'trace');
    end;

    [Test]
    procedure Insert_OnlyABareExit_Saves()
    var
        P: TestPage "PTA Only";
    begin
        Start('');
        P.OpenNew();
        P.Id.SetValue(1);
        P.Name.SetValue('b');
        P.Close();
        AssertName('b');
    end;

    [Test]
    procedure Modify_OnlyABareExit_Saves()
    var
        P: TestPage "PTA Only";
    begin
        Start('');
        Seed();
        P.OpenEdit();
        P.Name.SetValue('b');
        P.Close();
        AssertName('b');
    end;

    [Test]
    procedure Insert_NamedReadFirstInExtension_ReadsYes()
    var
        P: TestPage "PTA Named Base";
    begin
        Start('read');
        P.OpenNew();
        P.Id.SetValue(1);
        P.Name.SetValue('b');
        P.Close();
        AssertName('b');
        Assert.AreEqual('i;' + Format(true) + ';m;' + Format(true) + ';', S.Trace(), 'trace');
    end;

    [Test]
    procedure Modify_NamedNegatedInExtension_Vetoes()
    var
        P: TestPage "PTA Named Base";
    begin
        Start('not');
        Seed();
        P.OpenEdit();
        P.Name.SetValue('b');
        P.Close();
        AssertName('a');
    end;

    [Test]
    procedure Insert_NamedReadFirst_ReadsYes()
    begin
        InsertNamed('read', Format(true) + ';');
    end;

    [Test]
    procedure Insert_NamedAssignmentNotRun_Saves()
    begin
        InsertNamed('untaken', '');
    end;

    [Test]
    procedure Insert_NamedAssignedItself_Saves()
    begin
        InsertNamed('self', '');
    end;

    [Test]
    procedure Insert_NamedPassedByVar_ReadsYes()
    begin
        InsertNamed('var', Format(true) + ';');
    end;

    [Test]
    procedure Insert_NamedExitWithItself_Saves()
    begin
        InsertNamed('exitread', '');
    end;

    [Test]
    procedure Modify_NamedReadFirst_ReadsYes()
    begin
        ModifyNamed('read', 'b', 'm;' + Format(true) + ';');
    end;

    [Test]
    procedure Modify_NamedNegated_Vetoes()
    begin
        ModifyNamed('not', 'a', 'm;');
    end;

    [Test]
    procedure Modify_NamedCleared_Vetoes()
    begin
        ModifyNamed('clear', 'a', 'm;');
    end;

    [Test]
    procedure Insert_NamedNegated_Vetoes()
    var
        P: TestPage "PTA Named";
    begin
        Start('not');
        Commit();
        P.OpenNew();
        P.Id.SetValue(1);
        asserterror P.Name.SetValue('b');
        AssertNotInserted();
    end;

    [Test]
    procedure Insert_NamedNegatedInExtension_Vetoes()
    var
        P: TestPage "PTA Named Base";
    begin
        Start('not');
        Commit();
        P.OpenNew();
        P.Id.SetValue(1);
        asserterror P.Name.SetValue('b');
        AssertNotInserted();
    end;

    local procedure AssertNotInserted()
    var
        Row: Record "PTA Row";
    begin
        Assert.ExpectedError('Validation error for Field: ');
        Assert.AreEqual(0, Row.Count(), 'rows');
    end;

    local procedure InsertNamed(Mode: Text; Trace: Text)
    var
        P: TestPage "PTA Named";
    begin
        Start(Mode);
        P.OpenNew();
        P.Id.SetValue(1);
        P.Name.SetValue('b');
        P.Close();
        AssertName('b');
        // OnModifyRecord runs too, after the insert.
        Assert.AreEqual('i;' + Trace + 'm;' + Trace, S.Trace(), 'trace');
    end;

    local procedure ModifyNamed(Mode: Text; Name: Text; Trace: Text)
    var
        P: TestPage "PTA Named";
    begin
        Start(Mode);
        Seed();
        P.OpenEdit();
        P.Name.SetValue('b');
        P.Close();
        AssertName(Name);
        Assert.AreEqual(Trace, S.Trace(), 'trace');
    end;

    local procedure Start(Mode: Text)
    var
        Row: Record "PTA Row";
    begin
        Row.DeleteAll();
        S.Init(Mode);
    end;

    local procedure Seed()
    var
        Row: Record "PTA Row";
    begin
        Row.Id := 1;
        Row.Name := 'a';
        Row.Insert();
    end;

    local procedure AssertName(Name: Text)
    var
        Row: Record "PTA Row";
    begin
        Row.Get(1);
        Assert.AreEqual(Name, Row.Name, 'name');
    end;
}
