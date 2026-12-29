// Tests what a page does with the answer of OnInsertRecord, OnModifyRecord and OnQueryClosePage, on a page and on a page
// extension (al-runner issue 12341):
//   1. The answer is the final value of the trigger's return value, which starts as Yes.
//   2. What the body did before (own Insert or Modify, a caught error, a changed row) does not change the answer.
//   3. An error in the trigger goes on to the caller, whatever the return value holds.
//   4. The page and its extensions all run; the answer is Yes only if all answer Yes.
//   5. On Yes the platform writes, and the write can fail. On No it does not write.
// The last section pins what follows a No on an insert, by page type, DelayedInsert and the next call.
//
// A test result is one text: the calls that failed or returned a value, then {what ran}, the rows, and s=<the page's
// current row> or s=c when the page is closed. 'Ti' and 'Tm' are the table's OnInsert and OnModify, 'Cl' is OnClosePage,
// 'A' is the action, and I, M, Q (XI, XM, XQ) are the page's (extension's) triggers.
//
// Measured with a standalone app on a local BC before this file was written. There, a page and an extension were
// separate objects per case; here one page and one extension serve all, and a trigger that the case does not use leaves
// at once. Not measured: OnDeleteRecord (a TestPage has no call that deletes), extensions of other apps.
// Fixtures used: Assert (60021), and the objects declared below.

table 86002 "PTA Rule Row"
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

    trigger OnInsert()
    var
        S: Codeunit "PTA Rule State";
    begin
        S.Log('Ti');
    end;

    trigger OnModify()
    var
        S: Codeunit "PTA Rule State";
    begin
        S.Log('Tm');
    end;
}

table 86003 "PTA Rule Head"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// Slots: PI, PM, PQ are the page's triggers, XI, XM, XQ the extension's.
codeunit 86018 "PTA Rule State"
{
    SingleInstance = true;

    var
        Bodies: Dictionary of [Text, Text];
        Befores: Dictionary of [Text, Text];
        T: Text;

    procedure Init()
    begin
        Clear(Bodies);
        Clear(Befores);
    end;

    procedure SetBody(Slot: Text; NewBody: Text)
    begin
        Bodies.Set(Slot, NewBody);
    end;

    procedure SetBefore(Slot: Text; NewBefore: Text)
    begin
        Befores.Set(Slot, NewBefore);
    end;

    procedure Body(Slot: Text) Result: Text
    begin
        if Bodies.Get(Slot, Result) then;
    end;

    procedure Before(Slot: Text) Result: Text
    begin
        if Befores.Get(Slot, Result) then;
    end;

    procedure ResetData(WithFirst: Boolean)
    var
        Row: Record "PTA Rule Row";
        Head: Record "PTA Rule Head";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to 3 do
            if (I > 1) or WithFirst then begin
                Row.Init();
                Row.Id := I;
                Row.Name := 'a';
                Row.Insert();
            end;
        Head.DeleteAll();
        Head.Init();
        Head.Insert();
        T := '';
    end;

    procedure Log(What: Text)
    begin
        T += What + ' ';
    end;

    procedure ResetTrace()
    begin
        T := '';
    end;

    // For PageTriggerAnswerValidate.al: logs the OnValidate that body 'AT' names, raises when body 'VAL' says so, and
    // returns true when that OnValidate has to write another field.
    procedure Validated(At: Text): Boolean
    begin
        if Body('AT') <> At then
            exit(false);
        Log('V' + At);
        if Body('VAL') = 'error' then
            Error('boom');
        exit(Body('VAL') = 'other');
    end;

    procedure LogVar(var B: Boolean)
    begin
        Log(Format(B));
    end;

    procedure SetFalse(var B: Boolean)
    begin
        B := false;
    end;

    procedure Negate(var B: Boolean)
    begin
        B := not B;
    end;

    procedure IsTrue(): Boolean
    begin
        exit(true);
    end;

    [TryFunction]
    procedure TryBoom()
    begin
        Error('inner');
    end;

    procedure Trace(): Text
    begin
        exit(T.TrimEnd());
    end;

    procedure Dump() Result: Text
    var
        Row: Record "PTA Rule Row";
    begin
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + Row.Name + ',';
            until Row.Next() = 0;
    end;

    // A short tag for each expected error (code and text, blanks collapsed). Any other error comes back in full.
    procedure ErrorTag(E: Text): Text
    begin
        while E.Contains('  ') do
            E := E.Replace('  ', ' ');
        case true of
            E.StartsWith('TestValidation:Validation error for Field: , Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'):
                exit('E1');
            E.StartsWith('MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.'):
                exit('E2');
            E.StartsWith('TestWrapped:boom'):
                exit('E4');
            E.StartsWith('TestValidation:Validation error for Field: , Message = ''The record in table PTA Rule Row already exists. Identification fields and values: Id=''1'''):
                exit('E6');
            E.StartsWith('TestWrapped:The record in table PTA Rule Row already exists. Identification fields and values: Id=''1'''):
                exit('E7');
            E.StartsWith('TestWrapped:The changes to the PTA Rule Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.'):
                exit('E8');
            E.StartsWith('TestPageNotOpened:The TestPage is not open.'):
                exit('E9');
            E.StartsWith('TestWrapped:The PTA Rule Row does not exist. Identification fields and values: Id=''1'''):
                exit('E10');
        end;
        exit(E);
    end;
}

interface "PTA Rule Page"
{
    procedure Call(Op: Text): Text;
}

// Runs one call on a page, so that its error stops only that call.
codeunit 86019 "PTA Rule Step"
{
    var
        Target: Interface "PTA Rule Page";
        Op: Text;
        Out: Text;

    procedure SetUp(NewTarget: Interface "PTA Rule Page"; NewOp: Text)
    begin
        Target := NewTarget;
        Op := NewOp;
        Out := '';
    end;

    procedure GetOut(): Text
    begin
        exit(Out);
    end;

    trigger OnRun()
    begin
        Out := Target.Call(Op);
    end;
}

