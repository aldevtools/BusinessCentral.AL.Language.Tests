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

    // Writes another row than the page's current one.
    procedure Touch(S: Text)
    var
        Row: Record "PTA Log Row";
    begin
        Log(S);
        Row.Get('R1');
        Row.Name := 'cu';
        Row.Modify();
    end;
}

// The cases below: what a page does after a record trigger's `exit(false)` that did not run.
table 96340 "PTA Log Row"
{
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnInsert()
    var
        S: Codeunit "PTA State";
    begin
        S.Log('T-ins ' + Rec."Code" + ' ' + Rec.Name);
    end;

    trigger OnModify()
    var
        S: Codeunit "PTA State";
    begin
        S.Log('T-mod ' + Rec."Code" + ' ' + Rec.Name);
    end;
}

page 96346 "PTA Cond Card"
{
    PageType = Card;
    SourceTable = "PTA Log Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I ' + Rec."Code" + ' ' + Rec.Name);
        if Blocked then
            exit(false);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M ' + Rec."Code" + ' ' + Rec.Name);
        if Blocked then
            exit(false);
    end;

    var
        S: Codeunit "PTA State";
        Blocked: Boolean;
}

page 96341 "PTA Cond List"
{
    PageType = List;
    SourceTable = "PTA Log Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M ' + Rec."Code" + ' ' + Rec.Name);
        if Blocked then
            exit(false);
    end;

    var
        S: Codeunit "PTA State";
        Blocked: Boolean;
}

page 96342 "PTA Cond Act Card"
{
    PageType = Card;
    SourceTable = "PTA Log Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M ' + Rec."Code" + ' ' + Rec.Name);
        if Blocked then
            exit(false);
    end;

    var
        S: Codeunit "PTA State";
        Blocked: Boolean;
}

page 96343 "PTA Self Card"
{
    PageType = Card;
    SourceTable = "PTA Log Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I ' + Rec."Code" + ' ' + Rec.Name);
        Rec.Insert();
        if Blocked then
            exit(false);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M ' + Rec."Code" + ' ' + Rec.Name);
        if Blocked then
            exit(false);
    end;

    var
        S: Codeunit "PTA State";
        Blocked: Boolean;
}

page 96344 "PTA Side Card"
{
    PageType = Card;
    SourceTable = "PTA Log Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I ' + Rec."Code" + ' ' + Rec.Name);
        if Touch() then
            exit(false);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M ' + Rec."Code" + ' ' + Rec.Name);
        if Touch() then
            exit(false);
    end;

    local procedure Touch(): Boolean
    begin
        Rec.Name := 'touched';
        exit(Blocked);
    end;

    var
        S: Codeunit "PTA State";
        Blocked: Boolean;
}

page 96345 "PTA Other Row Card"
{
    PageType = Card;
    SourceTable = "PTA Log Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        S.Touch('M ' + Rec."Code" + ' ' + Rec.Name);
        if Blocked then
            exit(false);
    end;

    var
        S: Codeunit "PTA State";
        Blocked: Boolean;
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

// The named return value negated through a second variable ('via') and in the exit statement ('exitnot').
page 96301 "PTA Named No"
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
        B: Boolean;
    begin
        S.Log('i');
        case S.Mode() of
            'via':
                begin
                    B := Result;
                    Result := not B;
                end;
            'exitnot':
                exit(not Result);
        end;
    end;

    trigger OnModifyRecord() Result: Boolean
    var
        S: Codeunit "PTA State";
        B: Boolean;
    begin
        S.Log('m');
        case S.Mode() of
            'via':
                begin
                    B := Result;
                    Result := not B;
                end;
            'exitnot':
                exit(not Result);
        end;
    end;
}

page 96302 "PTA Close Via"
{
    PageType = Card;
    SourceTable = "PTA Row";
    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action) Result: Boolean
    var
        S: Codeunit "PTA State";
        B: Boolean;
    begin
        S.Log('q');
        if S.Mode() = 'exitnot' then
            exit(not Result);
        B := Result;
        Result := not B;
    end;

    trigger OnClosePage()
    var
        S: Codeunit "PTA State";
    begin
        S.Log('c');
    end;
}

page 96303 "PTA Insert Yes Card"
{
    PageType = Card;
    SourceTable = "PTA Log Row";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I ' + Rec."Code" + ' ' + Rec.Name);
        Rec.Name := 'by insert';
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M ' + Rec."Code" + ' ' + Rec.Name);
        if Blocked then
            exit(false);
    end;

    var
        S: Codeunit "PTA State";
        Blocked: Boolean;
}