page 86000 "PTA Rule Card"
{
    PageType = Card;
    SourceTable = "PTA Rule Row";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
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
                    S.Log('A');
                end;
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean) Ok: Boolean
    begin
        if S.Body('PI') = '' then
            exit;
        S.Log('I');
        case S.Before('PI') of
            'selfsave':
                Rec.Insert();
            'caught':
                if not S.TryBoom() then;
        end;
        case S.Body('PI') of
            'varfalse':
                S.SetFalse(Ok);
            'varnot':
                S.Negate(Ok);
            'clear':
                Clear(Ok);
            'exfalse':
                exit(false);
        end;
    end;

    trigger OnModifyRecord() Ok: Boolean
    var
        Other: Record "PTA Rule Row";
    begin
        if S.Body('PM') = '' then
            exit;
        S.Log('M');
        case S.Before('PM') of
            'selfsave':
                Rec.Modify();
            'changed':
                begin
                    Other.Get(Rec.Id);
                    Other.Name := 'z';
                    Other.Modify();
                end;
        end;
        case S.Body('PM') of
            'setfalse':
                Ok := false;
            'varfalse':
                S.SetFalse(Ok);
            'varnot':
                S.Negate(Ok);
            'clear':
                Clear(Ok);
            'exfalse':
                exit(false);
            'falseexit':
                begin
                    Ok := false;
                    if S.IsTrue() then
                        exit;
                    Ok := true;
                end;
            'falseerr':
                begin
                    Ok := false;
                    Error('boom');
                end;
            'trueerr':
                begin
                    Ok := true;
                    Error('boom');
                end;
        end;
    end;

    trigger OnQueryClosePage(CloseAction: Action) Ok: Boolean
    begin
        if S.Body('PQ') = '' then
            exit;
        S.Log('Q');
        case S.Body('PQ') of
            'varfalse':
                S.SetFalse(Ok);
            'varread':
                S.LogVar(Ok);
            'exfalse':
                exit(false);
        end;
    end;

    trigger OnClosePage()
    begin
        S.Log('Cl');
    end;

    var
        S: Codeunit "PTA Rule State";
}

pageextension 86000 "PTA Rule Card Ext" extends "PTA Rule Card"
{
    trigger OnInsertRecord(BelowxRec: Boolean) Ok: Boolean
    var
        S: Codeunit "PTA Rule State";
    begin
        if S.Body('XI') = '' then
            exit;
        S.Log('XI');
        case S.Before('XI') of
            'selfsave':
                Rec.Insert();
            'caught':
                if not S.TryBoom() then;
        end;
        case S.Body('XI') of
            'varfalse':
                S.SetFalse(Ok);
            'varnot':
                S.Negate(Ok);
            'clear':
                Clear(Ok);
            'exfalse':
                exit(false);
        end;
    end;

    trigger OnModifyRecord() Ok: Boolean
    var
        S: Codeunit "PTA Rule State";
        Other: Record "PTA Rule Row";
    begin
        if S.Body('XM') = '' then
            exit;
        S.Log('XM');
        case S.Before('XM') of
            'selfsave':
                Rec.Modify();
            'changed':
                begin
                    Other.Get(Rec.Id);
                    Other.Name := 'z';
                    Other.Modify();
                end;
        end;
        case S.Body('XM') of
            'setfalse':
                Ok := false;
            'varfalse':
                S.SetFalse(Ok);
            'varnot':
                S.Negate(Ok);
            'clear':
                Clear(Ok);
            'exfalse':
                exit(false);
            'falseexit':
                begin
                    Ok := false;
                    if S.IsTrue() then
                        exit;
                    Ok := true;
                end;
            'falseerr':
                begin
                    Ok := false;
                    Error('boom');
                end;
            'trueerr':
                begin
                    Ok := true;
                    Error('boom');
                end;
        end;
    end;

    trigger OnQueryClosePage(CloseAction: Action) Ok: Boolean
    var
        S: Codeunit "PTA Rule State";
    begin
        if S.Body('XQ') = '' then
            exit;
        S.Log('XQ');
        case S.Body('XQ') of
            'varfalse':
                S.SetFalse(Ok);
            'varread':
                S.LogVar(Ok);
            'exfalse':
                exit(false);
        end;
    end;
}

page 86001 "PTA Rule List"
{
    PageType = List;
    SourceTable = "PTA Rule Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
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
                    S.Log('A');
                end;
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(false);
    end;

    trigger OnClosePage()
    begin
        S.Log('Cl');
    end;

    var
        S: Codeunit "PTA Rule State";
}

page 86002 "PTA Rule Part"
{
    PageType = ListPart;
    SourceTable = "PTA Rule Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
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
                    S.Log('A');
                end;
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(false);
    end;

    trigger OnClosePage()
    begin
        S.Log('Cl');
    end;

    var
        S: Codeunit "PTA Rule State";
}

page 86003 "PTA Rule Host"
{
    PageType = Card;
    SourceTable = "PTA Rule Head";

    layout
    {
        area(Content)
        {
            field(HeadId; Rec.Id) { ApplicationArea = All; }
            part(Lines; "PTA Rule Part") { ApplicationArea = All; }
        }
    }
}

page 86004 "PTA Rule Card DI"
{
    PageType = Card;
    SourceTable = "PTA Rule Row";
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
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
                    S.Log('A');
                end;
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(false);
    end;

    trigger OnClosePage()
    begin
        S.Log('Cl');
    end;

    var
        S: Codeunit "PTA Rule State";
}

page 86005 "PTA Rule List DI"
{
    PageType = List;
    SourceTable = "PTA Rule Row";
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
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
                    S.Log('A');
                end;
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(false);
    end;

    trigger OnClosePage()
    begin
        S.Log('Cl');
    end;

    var
        S: Codeunit "PTA Rule State";
}

page 86006 "PTA Rule Part DI"
{
    PageType = ListPart;
    SourceTable = "PTA Rule Row";
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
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
                    S.Log('A');
                end;
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(false);
    end;

    trigger OnClosePage()
    begin
        S.Log('Cl');
    end;

    var
        S: Codeunit "PTA Rule State";
}

page 86007 "PTA Rule Host DI"
{
    PageType = Card;
    SourceTable = "PTA Rule Head";

    layout
    {
        area(Content)
        {
            field(HeadId; Rec.Id) { ApplicationArea = All; }
            part(Lines; "PTA Rule Part DI") { ApplicationArea = All; }
        }
    }
}

// The last three pages log all their triggers and veto the insert only: with mode 'own' the page's OnInsertRecord
// answers No, with mode 'ext' the extension's does, with mode 'yes' nobody does. They are used by the tests of a
// page that AL code opens, of a temporary list, of OpenEdit and New, and of a TestPage local to a try function.
page 86008 "PTA Open Card"
{
    PageType = Card;
    SourceTable = "PTA Rule Row";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(S.Body('V') <> 'own');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M');
    end;

    var
        S: Codeunit "PTA Rule State";
}

pageextension 86008 "PTA Open Card Ext" extends "PTA Open Card"
{
    trigger OnInsertRecord(BelowxRec: Boolean) Ok: Boolean
    var
        S: Codeunit "PTA Rule State";
    begin
        if S.Body('V') = 'ext' then
            Ok := false;
    end;
}

page 86009 "PTA Open List"
{
    PageType = List;
    SourceTable = "PTA Rule Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(S.Body('V') <> 'own');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M');
    end;

    var
        S: Codeunit "PTA Rule State";
}

pageextension 86009 "PTA Open List Ext" extends "PTA Open List"
{
    trigger OnInsertRecord(BelowxRec: Boolean) Ok: Boolean
    var
        S: Codeunit "PTA Rule State";
    begin
        if S.Body('V') = 'ext' then
            Ok := false;
    end;
}

page 86010 "PTA Open Temp List"
{
    PageType = List;
    SourceTable = "PTA Rule Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(S.Body('V') <> 'own');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M');
    end;

    var
        S: Codeunit "PTA Rule State";
}

pageextension 86010 "PTA Open Temp List Ext" extends "PTA Open Temp List"
{
    trigger OnInsertRecord(BelowxRec: Boolean) Ok: Boolean
    var
        S: Codeunit "PTA Rule State";
    begin
        if S.Body('V') = 'ext' then
            Ok := false;
    end;
}

// The calls: E OpenEdit, N OpenNew (on a part: OpenEdit and New), W New, k1 and nb write a field, A the action,
// G2 GoToKey(2), X Next, P Previous, O OK, C Close, ? reads the current row.
codeunit 86020 "PTA Rule Drive Card" implements "PTA Rule Page"
{
    var
        H: TestPage "PTA Rule Card";

    procedure Call(Op: Text) Out: Text
    begin
        case Op of
            'E':
                H.OpenEdit();
            'N':
                H.OpenNew();
            'W':
                H.New();
            'k1':
                H.Id.SetValue(1);
            'nb':
                H.Name.SetValue('b');
            'A':
                H.Act.Invoke();
            'G2':
                Out := Format(H.GoToKey(2));
            'X':
                Out := Format(H.Next());
            'P':
                Out := Format(H.Previous());
            'O':
                H.OK().Invoke();
            'C':
                H.Close();
            '?':
                Out := H.Id.Value() + '/' + H.Name.Value();
        end;
    end;
}

codeunit 86021 "PTA Rule Drive List" implements "PTA Rule Page"
{
    var
        H: TestPage "PTA Rule List";

    procedure Call(Op: Text) Out: Text
    begin
        case Op of
            'E':
                H.OpenEdit();
            'N':
                H.OpenNew();
            'W':
                H.New();
            'k1':
                H.Id.SetValue(1);
            'nb':
                H.Name.SetValue('b');
            'A':
                H.Act.Invoke();
            'G2':
                Out := Format(H.GoToKey(2));
            'X':
                Out := Format(H.Next());
            'P':
                Out := Format(H.Previous());
            'O':
                H.OK().Invoke();
            'C':
                H.Close();
            '?':
                Out := H.Id.Value() + '/' + H.Name.Value();
        end;
    end;
}

codeunit 86022 "PTA Rule Drive Part" implements "PTA Rule Page"
{
    var
        H: TestPage "PTA Rule Host";

    procedure Call(Op: Text) Out: Text
    begin
        case Op of
            'E':
                H.OpenEdit();
            'N':
                begin
                    H.OpenEdit();
                    H.Lines.New();
                end;
            'W':
                H.Lines.New();
            'k1':
                H.Lines.Id.SetValue(1);
            'nb':
                H.Lines.Name.SetValue('b');
            'A':
                H.Lines.Act.Invoke();
            'G2':
                Out := Format(H.Lines.GoToKey(2));
            'X':
                Out := Format(H.Lines.Next());
            'P':
                Out := Format(H.Lines.Previous());
            'O':
                H.OK().Invoke();
            'C':
                H.Close();
            '?':
                Out := H.Lines.Id.Value() + '/' + H.Lines.Name.Value();
        end;
    end;
}

codeunit 86023 "PTA Rule Drive Card DI" implements "PTA Rule Page"
{
    var
        H: TestPage "PTA Rule Card DI";

    procedure Call(Op: Text) Out: Text
    begin
        case Op of
            'E':
                H.OpenEdit();
            'N':
                H.OpenNew();
            'W':
                H.New();
            'k1':
                H.Id.SetValue(1);
            'nb':
                H.Name.SetValue('b');
            'A':
                H.Act.Invoke();
            'C':
                H.Close();
            '?':
                Out := H.Id.Value() + '/' + H.Name.Value();
        end;
    end;
}

codeunit 86024 "PTA Rule Drive List DI" implements "PTA Rule Page"
{
    var
        H: TestPage "PTA Rule List DI";

    procedure Call(Op: Text) Out: Text
    begin
        case Op of
            'E':
                H.OpenEdit();
            'N':
                H.OpenNew();
            'W':
                H.New();
            'k1':
                H.Id.SetValue(1);
            'nb':
                H.Name.SetValue('b');
            'A':
                H.Act.Invoke();
            'C':
                H.Close();
            '?':
                Out := H.Id.Value() + '/' + H.Name.Value();
        end;
    end;
}

codeunit 86025 "PTA Rule Drive Part DI" implements "PTA Rule Page"
{
    var
        H: TestPage "PTA Rule Host DI";

    procedure Call(Op: Text) Out: Text
    begin
        case Op of
            'E':
                H.OpenEdit();
            'N':
                begin
                    H.OpenEdit();
                    H.Lines.New();
                end;
            'W':
                H.Lines.New();
            'k1':
                H.Lines.Id.SetValue(1);
            'nb':
                H.Lines.Name.SetValue('b');
            'A':
                H.Lines.Act.Invoke();
            'C':
                H.Close();
            '?':
                Out := H.Lines.Id.Value() + '/' + H.Lines.Name.Value();
        end;
    end;
}