page 96304 "PTA Mode Card"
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

    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "PTA State";
        Other: Record "PTA Row";
    begin
        S.Log('M ' + Rec.Name);
        case S.Mode() of
            'false':
                exit(false);
            'other':
                begin
                    Other.Get(2);
                    Rec := Other;
                end;
            'true':
                exit(true);
            'field':
                Rec.Name := 'trig';
        end;
    end;
}

page 96305 "PTA Mode Arg Card"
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

    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "PTA State";
        Other: Record "PTA Row";
    begin
        // Modify() saves the row while the argument is evaluated.
        S.Log('M ' + Format(Rec.Modify()));
        case S.Mode() of
            'false':
                exit(false);
            'other':
                begin
                    Other.Get(2);
                    Rec := Other;
                end;
            'true':
                exit(true);
        end;
    end;
}

// The pages below veto the insert and the modify with `Result := false`.
page 96295 "PTA Veto List"
{
    PageType = List;
    SourceTable = "PTA Row";
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean) Result: Boolean
    begin
        Result := false;
    end;

    trigger OnModifyRecord() Result: Boolean
    begin
        Result := false;
    end;
}

page 96297 "PTA Veto Part"
{
    PageType = ListPart;
    SourceTable = "PTA Row";
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean) Result: Boolean
    begin
        Result := false;
    end;

    trigger OnModifyRecord() Result: Boolean
    begin
        Result := false;
    end;
}

page 96298 "PTA Veto Host"
{
    PageType = Card;
    SourceTable = "PTA Log Row";
    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            part(Lines; "PTA Veto Part") { ApplicationArea = All; }
        }
    }
}

page 96299 "PTA Veto Temp Card"
{
    PageType = Card;
    SourceTable = "PTA Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Id := 2;
        Rec.Name := 'a';
        Rec.Insert();
        Rec.Id := 3;
        Rec.Insert();
        Rec.FindFirst();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean) Result: Boolean
    begin
        Result := false;
    end;
}