codeunit 86026 "PTA Trigger Rule Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        S: Codeunit "PTA Rule State";
        Out: Text;

    // Rule 1: the answer is the final value of the return value.

    [Test]
    procedure ModifyVarSetFalseOnPage()
    begin
        Body('PM', 'varfalse');
        Assert.AreEqual('{M Cl}1a,2a,3a,s=c', Card('E nb C'), '');
    end;

    [Test]
    procedure ModifyVarSetFalseOnExtension()
    begin
        Body('XM', 'varfalse');
        Assert.AreEqual('{XM Cl}1a,2a,3a,s=c', Card('E nb C'), '');
    end;

    [Test]
    procedure ModifyVarNegateOnPage()
    begin
        Body('PM', 'varnot');
        Assert.AreEqual('{M Cl}1a,2a,3a,s=c', Card('E nb C'), '');
    end;

    [Test]
    procedure ModifyVarNegateOnExtension()
    begin
        Body('XM', 'varnot');
        Assert.AreEqual('{XM Cl}1a,2a,3a,s=c', Card('E nb C'), '');
    end;

    [Test]
    procedure ModifyClearOnPage()
    begin
        Body('PM', 'clear');
        Assert.AreEqual('{M Cl}1a,2a,3a,s=c', Card('E nb C'), '');
    end;

    [Test]
    procedure ModifyClearOnExtension()
    begin
        Body('XM', 'clear');
        Assert.AreEqual('{XM Cl}1a,2a,3a,s=c', Card('E nb C'), '');
    end;

    [Test]
    procedure ModifySetFalseBareExitOnPage()
    begin
        Body('PM', 'falseexit');
        Assert.AreEqual('{M Cl}1a,2a,3a,s=c', Card('E nb C'), '');
    end;

    [Test]
    procedure ModifySetFalseBareExitOnExtension()
    begin
        Body('XM', 'falseexit');
        Assert.AreEqual('{XM Cl}1a,2a,3a,s=c', Card('E nb C'), '');
    end;

    [Test]
    procedure InsertVarSetFalseOnPage()
    begin
        Body('PI', 'varfalse');
        Assert.AreEqual('nb!E1 C!E2{I Tm}2a,3a,s=c', Card('N k1 nb C'), '');
    end;

    [Test]
    procedure InsertVarSetFalseOnExtension()
    begin
        Body('XI', 'varfalse');
        Assert.AreEqual('nb!E1 C!E2{XI Tm}2a,3a,s=c', Card('N k1 nb C'), '');
    end;

    [Test]
    procedure InsertVarNegateOnPage()
    begin
        Body('PI', 'varnot');
        Assert.AreEqual('nb!E1 C!E2{I Tm}2a,3a,s=c', Card('N k1 nb C'), '');
    end;

    [Test]
    procedure InsertVarNegateOnExtension()
    begin
        Body('XI', 'varnot');
        Assert.AreEqual('nb!E1 C!E2{XI Tm}2a,3a,s=c', Card('N k1 nb C'), '');
    end;

    [Test]
    procedure InsertClearOnPage()
    begin
        Body('PI', 'clear');
        Assert.AreEqual('nb!E1 C!E2{I Tm}2a,3a,s=c', Card('N k1 nb C'), '');
    end;

    [Test]
    procedure InsertClearOnExtension()
    begin
        Body('XI', 'clear');
        Assert.AreEqual('nb!E1 C!E2{XI Tm}2a,3a,s=c', Card('N k1 nb C'), '');
    end;

    // A vetoed close leaves the page open and OnClosePage does not run.
    [Test]
    procedure CloseVarSetFalseOnPage()
    begin
        Body('PQ', 'varfalse');
        Assert.AreEqual('{Q}1a,2a,3a,s=c', Card('E C'), '');
    end;

    [Test]
    procedure CloseVarSetFalseOnExtension()
    begin
        Body('XQ', 'varfalse');
        Assert.AreEqual('{XQ}1a,2a,3a,s=c', Card('E C'), '');
    end;

    [Test]
    procedure CloseVarReadSeesYesOnPage()
    begin
        Body('PQ', 'varread');
        Assert.AreEqual('{Q Yes Cl}1a,2a,3a,s=c', Card('E C'), '');
    end;

    [Test]
    procedure CloseVarReadSeesYesOnExtension()
    begin
        Body('XQ', 'varread');
        Assert.AreEqual('{XQ Yes Cl}1a,2a,3a,s=c', Card('E C'), '');
    end;

    // Rule 2: what the body did before does not change the answer.

    [Test]
    procedure OwnModifyThenNoKeepsItOnPage()
    begin
        Body('PM', 'setfalse');
        S.SetBefore('PM', 'selfsave');
        Assert.AreEqual('{M Cl}1b,2a,3a,s=c', Card('E nb C'), '');
    end;

    [Test]
    procedure OwnModifyThenNoKeepsItOnExtension()
    begin
        Body('XM', 'setfalse');
        S.SetBefore('XM', 'selfsave');
        Assert.AreEqual('{XM Cl}1b,2a,3a,s=c', Card('E nb C'), '');
    end;

    [Test]
    procedure ChangedRowThenYesNotUpToDateOnPage()
    begin
        Body('PM', 'untouched');
        S.SetBefore('PM', 'changed');
        Assert.AreEqual('C!E8{M Tm}1a,2a,3a,s=1/b', Card('E nb C'), '');
    end;

    [Test]
    procedure ChangedRowThenYesNotUpToDateOnExtension()
    begin
        Body('XM', 'untouched');
        S.SetBefore('XM', 'changed');
        Assert.AreEqual('C!E8{XM Tm}1a,2a,3a,s=1/b', Card('E nb C'), '');
    end;

    [Test]
    procedure OwnInsertThenYesAlreadyExistsOnPage()
    begin
        Body('PI', 'untouched');
        S.SetBefore('PI', 'selfsave');
        Assert.AreEqual('nb!E6{I Ti}2a,3a,s=c', Card('N k1 nb C'), '');
    end;

    [Test]
    procedure OwnInsertThenYesAlreadyExistsOnExtension()
    begin
        Body('XI', 'untouched');
        S.SetBefore('XI', 'selfsave');
        Assert.AreEqual('nb!E6{XI Ti}2a,3a,s=c', Card('N k1 nb C'), '');
    end;

    [Test]
    procedure CaughtErrorThenYesSavesOnPage()
    begin
        Body('PI', 'untouched');
        S.SetBefore('PI', 'caught');
        Assert.AreEqual('{I Ti Tm Cl}1b,2a,3a,s=c', Card('N k1 nb C'), '');
    end;

    [Test]
    procedure CaughtErrorThenYesSavesOnExtension()
    begin
        Body('XI', 'untouched');
        S.SetBefore('XI', 'caught');
        Assert.AreEqual('{XI Ti Tm Cl}1b,2a,3a,s=c', Card('N k1 nb C'), '');
    end;

    // Rule 3: an error goes on to the caller, whatever the return value holds.

    [Test]
    procedure ErrorAfterSetFalseOnPage()
    begin
        Body('PM', 'falseerr');
        Assert.AreEqual('C!E4{M}1a,2a,3a,s=1/b', Card('E nb C'), '');
    end;

    [Test]
    procedure ErrorAfterSetFalseOnExtension()
    begin
        Body('XM', 'falseerr');
        Assert.AreEqual('C!E4{XM}1a,2a,3a,s=1/b', Card('E nb C'), '');
    end;

    [Test]
    procedure ErrorAfterSetTrueOnPage()
    begin
        Body('PM', 'trueerr');
        Assert.AreEqual('C!E4{M}1a,2a,3a,s=1/b', Card('E nb C'), '');
    end;

    [Test]
    procedure ErrorAfterSetTrueOnExtension()
    begin
        Body('XM', 'trueerr');
        Assert.AreEqual('C!E4{XM}1a,2a,3a,s=1/b', Card('E nb C'), '');
    end;

    // Rule 4: all triggers run, and one No is enough.

    [Test]
    procedure PageNoSilentExtensionInsertThenAction()
    begin
        Body('PI', 'exfalse');
        Body2('XI', 'untouched');
        Assert.AreEqual('nb!E1 A!E2 C!E2{I XI Tm Tm}2a,3a,s=c', Card('N k1 nb A C'), '');
    end;

    [Test]
    procedure PageNoSilentExtensionInsertThenOK()
    begin
        Body('PI', 'exfalse');
        Body2('XI', 'untouched');
        Assert.AreEqual('nb!E1 O!E2{I XI Tm}2a,3a,s=1/b', Card('N k1 nb O'), '');
    end;

    [Test]
    procedure PageNoSilentExtensionInsertThenNext()
    begin
        Body('PI', 'exfalse');
        Body2('XI', 'untouched');
        Assert.AreEqual('nb!E1 X!E2 C!E2{I XI Tm Tm}2a,3a,s=c', Card('N k1 nb X C'), '');
    end;

    [Test]
    procedure PageNoSilentExtensionModify()
    begin
        Body('PM', 'exfalse');
        Body2('XM', 'untouched');
        Assert.AreEqual('{M XM Cl}1a,2a,3a,s=c', Card('E nb C'), '');
    end;

    [Test]
    procedure PageNoSilentExtensionClose()
    begin
        Body('PQ', 'exfalse');
        Body2('XQ', 'untouched');
        Assert.AreEqual('{Q XQ}1a,2a,3a,s=c', Card('E C'), '');
    end;

    [Test]
    procedure PageYesExtensionNoInsert()
    begin
        Body('PI', 'untouched');
        Body2('XI', 'exfalse');
        Assert.AreEqual('nb!E1 C!E2{I XI Tm}2a,3a,s=c', Card('N k1 nb C'), '');
    end;

    [Test]
    procedure PageYesExtensionNoModify()
    begin
        Body('PM', 'untouched');
        Body2('XM', 'exfalse');
        Assert.AreEqual('{M XM Cl}1a,2a,3a,s=c', Card('E nb C'), '');
    end;

    [Test]
    procedure PageYesExtensionNoClose()
    begin
        Body('PQ', 'untouched');
        Body2('XQ', 'exfalse');
        Assert.AreEqual('{Q XQ}1a,2a,3a,s=c', Card('E C'), '');
    end;

    [Test]
    procedure PageYesExtensionYesInsertSaves()
    begin
        Body('PI', 'untouched');
        Body2('XI', 'untouched');
        Assert.AreEqual('{I XI Ti Tm Cl}1b,2a,3a,s=c', Card('N k1 nb C'), '');
    end;

    // Rule 5: on Yes the platform writes, on No it does not.

    [Test]
    procedure YesInsertWritesOnPage()
    begin
        Body('PI', 'untouched');
        Assert.AreEqual('{I Ti Tm Cl}1b,2a,3a,s=c', Card('N k1 nb C'), '');
    end;

    [Test]
    procedure YesModifyWritesOnPage()
    begin
        Body('PM', 'untouched');
        Assert.AreEqual('{M Tm Cl}1b,2a,3a,s=c', Card('E nb C'), '');
    end;

    [Test]
    procedure YesInsertOnExistingKeyFailsOnPage()
    begin
        Body('PI', 'untouched');
        Assert.AreEqual('nb!E6{I Ti}1a,2a,3a,s=c', Card('E W k1 nb C'), '');
    end;

    [Test]
    procedure NoInsertKeyOnlyOnPage()
    begin
        Body('PI', 'exfalse');
        Assert.AreEqual('{I Cl}2a,3a,s=c', Card('N k1 C'), '');
    end;

    [Test]
    procedure NoInsertKeyOnlyOnExtension()
    begin
        Body('XI', 'exfalse');
        Assert.AreEqual('{XI Cl}2a,3a,s=c', Card('N k1 C'), '');
    end;

    [Test]
    procedure NoInsertByWriteOnExtension()
    begin
        Body('XI', 'exfalse');
        Assert.AreEqual('nb!E1 C!E2{XI Tm}2a,3a,s=c', Card('N k1 nb C'), '');
    end;

    [Test]
    procedure NoInsertOnExistingKeyModifiesOnExtension()
    begin
        Body('XI', 'exfalse');
        Assert.AreEqual('{XI Tm Cl}1b,2a,3a,s=c', Card('E W k1 nb C'), '');
    end;

    [Test]
    procedure NoModifyOnPage()
    begin
        Body('PM', 'exfalse');
        Assert.AreEqual('{M Cl}1a,2a,3a,s=c', Card('E nb C'), '');
    end;

    [Test]
    procedure NoModifyOnExtension()
    begin
        Body('XM', 'exfalse');
        Assert.AreEqual('{XM Cl}1a,2a,3a,s=c', Card('E nb C'), '');
    end;

    [Test]
    procedure NoCloseOnPage()
    begin
        Body('PQ', 'exfalse');
        Assert.AreEqual('{Q}1a,2a,3a,s=c', Card('E C'), '');
    end;

    [Test]
    procedure NoCloseOnExtension()
    begin
        Body('XQ', 'exfalse');
        Assert.AreEqual('{XQ}1a,2a,3a,s=c', Card('E C'), '');
    end;

    // After a No on an insert by a write, DelayedInsert off: the write raises, and the next call differs by page type.

    [Test]
    procedure VetoedWriteCardClose()
    begin
        Body('PI', 'exfalse');
        Assert.AreEqual('nb!E1 C!E2{I Tm}2a,3a,s=c', Card('N k1 nb C'), '');
    end;

    [Test]
    procedure VetoedWriteCardAction()
    begin
        Body('PI', 'exfalse');
        Assert.AreEqual('nb!E1 A!E2 C!E2{I Tm Tm}2a,3a,s=c', Card('N k1 nb A C'), '');
    end;

    [Test]
    procedure VetoedWriteCardNew()
    begin
        Body('PI', 'exfalse');
        Assert.AreEqual('nb!E1 W!E2 C!E2{I Tm Tm}2a,3a,s=c', Card('N k1 nb W C'), '');
    end;

    [Test]
    procedure VetoedWriteCardGoToKey()
    begin
        Body('PI', 'exfalse');
        Assert.AreEqual('nb!E1 G2!E2 C!E2{I Tm Tm}2a,3a,s=c', Card('N k1 nb G2 C'), '');
    end;

    [Test]
    procedure VetoedWriteCardNext()
    begin
        Body('PI', 'exfalse');
        Assert.AreEqual('nb!E1 X!E2 C!E2{I Tm Tm}2a,3a,s=c', Card('N k1 nb X C'), '');
    end;

    [Test]
    procedure VetoedWriteCardPrevious()
    begin
        Body('PI', 'exfalse');
        Assert.AreEqual('nb!E1 P!E2 C!E2{I Tm Tm}2a,3a,s=c', Card('N k1 nb P C'), '');
    end;

    [Test]
    procedure VetoedWriteCardOK()
    begin
        Body('PI', 'exfalse');
        Assert.AreEqual('nb!E1 O!E2{I Tm}2a,3a,s=1/b', Card('N k1 nb O'), '');
    end;

    [Test]
    procedure VetoedWriteListClose()
    begin
        Start();
        Assert.AreEqual('nb!E1 C!E10{I Tm}2a,3a,s=1/b', ListPage('N k1 nb C'), '');
    end;

    [Test]
    procedure VetoedWriteListAction()
    begin
        Start();
        Assert.AreEqual('nb!E1{I Tm}2a,3a,s=c', ListPage('N k1 nb A C'), '');
    end;

    [Test]
    procedure VetoedWriteListNew()
    begin
        Start();
        Assert.AreEqual('nb!E1{I Tm}2a,3a,s=c', ListPage('N k1 nb W C'), '');
    end;

    [Test]
    procedure VetoedWriteListGoToKey()
    begin
        Start();
        Assert.AreEqual('nb!E1 G2=No{I Tm}2a,3a,s=c', ListPage('N k1 nb G2 C'), '');
    end;

    [Test]
    procedure VetoedWriteListNext()
    begin
        Start();
        Assert.AreEqual('nb!E1 X=No{I Tm}2a,3a,s=c', ListPage('N k1 nb X C'), '');
    end;

    [Test]
    procedure VetoedWriteListPrevious()
    begin
        Start();
        Assert.AreEqual('nb!E1 P=No C!E10{I Tm}2a,3a,s=1/b', ListPage('N k1 nb P C'), '');
    end;

    [Test]
    procedure VetoedWriteListOK()
    begin
        Start();
        Assert.AreEqual('nb!E1{I Tm}2a,3a,s=1/b', ListPage('N k1 nb O'), '');
    end;

    [Test]
    procedure VetoedWritePartClose()
    begin
        Start();
        Assert.AreEqual('nb!E1 C!E10{I Tm}2a,3a,s=1/b', PartPage('N k1 nb C'), '');
    end;

    [Test]
    procedure VetoedWritePartAction()
    begin
        Start();
        Assert.AreEqual('nb!E1{I Tm}2a,3a,s=c', PartPage('N k1 nb A C'), '');
    end;

    [Test]
    procedure VetoedWritePartNew()
    begin
        Start();
        Assert.AreEqual('nb!E1{I Tm}2a,3a,s=c', PartPage('N k1 nb W C'), '');
    end;

    [Test]
    procedure VetoedWritePartGoToKey()
    begin
        Start();
        Assert.AreEqual('nb!E1 G2=No{I Tm}2a,3a,s=c', PartPage('N k1 nb G2 C'), '');
    end;

    [Test]
    procedure VetoedWritePartNext()
    begin
        Start();
        Assert.AreEqual('nb!E1 X=No{I Tm}2a,3a,s=c', PartPage('N k1 nb X C'), '');
    end;

    [Test]
    procedure VetoedWritePartPrevious()
    begin
        Start();
        Assert.AreEqual('nb!E1 P=No{I Tm}2a,3a,s=c', PartPage('N k1 nb P C'), '');
    end;

    [Test]
    procedure VetoedWritePartOK()
    begin
        Start();
        Assert.AreEqual('nb!E1{I Tm}2a,3a,s=1/b', PartPage('N k1 nb O'), '');
    end;

    // DelayedInsert on: the write and the call that leaves are silent. Only the action on a Card closes the page.

    [Test]
    procedure DelayedVetoCardClose()
    begin
        Start();
        Assert.AreEqual('{I Cl}2a,3a,s=c', CardDI('N k1 nb C'), '');
    end;

    [Test]
    procedure DelayedVetoCardAction()
    begin
        Start();
        Assert.AreEqual('C!E9{I A Cl}2a,3a,s=c', CardDI('N k1 nb A C'), '');
    end;

    [Test]
    procedure DelayedVetoListClose()
    begin
        Start();
        Assert.AreEqual('{I Cl}2a,3a,s=c', ListDI('N k1 nb C'), '');
    end;

    [Test]
    procedure DelayedVetoListAction()
    begin
        Start();
        Assert.AreEqual('{I A Cl}2a,3a,s=c', ListDI('N k1 nb A C'), '');
    end;

    [Test]
    procedure DelayedVetoPartClose()
    begin
        Start();
        Assert.AreEqual('{I Cl}2a,3a,s=c', PartDI('N k1 nb C'), '');
    end;

    [Test]
    procedure DelayedVetoPartAction()
    begin
        Start();
        Assert.AreEqual('{I A Cl}2a,3a,s=c', PartDI('N k1 nb A C'), '');
    end;

    // A vetoed insert on a key that already exists: with DelayedInsert off the stored row is modified.

    [Test]
    procedure VetoedWriteExistingKeyCard()
    begin
        Body('PI', 'exfalse');
        Assert.AreEqual('{I Tm Cl}1b,2a,3a,s=c', Card('E W k1 nb C'), '');
    end;

    [Test]
    procedure VetoedKeyOnlyExistingKeyCard()
    begin
        Body('PI', 'exfalse');
        Assert.AreEqual('{I Cl}1a,2a,3a,s=c', Card('E W k1 C'), '');
    end;

    [Test]
    procedure VetoedWriteExistingKeyList()
    begin
        Start();
        Assert.AreEqual('{I Tm Cl}1b,2a,3a,s=c', ListPage('E W k1 nb C'), '');
    end;

    [Test]
    procedure VetoedWriteExistingKeyPart()
    begin
        Start();
        Assert.AreEqual('{I Tm Cl}1b,2a,3a,s=c', PartPage('E W k1 nb C'), '');
    end;

    [Test]
    procedure DelayedVetoExistingKeyCard()
    begin
        Start();
        Assert.AreEqual('{I Cl}1a,2a,3a,s=c', CardDI('E W k1 nb C'), '');
    end;

    [Test]
    procedure DelayedVetoExistingKeyList()
    begin
        Start();
        Assert.AreEqual('{I Cl}1a,2a,3a,s=c', ListDI('E W k1 nb C'), '');
    end;

    [Test]
    procedure DelayedVetoExistingKeyPart()
    begin
        Start();
        Assert.AreEqual('{I Cl}1a,2a,3a,s=c', PartDI('E W k1 nb C'), '');
    end;

    // A page that AL code opens, a temporary list, OpenEdit and New, and a TestPage local to a try function.
    // A result is each step, ok or its error (cut as Note does it), then what had run until then, and the rows.

    [Test]
    [HandlerFunctions('ListModal')]
    procedure ModalListByVariableOwnNo()
    begin
        VetoStart('own');
        Note('run', RunListModal(false));
        Assert.AreEqual('run!TestValidation:Validation error for Field: ,  Message = ''The view is filter {I M Tm}  rows=2a,', Finish(), '');
    end;

    [Test]
    [HandlerFunctions('ListModal')]
    procedure ModalListByVariableExtensionNo()
    begin
        VetoStart('ext');
        Note('run', RunListModal(false));
        Assert.AreEqual('run!TestValidation:Validation error for Field: ,  Message = ''The view is filter {I M Tm}  rows=2a,', Finish(), '');
    end;

    [Test]
    [HandlerFunctions('ListModal')]
    procedure ModalListByVariableYesSaves()
    begin
        VetoStart('yes');
        Note('run', RunListModal(false));
        Assert.AreEqual('run=ok {I Ti M Tm}  rows=1b,2a,', Finish(), '');
    end;

    [Test]
    [HandlerFunctions('ListModal')]
    procedure LookupListOwnNo()
    begin
        VetoStart('own');
        Note('run', RunListModal(true));
        Assert.AreEqual('run=ok {I}  rows=2a,', Finish(), '');
    end;

    [Test]
    [HandlerFunctions('ListModal')]
    procedure LookupListExtensionNo()
    begin
        VetoStart('ext');
        Note('run', RunListModal(true));
        Assert.AreEqual('run=ok {I}  rows=2a,', Finish(), '');
    end;

    [Test]
    [HandlerFunctions('ListOpened')]
    procedure PageRunListOwnNo()
    begin
        VetoStart('own');
        Note('run', RunList());
        Assert.AreEqual('run!TestValidation:Validation error for Field: ,  Message = ''The view is filter {I M Tm}  rows=2a,', Finish(), '');
    end;

    [Test]
    [HandlerFunctions('ListOpened')]
    procedure PageRunListExtensionNo()
    begin
        VetoStart('ext');
        Note('run', RunList());
        Assert.AreEqual('run!TestValidation:Validation error for Field: ,  Message = ''The view is filter {I M Tm}  rows=2a,', Finish(), '');
    end;

    [Test]
    [HandlerFunctions('CardOpened')]
    procedure PageRunCardExtensionNo()
    begin
        VetoStart('ext');
        Note('run', RunCard());
        Assert.AreEqual('run!TestValidation:Validation error for Field: ,  Message = ''The view is filter {I M Tm}  rows=2a,', Finish(), '');
    end;

    [Test]
    procedure TemporaryListOpenNewOwnNo()
    var
        P: TestPage "PTA Open Temp List";
    begin
        VetoStart('own');
        P.OpenNew();
        P.Id.SetValue(1);
        Note('nb', TempName(P));
        Note('C', TempClose(P));
        Assert.AreEqual('nb!TestValidation:Validation error for Field: ,  Message = ''The view is filter {I} C!TestWrapped:The PTA Rule Row does not exist. Identification fields and values: {I M Tm}  rows=2a,', Finish(), '');
    end;

    [Test]
    procedure TemporaryListOpenNewExtensionNo()
    var
        P: TestPage "PTA Open Temp List";
    begin
        VetoStart('ext');
        P.OpenNew();
        P.Id.SetValue(1);
        Note('nb', TempName(P));
        Note('C', TempClose(P));
        Assert.AreEqual('nb!TestValidation:Validation error for Field: ,  Message = ''The view is filter {I} C!TestWrapped:The PTA Rule Row does not exist. Identification fields and values: {I M Tm}  rows=2a,', Finish(), '');
    end;

    [Test]
    procedure OpenEditNewExtensionNoSecondClose()
    var
        P: TestPage "PTA Open List";
    begin
        VetoStart('ext');
        P.OpenEdit();
        P.New();
        P.Id.SetValue(1);
        Note('nb', ListName(P, 'b'));
        Out += 'shows ' + P.Id.Value + '/' + P.Name.Value + ' ';
        Note('C', ListClose(P));
        Note('C2', ListClose(P));
        Assert.AreEqual('nb!TestValidation:Validation error for Field: ,  Message = ''The view is filter {I} shows 1/b C!TestWrapped:The PTA Rule Row does not exist. Identification fields and values: {I M Tm} C2=ok {I M Tm}  rows=2a,', Finish(), '');
    end;

    [Test]
    procedure OpenEditNewOwnNoThirdWrite()
    var
        P: TestPage "PTA Open List";
    begin
        VetoStart('own');
        P.OpenEdit();
        P.New();
        P.Id.SetValue(1);
        Note('nb', ListName(P, 'b'));
        Note('nc', ListName(P, 'c'));
        Note('C', ListClose(P));
        Assert.AreEqual('nb!TestValidation:Validation error for Field: ,  Message = ''The view is filter {I} nc=ok {I} C!TestWrapped:The PTA Rule Row does not exist. Identification fields and values: {I M Tm}  rows=2a,', Finish(), '');
    end;

    [Test]
    procedure LocalTestPageEditNewExtensionNo()
    begin
        VetoStart('ext');
        Note('try', LocalListEditNew());
        Assert.AreEqual('try!DB:RecordNotFound:The PTA Rule Row does not exist. Identification fields and values: {I M Tm}  rows=2a,', Finish(), '');
    end;

    [Test]
    procedure LocalTestPageOpenNewExtensionNo()
    begin
        VetoStart('ext');
        Note('try', LocalListOpenNew());
        Assert.AreEqual('try!DB:RecordNotFound:The PTA Rule Row does not exist. Identification fields and values: {I M Tm}  rows=2a,', Finish(), '');
    end;

    [Test]
    procedure LocalTestPageOpenNewOwnNo()
    begin
        VetoStart('own');
        Note('try', LocalListOpenNew());
        Assert.AreEqual('try!DB:RecordNotFound:The PTA Rule Row does not exist. Identification fields and values: {I M Tm}  rows=2a,', Finish(), '');
    end;

    [Test]
    procedure LocalTestPageCardOpenNewExtensionNo()
    begin
        VetoStart('ext');
        Note('try', LocalCardOpenNew());
        Assert.AreEqual('try!MissingUIHandler:Unhandled UI: Message The record that you tried to open is n {I M Tm}  rows=2a,', Finish(), '');
    end;

    // Row 2 alone, committed.
    local procedure VetoStart(Mode: Text)
    var
        Row: Record "PTA Rule Row";
    begin
        S.Init();
        S.ResetData(false);
        Row.Get(3);
        Row.Delete();
        S.SetBody('V', Mode);
        Out := '';
        Commit();
    end;

    // An error text is cut after 60 characters, or after 'values:' where it goes on with the key.
    local procedure Note(Step: Text; Ok: Boolean)
    var
        Msg: Text;
        Cut: Integer;
    begin
        if Ok then
            Out += Step + '=ok '
        else begin
            Msg := GetLastErrorText();
            Cut := StrPos(Msg, ' Identification fields and values:');
            if Cut > 0 then
                Msg := CopyStr(Msg, 1, Cut + StrLen(' Identification fields and values:') - 1)
            else
                Msg := CopyStr(Msg, 1, 60);
            Out += Step + '!' + GetLastErrorCode() + ':' + Msg + ' ';
        end;
        Out += '{' + S.Trace() + '} ';
    end;

    local procedure Finish(): Text
    var
        Row: Record "PTA Rule Row";
        Rows: Text;
    begin
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Id) + Row.Name + ',';
            until Row.Next() = 0;
        exit(Out + ' rows=' + Rows);
    end;

    [ModalPageHandler]
    procedure ListModal(var P: TestPage "PTA Open List")
    begin
        P.New();
        P.Id.SetValue(1);
        P.Name.SetValue('b');
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure ListOpened(var P: TestPage "PTA Open List")
    begin
        P.New();
        P.Id.SetValue(1);
        P.Name.SetValue('b');
        P.Close();
    end;

    [PageHandler]
    procedure CardOpened(var P: TestPage "PTA Open Card")
    begin
        P.New();
        P.Id.SetValue(1);
        P.Name.SetValue('b');
        P.Close();
    end;

    [TryFunction]
    local procedure RunListModal(AsLookup: Boolean)
    var
        L: Page "PTA Open List";
    begin
        L.LookupMode(AsLookup);
        L.RunModal();
    end;

    [TryFunction]
    local procedure RunList()
    begin
        Page.Run(Page::"PTA Open List");
    end;

    [TryFunction]
    local procedure RunCard()
    begin
        Page.Run(Page::"PTA Open Card");
    end;

    [TryFunction]
    local procedure TempName(var P: TestPage "PTA Open Temp List")
    begin
        P.Name.SetValue('b');
    end;

    [TryFunction]
    local procedure TempClose(var P: TestPage "PTA Open Temp List")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure ListName(var P: TestPage "PTA Open List"; NewName: Text)
    begin
        P.Name.SetValue(NewName);
    end;

    [TryFunction]
    local procedure ListClose(var P: TestPage "PTA Open List")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure LocalListEditNew()
    var
        P: TestPage "PTA Open List";
    begin
        P.OpenEdit();
        P.New();
        P.Id.SetValue(1);
        P.Name.SetValue('b');
        P.Close();
    end;

    [TryFunction]
    local procedure LocalListOpenNew()
    var
        P: TestPage "PTA Open List";
    begin
        P.OpenNew();
        P.Id.SetValue(1);
        P.Name.SetValue('b');
        P.Close();
    end;

    [TryFunction]
    local procedure LocalCardOpenNew()
    var
        P: TestPage "PTA Open Card";
    begin
        P.OpenNew();
        P.Id.SetValue(1);
        P.Name.SetValue('b');
        P.Close();
    end;

    local procedure Start()
    begin
        S.Init();
    end;

    // Clears every trigger and sets one. Body2 adds a second one.
    local procedure Body(Slot: Text; NewBody: Text)
    begin
        S.Init();
        S.SetBody(Slot, NewBody);
    end;

    local procedure Body2(Slot: Text; NewBody: Text)
    begin
        S.SetBody(Slot, NewBody);
    end;

    local procedure Card(Ops: Text): Text
    var
        D: Codeunit "PTA Rule Drive Card";
    begin
        exit(Run(D, Ops));
    end;

    local procedure ListPage(Ops: Text): Text
    var
        D: Codeunit "PTA Rule Drive List";
    begin
        exit(Run(D, Ops));
    end;

    local procedure PartPage(Ops: Text): Text
    var
        D: Codeunit "PTA Rule Drive Part";
    begin
        exit(Run(D, Ops));
    end;

    local procedure CardDI(Ops: Text): Text
    var
        D: Codeunit "PTA Rule Drive Card DI";
    begin
        exit(Run(D, Ops));
    end;

    local procedure ListDI(Ops: Text): Text
    var
        D: Codeunit "PTA Rule Drive List DI";
    begin
        exit(Run(D, Ops));
    end;

    local procedure PartDI(Ops: Text): Text
    var
        D: Codeunit "PTA Rule Drive Part DI";
    begin
        exit(Run(D, Ops));
    end;

    local procedure Run(Target: Interface "PTA Rule Page"; Ops: Text) Result: Text
    var
        Step: Codeunit "PTA Rule Step";
        Op: Text;
    begin
        // Rows 2 and 3 exist, and row 1 too when the case opens the page on existing rows.
        S.ResetData(Ops.StartsWith('E'));
        foreach Op in Ops.Split(' ') do begin
            Step.SetUp(Target, Op);
            Commit();
            ClearLastError();
            if Step.Run() then begin
                if Step.GetOut() <> '' then
                    Result += ' ' + Op + '=' + Step.GetOut();
            end else
                Result += ' ' + Op + '!' + S.ErrorTag(GetLastErrorCode() + ':' + GetLastErrorText());
        end;
        Result += '{' + S.Trace() + '}' + S.Dump();
        Step.SetUp(Target, '?');
        Commit();
        if Step.Run() then
            Result += 's=' + Step.GetOut()
        else
            Result += 's=c';
        Result := Result.TrimStart();
    end;
}