page 96300 "PTA Veto Card"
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
    begin
        Result := false;
    end;

    trigger OnModifyRecord() Result: Boolean
    begin
        Result := false;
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

    [Test]
    procedure CondModifyOnlyRowNext()
    var
        P: TestPage "PTA Cond Card";
        Row: Record "PTA Log Row";
    begin
        LogSetup();
        Row.Get('R2');
        Row.Delete();
        Commit();
        P.OpenEdit();
        P.GoToKey('R1');
        P.Name.SetValue('edited');
        P.Next();
        P.Close();
        AssertOutcome('M R1 edited;T-mod R1 edited;', 'R1=edited (1 rows)');
    end;

    [Test]
    procedure CondListModifyNext()
    var
        P: TestPage "PTA Cond List";
    begin
        LogSetup();
        P.OpenEdit();
        P.GoToKey('R1');
        P.Name.SetValue('edited');
        P.Next();
        P.Close();
        AssertOutcome('M R1 edited;T-mod R1 edited;', 'R1=edited R2=second (2 rows)');
    end;

    [Test]
    procedure SideCondEdit()
    var
        P: TestPage "PTA Side Card";
    begin
        LogSetup();
        P.OpenEdit();
        P.GoToKey('R1');
        P.Name.SetValue('edited');
        P.Close();
        AssertOutcome('M R1 edited;T-mod R1 touched;', 'R1=touched R2=second (2 rows)');
    end;

    [Test]
    procedure SideCondNew()
    var
        P: TestPage "PTA Side Card";
    begin
        LogSetup();
        P.OpenNew();
        P."Code".SetValue('N1');
        P.Name.SetValue('new');
        P.Close();
        AssertOutcome('I N1 ;T-ins N1 touched;M N1 new;T-mod N1 touched;', 'N1=touched R1=start R2=second (3 rows)');
    end;

    [Test]
    procedure CondModifyOpenView()
    var
        P: TestPage "PTA Cond Card";
    begin
        LogSetup();
        P.OpenView();
        P.GoToKey('R1');
        P.Name.SetValue('edited');
        P.Next();
        P.Close();
        AssertOutcome('M R1 edited;T-mod R1 edited;', 'R1=edited R2=second (2 rows)');
    end;

    [Test]
    procedure CondModifyLastNext()
    var
        P: TestPage "PTA Cond Card";
    begin
        LogSetup();
        P.OpenEdit();
        P.GoToKey('R2');
        P.Name.SetValue('edited');
        P.Next();
        P.Close();
        AssertOutcome('M R2 edited;T-mod R2 edited;', 'R1=start R2=edited (2 rows)');
    end;

    [Test]
    procedure CondModifyAction()
    var
        P: TestPage "PTA Cond Act Card";
    begin
        LogSetup();
        P.OpenEdit();
        P.GoToKey('R1');
        P.Name.SetValue('edited');
        P.Act.Invoke();
        P.Close();
        AssertOutcome('M R1 edited;T-mod R1 edited;', 'R1=edited R2=second (2 rows)');
    end;

    [Test]
    procedure CondGoToKeyMissClose()
    var
        P: TestPage "PTA Cond Card";
    begin
        LogSetup();
        P.OpenEdit();
        if P.GoToKey('ZZ') then;
        P.Name.SetValue('edited');
        P.Close();
        AssertOutcome('M R1 edited;T-mod R1 edited;', 'R1=edited R2=second (2 rows)');
    end;

    [Test]
    procedure ModModeCondCodeEdit()
    var
        P: TestPage "PTA Cond Card";
    begin
        LogSetup();
        P.OpenEdit();
        P.GoToKey('R1');
        P.Name.SetValue('edited');
        P.Close();
        AssertOutcome('M R1 edited;T-mod R1 edited;', 'R1=edited R2=second (2 rows)');
    end;

    [Test]
    procedure CondTouchEdit()
    var
        P: TestPage "PTA Other Row Card";
    begin
        LogSetup();
        P.OpenEdit();
        P.GoToKey('R2');
        P.Name.SetValue('edited');
        P.Close();
        AssertOutcome('M R2 edited;T-mod R2 edited;', 'R1=cu R2=edited (2 rows)');
    end;

    [Test]
    procedure CondStoredRowChangedEdit()
    var
        P: TestPage "PTA Cond Card";
        Row: Record "PTA Log Row";
    begin
        LogSetup();
        P.OpenEdit();
        P.GoToKey('R1');
        Row.Get('R1');
        Row.Name := 'other';
        Row.Modify(false);
        asserterror
        begin
            P.Name.SetValue('edited');
            P.Close();
        end;
        Assert.ExpectedError('The changes to the PTA Log Row record cannot be saved because some information on the page is not up-to-date.');
    end;

    [Test]
    procedure CondKeyFailedNew()
    var
        P: TestPage "PTA Cond Card";
    begin
        // A value longer than the key field: the client raises nothing at this call.
        LogSetup();
        P.OpenNew();
        P."Code".SetValue('TOOLONGVALUE12345');
    end;

    [Test]
    procedure InsSelfCondNew()
    var
        P: TestPage "PTA Self Card";
    begin
        LogSetup();
        asserterror
        begin
            P.OpenNew();
            P."Code".SetValue('N1');
            P.Name.SetValue('new');
            P.Close();
        end;
        Assert.ExpectedError('The record in table PTA Log Row already exists.');
    end;

    local procedure LogSetup()
    var
        Row: Record "PTA Log Row";
    begin
        Row.DeleteAll();
        Row."Code" := 'R1';
        Row.Name := 'start';
        Row.Insert();
        Row."Code" := 'R2';
        Row.Name := 'second';
        Row.Insert();
        Commit();
        S.Init('');
    end;

    local procedure AssertOutcome(Trace: Text; Expected: Text)
    var
        Row: Record "PTA Log Row";
        Rows: Text;
    begin
        Assert.AreEqual(Trace, S.Trace(), 'triggers');
        if Row.FindSet() then
            repeat
                Rows += Row."Code" + '=' + Row.Name + ' ';
            until Row.Next() = 0;
        Assert.AreEqual(Expected, Rows + '(' + Format(Row.Count()) + ' rows)', 'rows');
    end;

    [Test]
    procedure Insert_VetoedOnList_SetValueRaises()
    var
        P: TestPage "PTA Veto List";
    begin
        SeedRows(2);
        P.OpenNew();
        P.Id.SetValue(1);
        asserterror P.Name.SetValue('b');
        AssertVetoedInsert(2);
    end;

    [Test]
    procedure Insert_VetoedOnListPart_SetValueRaises()
    var
        P: TestPage "PTA Veto Host";
    begin
        LogSetup();
        SeedRows(2);
        P.OpenEdit();
        P.Lines.New();
        P.Lines.Id.SetValue(1);
        asserterror P.Lines.Name.SetValue('b');
        AssertVetoedInsert(2);
    end;

    [Test]
    procedure Insert_VetoedOnTemporaryCard_SetValueRaises()
    var
        P: TestPage "PTA Veto Temp Card";
    begin
        Start('');
        Commit();
        P.OpenNew();
        P.Id.SetValue(1);
        asserterror P.Name.SetValue('b');
        AssertVetoedInsert(0);
    end;

    [Test]
    [HandlerFunctions('VetoCardHandler')]
    procedure Insert_VetoedOnModalCard_SetValueRaises()
    begin
        SeedRows(2);
        asserterror Page.RunModal(Page::"PTA Veto Card");
        AssertVetoedInsert(2);
    end;

    [ModalPageHandler]
    procedure VetoCardHandler(var P: TestPage "PTA Veto Card")
    begin
        P.New();
        P.Id.SetValue(1);
        P.Name.SetValue('b');
        P.OK().Invoke();
    end;

    [Test]
    procedure Modify_VetoedOnList_PreviousShowsTheTypedRow()
    var
        P: TestPage "PTA Veto List";
    begin
        SeedRows(1);
        P.OpenEdit();
        P.Name.SetValue('b');
        Assert.IsTrue(P.Next(), 'next');
        Assert.AreEqual('a', P.Name.Value, 'name of row 2');
        Assert.IsTrue(P.Previous(), 'previous');
        Assert.AreEqual('b', P.Name.Value, 'name of row 1');
        P.Close();
        AssertName('a');
    end;

    [Test]
    procedure Modify_VetoedOnListPart_PreviousShowsTheTypedRow()
    var
        P: TestPage "PTA Veto Host";
    begin
        LogSetup();
        SeedRows(1);
        P.OpenEdit();
        P.Lines.Name.SetValue('b');
        Assert.IsTrue(P.Lines.Next(), 'next');
        Assert.AreEqual('a', P.Lines.Name.Value, 'name of row 2');
        Assert.IsTrue(P.Lines.Previous(), 'previous');
        Assert.AreEqual('b', P.Lines.Name.Value, 'name of row 1');
        P.Close();
        AssertName('a');
    end;

    [Test]
    procedure Modify_VetoedOnCard_PreviousShowsTheStoredRow()
    var
        P: TestPage "PTA Veto Card";
    begin
        SeedRows(1);
        P.OpenEdit();
        P.Name.SetValue('b');
        Assert.IsTrue(P.Next(), 'next');
        Assert.IsTrue(P.Previous(), 'previous');
        Assert.AreEqual('a', P.Name.Value, 'name of row 1');
        P.Close();
        AssertName('a');
    end;

    // Rows First to 3, committed so that they stay after an asserterror.
    local procedure SeedRows(First: Integer)
    var
        Row: Record "PTA Row";
        I: Integer;
    begin
        Start('');
        for I := First to 3 do begin
            Row.Id := I;
            Row.Name := 'a';
            Row.Insert();
        end;
        Commit();
    end;

    local procedure AssertVetoedInsert(Rows: Integer)
    var
        Row: Record "PTA Row";
    begin
        Assert.ExpectedError('The view is filtered, and the entry is outside the filter.');
        Assert.AreEqual(Rows, Row.Count(), 'rows');
    end;

    local procedure AssertNotInserted()
    var
        Row: Record "PTA Row";
    begin
        Assert.ExpectedError('Validation error for Field: ');
        Assert.AreEqual(0, Row.Count(), 'rows');
    end;

    [Test]
    procedure CondInsertLastNext()
    var
        P: TestPage "PTA Cond Card";
    begin
        LogSetup();
        P.OpenNew();
        P."Code".SetValue('Z1');
        P.Name.SetValue('new');
        P.Next();
        P.Close();
        AssertOutcome('I Z1 ;T-ins Z1 ;M Z1 new;T-mod Z1 new;', 'R1=start R2=second Z1=new (3 rows)');
    end;

    [Test]
    procedure CondGoToKeyMissNext()
    var
        P: TestPage "PTA Cond Card";
    begin
        LogSetup();
        P.OpenEdit();
        if P.GoToKey('ZZ') then;
        P.Name.SetValue('edited');
        P.Next();
        P.Close();
        AssertOutcome('M R1 edited;T-mod R1 edited;', 'R1=edited R2=second (2 rows)');
    end;

    [Test]
    procedure ExitTrueInsModifyNew()
    var
        P: TestPage "PTA Insert Yes Card";
    begin
        LogSetup();
        P.OpenNew();
        P."Code".SetValue('N1');
        P.Name.SetValue('new');
        P.Next();
        P.Close();
        AssertOutcome('I N1 ;T-ins N1 by insert;M N1 new;T-mod N1 new;', 'N1=new R1=start R2=second (3 rows)');
    end;

    [Test]
    procedure MMFixGoToKeyMiss()
    var
        P: TestPage "PTA Mode Card";
    begin
        TwoRows('other');
        P.OpenEdit();
        if P.GoToKey(99) then;
        P.Name.SetValue('edited');
        P.Close();
        AssertTwoRows('M edited;', 'start', 'second');
    end;

    [Test]
    procedure MMFixOtherRowChanged()
    var
        P: TestPage "PTA Mode Card";
        Row: Record "PTA Row";
    begin
        TwoRows('other');
        P.OpenEdit();
        P.GoToKey(1);
        P.Name.SetValue('edited');
        Row.Get(2);
        Row.Name := 'other';
        Row.Modify();
        P.Close();
        AssertTwoRows('M edited;', 'start', 'other');
    end;

    [Test]
    procedure MMFixNoBranch()
    begin
        EditModeCard('', 'M edited;', 'edited');
    end;

    [Test]
    procedure MMTrigField()
    begin
        EditModeCard('field', 'M edited;', 'trig');
    end;

    [Test]
    procedure MMTrigAssign()
    begin
        EditModeCard('other', 'M edited;', 'start');
    end;

    [Test]
    procedure MMArgAssign()
    var
        P: TestPage "PTA Mode Arg Card";
    begin
        TwoRows('other');
        P.OpenEdit();
        P.GoToKey(1);
        P.Name.SetValue('edited');
        P.Close();
        AssertTwoRows('M ' + Format(true) + ';', 'edited', 'second');
    end;

    [Test]
    procedure Modify_NamedViaVariable_Vetoes()
    begin
        ModifyNamedNo('via');
    end;

    [Test]
    procedure Modify_NamedExitNot_Vetoes()
    begin
        ModifyNamedNo('exitnot');
    end;

    [Test]
    procedure Insert_NamedViaVariable_Vetoes()
    begin
        InsertNamedNo('via');
    end;

    [Test]
    procedure Insert_NamedExitNot_Vetoes()
    begin
        InsertNamedNo('exitnot');
    end;

    [Test]
    procedure QueryClose_NamedViaVariable_ClosesWithoutOnClosePage()
    begin
        CloseNamedNo('via');
    end;

    [Test]
    procedure QueryClose_NamedExitNot_ClosesWithoutOnClosePage()
    begin
        CloseNamedNo('exitnot');
    end;

    local procedure ModifyNamedNo(Mode: Text)
    var
        P: TestPage "PTA Named No";
    begin
        Start(Mode);
        Seed();
        P.OpenEdit();
        P.Name.SetValue('b');
        P.Close();
        AssertName('a');
        Assert.AreEqual('m;', S.Trace(), 'trace');
    end;

    local procedure InsertNamedNo(Mode: Text)
    var
        P: TestPage "PTA Named No";
    begin
        Start(Mode);
        Commit();
        P.OpenNew();
        P.Id.SetValue(1);
        asserterror P.Name.SetValue('b');
        AssertNotInserted();
    end;

    local procedure CloseNamedNo(Mode: Text)
    var
        P: TestPage "PTA Close Via";
    begin
        Start(Mode);
        Seed();
        P.OpenEdit();
        P.Close();
        // The TestPage cannot be read afterwards, and OnClosePage has not run.
        asserterror S.Log(P.Name.Value());
        Assert.AreEqual('q;', S.Trace(), 'trace');
    end;

    local procedure TwoRows(Mode: Text)
    var
        Row: Record "PTA Row";
    begin
        Start(Mode);
        Row.Id := 1;
        Row.Name := 'start';
        Row.Insert();
        Row.Id := 2;
        Row.Name := 'second';
        Row.Insert();
        Commit();
    end;

    local procedure EditModeCard(Mode: Text; Trace: Text; FirstName: Text)
    var
        P: TestPage "PTA Mode Card";
    begin
        TwoRows(Mode);
        P.OpenEdit();
        P.GoToKey(1);
        P.Name.SetValue('edited');
        P.Close();
        AssertTwoRows(Trace, FirstName, 'second');
    end;

    local procedure AssertTwoRows(Trace: Text; First: Text; Second: Text)
    var
        Row: Record "PTA Row";
    begin
        Assert.AreEqual(Trace, S.Trace(), 'triggers');
        Row.Get(1);
        Assert.AreEqual(First, Row.Name, 'row 1');
        Row.Get(2);
        Assert.AreEqual(Second, Row.Name, 'row 2');
        Assert.AreEqual(2, Row.Count(), 'rows');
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
