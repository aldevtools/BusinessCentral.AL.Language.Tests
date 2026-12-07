// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: none; own objects 81116..81125 (XRK K Row, the table extension, the log and subscriber codeunits, the page, XRK K Tests and XRK K Child)
// local object: the field kinds, the subscribers and the callers of the Validate are what is under test.
// Probe (al-runner issue 6924, risk 1 of the xRec work, round 1 of the review): the xRec an OnAfterValidateEvent subscriber and
//   the table procedure it calls read, for three field kinds (a table extension field without OnValidate trigger, a table
//   extension field with its own OnValidate trigger, a base field without OnValidate trigger), under five callers of the Validate
//   (Validate(Field) after an assignment, FieldRef.Validate, the write of a TestPage control, a page action, a subscriber of
//   OnAfterModifyEvent) and four record states (after Get, never inserted, temporary, after FindFirst), and the record after its own
//   Insert and one or two Renames of its key, with and without a related row of another table. The controls are the
//   Validate(Field, Value) cells after Insert. Each cell logs 'A' the subscriber and 'X' the table procedure as
//   x=<xRec> r=<Rec>, a record as Val/Name/Plain/"Ext Plain"/"Ext Trig" (Code:Val/... in the Rename cells).
// Facts (measured on 29.0, 28.5 and 27.5, identical): see the Expect lines. The subscriber and the table procedure read the same
//   xRec, the before-image of the Validate; the Validate(Field) of an assigned field shows the assigned value in xRec as well.
// BC versions: 27.5, 28.5, 29.0
table 81116 "XRK K Row"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Val; Code[20]) { }
        field(3; Name; Text[30]) { }
        field(4; Plain; Code[20]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }

    procedure ReadX()
    var
        Log: Codeunit "XRK K Log";
    begin
        Log.Put('X x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
    end;
}

tableextension 81117 "XRK K Row Ext" extends "XRK K Row"
{
    fields
    {
        field(81116; "Ext Plain"; Code[20]) { }
        field(81117; "Ext Trig"; Code[20])
        {
            trigger OnValidate()
            begin
            end;
        }
    }
}

codeunit 81118 "XRK K Log"
{
    SingleInstance = true;

    var
        Got: Text;
        CurMode: Text;

    procedure Reset(NewMode: Text)
    begin
        Got := '';
        CurMode := NewMode;
    end;

    procedure Mode(): Text
    begin
        exit(CurMode);
    end;

    procedure Put(Value: Text)
    begin
        Got += Value + ';';
    end;

    procedure Value(): Text
    begin
        exit(Got);
    end;

    procedure Fmt(Row: Record "XRK K Row"): Text
    begin
        if CurMode = 'rename' then
            exit(Row."Code" + ':' + Row.Val + '/' + Row.Name + '/' + Row.Plain + '/' + Row."Ext Plain" + '/' + Row."Ext Trig");
        exit(Row.Val + '/' + Row.Name + '/' + Row.Plain + '/' + Row."Ext Plain" + '/' + Row."Ext Trig");
    end;
}

// The subscriber forms the cells of the kinds measured: three parameters in a codeunit that is not SingleInstance (the table
// extension fields), (var Rec; var xRec) in a SingleInstance codeunit (the base field).
codeunit 81119 "XRK K Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"XRK K Row", 'OnAfterValidateEvent', 'Ext Plain', false, false)]
    local procedure AfterExtPlain(var Rec: Record "XRK K Row"; var xRec: Record "XRK K Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XRK K Log";
    begin
        Log.Put('A x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
        Rec.ReadX();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRK K Row", 'OnAfterValidateEvent', 'Ext Trig', false, false)]
    local procedure AfterExtTrig(var Rec: Record "XRK K Row"; var xRec: Record "XRK K Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XRK K Log";
    begin
        Log.Put('A x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
        Rec.ReadX();
    end;
}

codeunit 81120 "XRK K Subs Single"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Table, Database::"XRK K Row", 'OnAfterValidateEvent', 'Plain', false, false)]
    local procedure AfterPlain(var Rec: Record "XRK K Row"; var xRec: Record "XRK K Row")
    var
        Log: Codeunit "XRK K Log";
    begin
        Log.Put('A x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
        Rec.ReadX();
    end;
}

// Validates a field of the record in the OnAfterModifyEvent of the table.
codeunit 81121 "XRK K Modify Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"XRK K Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterModify(var Rec: Record "XRK K Row"; var xRec: Record "XRK K Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "XRK K Log";
    begin
        case Log.Mode() of
            'modify-ext-plain':
                Rec.Validate("Ext Plain", 'e1');
            'modify-ext-trig':
                Rec.Validate("Ext Trig", 't1');
            'modify-plain':
                Rec.Validate(Plain, 'p1');
        end;
    end;
}

page 81122 "XRK K Card"
{
    PageType = Card;
    SourceTable = "XRK K Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Plain; Rec.Plain) { ApplicationArea = All; }
            field("Ext Plain"; Rec."Ext Plain") { ApplicationArea = All; }
            field("Ext Trig"; Rec."Ext Trig") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "XRK K Log";
                begin
                    case Log.Mode() of
                        'action-ext-plain':
                            Rec.Validate("Ext Plain", 'e1');
                        'action-ext-trig':
                            Rec.Validate("Ext Trig", 't1');
                        'action-plain':
                            Rec.Validate(Plain, 'p1');
                    end;
                end;
            }
        }
    }
}

codeunit 81123 "XRK K Help"
{
    var
        Log: Codeunit "XRK K Log";

    // The stored row: Val v0, Name n0, Plain p0, Ext Plain e0, Ext Trig t0.
    procedure Stored(var R: Record "XRK K Row")
    begin
        R.DeleteAll();
        R.Init();
        R."Code" := 'A';
        R.Val := 'v0';
        R.Name := 'n0';
        R.Plain := 'p0';
        R."Ext Plain" := 'e0';
        R."Ext Trig" := 't0';
        R.Insert();
    end;

    // A record that was never inserted.
    procedure Fresh(var R: Record "XRK K Row")
    begin
        R.DeleteAll();
        R.Init();
        R."Code" := 'B';
        R.Val := 'v0';
        R.Name := 'n0';
        R.Plain := 'p0';
        R."Ext Plain" := 'e0';
        R."Ext Trig" := 't0';
    end;

    procedure Expect(Want: Text)
    begin
        if Log.Value() <> Want then
            Error('xRec read %1, expected %2', Log.Value(), Want);
    end;
}

codeunit 81124 "XRK K Tests"
{
    Subtype = Test;

    var
        H: Codeunit "XRK K Help";
        Log: Codeunit "XRK K Log";

    // The Validate runs in the test codeunit's own procedures. Kind 1: the table extension field without trigger, 2: with its
    // own trigger, 3: the base field without trigger.
    local procedure ValidateTwoArguments(var R: Record "XRK K Row"; Kind: Integer)
    begin
        case Kind of
            1:
                R.Validate("Ext Plain", 'e1');
            2:
                R.Validate("Ext Trig", 't1');
            3:
                R.Validate(Plain, 'p1');
        end;
    end;

    local procedure ValidateOneArgument(var R: Record "XRK K Row"; Kind: Integer)
    begin
        case Kind of
            1:
                begin
                    R."Ext Plain" := 'e1';
                    R.Validate("Ext Plain");
                end;
            2:
                begin
                    R."Ext Trig" := 't1';
                    R.Validate("Ext Trig");
                end;
            3:
                begin
                    R.Plain := 'p1';
                    R.Validate(Plain);
                end;
        end;
    end;

    local procedure ValidateFieldRef(var R: Record "XRK K Row"; Kind: Integer)
    var
        RR: RecordRef;
    begin
        RR.GetTable(R);
        case Kind of
            1:
                RR.Field(R.FieldNo("Ext Plain")).Validate('e1');
            2:
                RR.Field(R.FieldNo("Ext Trig")).Validate('t1');
            3:
                RR.Field(R.FieldNo(Plain)).Validate('p1');
        end;
        RR.SetTable(R);
    end;

    local procedure ValidateTestPage(Kind: Integer)
    var
        TP: TestPage "XRK K Card";
    begin
        TP.OpenEdit();
        TP.GoToKey('A');
        case Kind of
            1:
                TP."Ext Plain".SetValue('e1');
            2:
                TP."Ext Trig".SetValue('t1');
            3:
                TP.Plain.SetValue('p1');
        end;
        TP.Close();
    end;

    local procedure ValidateAction(Kind: Integer)
    var
        TP: TestPage "XRK K Card";
    begin
        TP.OpenEdit();
        TP.GoToKey('A');
        TP.Go.Invoke();
        TP.Close();
    end;

    // Controls: Record.Validate(Field, Value) from the test after Insert, as the pinned cells.
    [Test]
    procedure C_ExtPlain_AfterInsert()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        R.Name := 'mid';
        Log.Reset('');
        ValidateTwoArguments(R, 1);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure C_ExtTrig_AfterInsert()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        R.Name := 'mid';
        Log.Reset('');
        ValidateTwoArguments(R, 2);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure C_Plain_AfterInsert()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        R.Name := 'mid';
        Log.Reset('');
        ValidateTwoArguments(R, 3);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    // The callers (H1): the one-argument Validate, FieldRef.Validate, the write of a TestPage control, a page action, a
    // subscriber of the OnAfterModifyEvent.
    [Test]
    procedure Caller_ExtPlain_OneArgument()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        R.Name := 'mid';
        Log.Reset('');
        ValidateOneArgument(R, 1);
        H.Expect('A x=V0/mid/P0/E1/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E1/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Caller_ExtTrig_OneArgument()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        R.Name := 'mid';
        Log.Reset('');
        ValidateOneArgument(R, 2);
        H.Expect('A x=V0/mid/P0/E0/T1 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T1 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Caller_Plain_OneArgument()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        R.Name := 'mid';
        Log.Reset('');
        ValidateOneArgument(R, 3);
        H.Expect('A x=V0/mid/P1/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P1/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    [Test]
    procedure Caller_ExtPlain_FieldRef()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        R.Name := 'mid';
        Log.Reset('');
        ValidateFieldRef(R, 1);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Caller_ExtTrig_FieldRef()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        R.Name := 'mid';
        Log.Reset('');
        ValidateFieldRef(R, 2);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Caller_Plain_FieldRef()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        R.Name := 'mid';
        Log.Reset('');
        ValidateFieldRef(R, 3);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    [Test]
    procedure Caller_ExtPlain_TestPageSetValue()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        Log.Reset('');
        ValidateTestPage(1);
        H.Expect('A x=V0/n0/P0/E0/T0 r=V0/n0/P0/E1/T0;X x=V0/n0/P0/E0/T0 r=V0/n0/P0/E1/T0;');
    end;

    [Test]
    procedure Caller_ExtTrig_TestPageSetValue()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        Log.Reset('');
        ValidateTestPage(2);
        H.Expect('A x=V0/n0/P0/E0/T0 r=V0/n0/P0/E0/T1;X x=V0/n0/P0/E0/T0 r=V0/n0/P0/E0/T1;');
    end;

    [Test]
    procedure Caller_Plain_TestPageSetValue()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        Log.Reset('');
        ValidateTestPage(3);
        H.Expect('A x=V0/n0/P0/E0/T0 r=V0/n0/P1/E0/T0;X x=V0/n0/P0/E0/T0 r=V0/n0/P1/E0/T0;');
    end;

    [Test]
    procedure Caller_ExtPlain_PageAction()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        Log.Reset('action-ext-plain');
        ValidateAction(1);
        H.Expect('A x=V0/n0/P0/E0/T0 r=V0/n0/P0/E1/T0;X x=V0/n0/P0/E0/T0 r=V0/n0/P0/E1/T0;');
    end;

    [Test]
    procedure Caller_ExtTrig_PageAction()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        Log.Reset('action-ext-trig');
        ValidateAction(2);
        H.Expect('A x=V0/n0/P0/E0/T0 r=V0/n0/P0/E0/T1;X x=V0/n0/P0/E0/T0 r=V0/n0/P0/E0/T1;');
    end;

    [Test]
    procedure Caller_Plain_PageAction()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        Log.Reset('action-plain');
        ValidateAction(3);
        H.Expect('A x=V0/n0/P0/E0/T0 r=V0/n0/P1/E0/T0;X x=V0/n0/P0/E0/T0 r=V0/n0/P1/E0/T0;');
    end;

    [Test]
    procedure Caller_ExtPlain_AfterModifySubscriber()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        R.Name := 'mid';
        Log.Reset('modify-ext-plain');
        R.Modify(true);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Caller_ExtTrig_AfterModifySubscriber()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        R.Name := 'mid';
        Log.Reset('modify-ext-trig');
        R.Modify(true);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Caller_Plain_AfterModifySubscriber()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        R.Name := 'mid';
        Log.Reset('modify-plain');
        R.Modify(true);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    // The record states (H2): after Get (the extension field without trigger is pinned there), a record never inserted, a
    // temporary record, a record read by FindFirst.
    [Test]
    procedure State_ExtTrig_AfterGet()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        Clear(R);
        R.Get('A');
        R.Name := 'mid';
        Log.Reset('');
        ValidateTwoArguments(R, 2);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure State_Plain_AfterGet()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        Clear(R);
        R.Get('A');
        R.Name := 'mid';
        Log.Reset('');
        ValidateTwoArguments(R, 3);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    [Test]
    procedure State_ExtPlain_Fresh()
    var
        R: Record "XRK K Row";
    begin
        H.Fresh(R);
        R.Name := 'mid';
        Log.Reset('');
        ValidateTwoArguments(R, 1);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure State_ExtTrig_Fresh()
    var
        R: Record "XRK K Row";
    begin
        H.Fresh(R);
        R.Name := 'mid';
        Log.Reset('');
        ValidateTwoArguments(R, 2);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure State_Plain_Fresh()
    var
        R: Record "XRK K Row";
    begin
        H.Fresh(R);
        R.Name := 'mid';
        Log.Reset('');
        ValidateTwoArguments(R, 3);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    [Test]
    procedure State_ExtPlain_Temporary()
    var
        T: Record "XRK K Row" temporary;
    begin
        H.Fresh(T);
        T.Insert();
        T.Name := 'mid';
        Log.Reset('');
        ValidateTwoArguments(T, 1);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure State_ExtTrig_Temporary()
    var
        T: Record "XRK K Row" temporary;
    begin
        H.Fresh(T);
        T.Insert();
        T.Name := 'mid';
        Log.Reset('');
        ValidateTwoArguments(T, 2);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure State_Plain_Temporary()
    var
        T: Record "XRK K Row" temporary;
    begin
        H.Fresh(T);
        T.Insert();
        T.Name := 'mid';
        Log.Reset('');
        ValidateTwoArguments(T, 3);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    [Test]
    procedure State_ExtPlain_FindFirst()
    var
        R: Record "XRK K Row";
        Found: Record "XRK K Row";
    begin
        H.Stored(R);
        Found.FindFirst();
        Found.Name := 'mid';
        Log.Reset('');
        ValidateTwoArguments(Found, 1);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure State_ExtTrig_FindFirst()
    var
        R: Record "XRK K Row";
        Found: Record "XRK K Row";
    begin
        H.Stored(R);
        Found.FindFirst();
        Found.Name := 'mid';
        Log.Reset('');
        ValidateTwoArguments(Found, 2);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure State_Plain_FindFirst()
    var
        R: Record "XRK K Row";
        Found: Record "XRK K Row";
    begin
        H.Stored(R);
        Found.FindFirst();
        Found.Name := 'mid';
        Log.Reset('');
        ValidateTwoArguments(Found, 3);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    // A plain Rename of an own-inserted record, one or two, then Validate(Field, Value) from the test: the buffer after Insert
    // (the C_* controls) with the key moved; 'rename' mode shows the primary key too (Code:Val/...).
    [Test]
    procedure Rename_ExtPlain_AfterRename()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        R.Rename('Z');
        R.Name := 'mid';
        Log.Reset('rename');
        ValidateTwoArguments(R, 1);
        H.Expect('A x=Z:V0/mid/P0/E0/T0 r=Z:V0/mid/P0/E1/T0;X x=Z:V0/mid/P0/E0/T0 r=Z:V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Rename_ExtTrig_AfterRename()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        R.Rename('Z');
        R.Name := 'mid';
        Log.Reset('rename');
        ValidateTwoArguments(R, 2);
        H.Expect('A x=Z:V0/mid/P0/E0/T0 r=Z:V0/mid/P0/E0/T1;X x=Z:V0/mid/P0/E0/T0 r=Z:V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Rename_Plain_AfterRename()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        R.Rename('Z');
        R.Name := 'mid';
        Log.Reset('rename');
        ValidateTwoArguments(R, 3);
        H.Expect('A x=Z:V0/mid/P0/E0/T0 r=Z:V0/mid/P1/E0/T0;X x=Z:V0/mid/P0/E0/T0 r=Z:V0/mid/P1/E0/T0;');
    end;

    [Test]
    procedure Rename_ExtPlain_AfterTwoRenames()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        R.Rename('Z');
        R.Rename('Y');
        R.Name := 'mid';
        Log.Reset('rename');
        ValidateTwoArguments(R, 1);
        H.Expect('A x=Y:V0/mid/P0/E0/T0 r=Y:V0/mid/P0/E1/T0;X x=Y:V0/mid/P0/E0/T0 r=Y:V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Rename_ExtTrig_AfterTwoRenames()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        R.Rename('Z');
        R.Rename('Y');
        R.Name := 'mid';
        Log.Reset('rename');
        ValidateTwoArguments(R, 2);
        H.Expect('A x=Y:V0/mid/P0/E0/T0 r=Y:V0/mid/P0/E0/T1;X x=Y:V0/mid/P0/E0/T0 r=Y:V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Rename_Plain_AfterTwoRenames()
    var
        R: Record "XRK K Row";
    begin
        H.Stored(R);
        R.Rename('Z');
        R.Rename('Y');
        R.Name := 'mid';
        Log.Reset('rename');
        ValidateTwoArguments(R, 3);
        H.Expect('A x=Y:V0/mid/P0/E0/T0 r=Y:V0/mid/P1/E0/T0;X x=Y:V0/mid/P0/E0/T0 r=Y:V0/mid/P1/E0/T0;');
    end;

    // The same with a row of another table related to the key (TableRelation), which the Rename rewrites.
    [Test]
    procedure Rename_ExtPlain_AfterRenameWithRelatedRow()
    var
        R: Record "XRK K Row";
        Child: Record "XRK K Child";
    begin
        H.Stored(R);
        Child.DeleteAll();
        Child.Parent := 'A';
        Child.Insert();
        R.Rename('Z');
        R.Name := 'mid';
        Log.Reset('rename');
        ValidateTwoArguments(R, 1);
        H.Expect('A x=Z:V0/mid/P0/E0/T0 r=Z:V0/mid/P0/E1/T0;X x=Z:V0/mid/P0/E0/T0 r=Z:V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Rename_ExtTrig_AfterRenameWithRelatedRow()
    var
        R: Record "XRK K Row";
        Child: Record "XRK K Child";
    begin
        H.Stored(R);
        Child.DeleteAll();
        Child.Parent := 'A';
        Child.Insert();
        R.Rename('Z');
        R.Name := 'mid';
        Log.Reset('rename');
        ValidateTwoArguments(R, 2);
        H.Expect('A x=Z:V0/mid/P0/E0/T0 r=Z:V0/mid/P0/E0/T1;X x=Z:V0/mid/P0/E0/T0 r=Z:V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Rename_Plain_AfterRenameWithRelatedRow()
    var
        R: Record "XRK K Row";
        Child: Record "XRK K Child";
    begin
        H.Stored(R);
        Child.DeleteAll();
        Child.Parent := 'A';
        Child.Insert();
        R.Rename('Z');
        R.Name := 'mid';
        Log.Reset('rename');
        ValidateTwoArguments(R, 3);
        H.Expect('A x=Z:V0/mid/P0/E0/T0 r=Z:V0/mid/P1/E0/T0;X x=Z:V0/mid/P0/E0/T0 r=Z:V0/mid/P1/E0/T0;');
    end;

    // A temporary record after its own Insert and a Rename of its key (one or two), or a Modify (the field Name changed), then
    // Validate(Field, Value), next to State_*_Temporary (Insert, field assignment). Measured on 27.5, 28.5 and 29.0, identical.

    [Test]
    procedure State_ExtPlain_Temporary_AfterRename()
    var
        T: Record "XRK K Row" temporary;
    begin
        H.Fresh(T);
        T.Insert();
        T.Rename('Z');
        T.Name := 'mid';
        Log.Reset('rename');
        ValidateTwoArguments(T, 1);
        H.Expect('A x=Z:V0/mid/P0/E0/T0 r=Z:V0/mid/P0/E1/T0;X x=Z:V0/mid/P0/E0/T0 r=Z:V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure State_ExtTrig_Temporary_AfterRename()
    var
        T: Record "XRK K Row" temporary;
    begin
        H.Fresh(T);
        T.Insert();
        T.Rename('Z');
        T.Name := 'mid';
        Log.Reset('rename');
        ValidateTwoArguments(T, 2);
        H.Expect('A x=Z:V0/mid/P0/E0/T0 r=Z:V0/mid/P0/E0/T1;X x=Z:V0/mid/P0/E0/T0 r=Z:V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure State_Plain_Temporary_AfterRename()
    var
        T: Record "XRK K Row" temporary;
    begin
        H.Fresh(T);
        T.Insert();
        T.Rename('Z');
        T.Name := 'mid';
        Log.Reset('rename');
        ValidateTwoArguments(T, 3);
        H.Expect('A x=Z:V0/mid/P0/E0/T0 r=Z:V0/mid/P1/E0/T0;X x=Z:V0/mid/P0/E0/T0 r=Z:V0/mid/P1/E0/T0;');
    end;

    [Test]
    procedure State_ExtPlain_Temporary_AfterTwoRenames()
    var
        T: Record "XRK K Row" temporary;
    begin
        H.Fresh(T);
        T.Insert();
        T.Rename('Z');
        T.Rename('Y');
        T.Name := 'mid';
        Log.Reset('rename');
        ValidateTwoArguments(T, 1);
        H.Expect('A x=Y:V0/mid/P0/E0/T0 r=Y:V0/mid/P0/E1/T0;X x=Y:V0/mid/P0/E0/T0 r=Y:V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure State_ExtTrig_Temporary_AfterTwoRenames()
    var
        T: Record "XRK K Row" temporary;
    begin
        H.Fresh(T);
        T.Insert();
        T.Rename('Z');
        T.Rename('Y');
        T.Name := 'mid';
        Log.Reset('rename');
        ValidateTwoArguments(T, 2);
        H.Expect('A x=Y:V0/mid/P0/E0/T0 r=Y:V0/mid/P0/E0/T1;X x=Y:V0/mid/P0/E0/T0 r=Y:V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure State_Plain_Temporary_AfterTwoRenames()
    var
        T: Record "XRK K Row" temporary;
    begin
        H.Fresh(T);
        T.Insert();
        T.Rename('Z');
        T.Rename('Y');
        T.Name := 'mid';
        Log.Reset('rename');
        ValidateTwoArguments(T, 3);
        H.Expect('A x=Y:V0/mid/P0/E0/T0 r=Y:V0/mid/P1/E0/T0;X x=Y:V0/mid/P0/E0/T0 r=Y:V0/mid/P1/E0/T0;');
    end;

    [Test]
    procedure State_ExtPlain_Temporary_AfterModify()
    var
        T: Record "XRK K Row" temporary;
    begin
        H.Fresh(T);
        T.Insert();
        T.Name := 'm1';
        T.Modify();
        T.Name := 'mid';
        Log.Reset('rename');
        ValidateTwoArguments(T, 1);
        H.Expect('A x=B:V0/mid/P0/E0/T0 r=B:V0/mid/P0/E1/T0;X x=B:V0/mid/P0/E0/T0 r=B:V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure State_ExtTrig_Temporary_AfterModify()
    var
        T: Record "XRK K Row" temporary;
    begin
        H.Fresh(T);
        T.Insert();
        T.Name := 'm1';
        T.Modify();
        T.Name := 'mid';
        Log.Reset('rename');
        ValidateTwoArguments(T, 2);
        H.Expect('A x=B:V0/mid/P0/E0/T0 r=B:V0/mid/P0/E0/T1;X x=B:V0/mid/P0/E0/T0 r=B:V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure State_Plain_Temporary_AfterModify()
    var
        T: Record "XRK K Row" temporary;
    begin
        H.Fresh(T);
        T.Insert();
        T.Name := 'm1';
        T.Modify();
        T.Name := 'mid';
        Log.Reset('rename');
        ValidateTwoArguments(T, 3);
        H.Expect('A x=B:V0/mid/P0/E0/T0 r=B:V0/mid/P1/E0/T0;X x=B:V0/mid/P0/E0/T0 r=B:V0/mid/P1/E0/T0;');
    end;
}

// A table with a relation to the key of XRK K Row: a Rename of the row rewrites the related row.
table 81125 "XRK K Child"
{
    fields
    {
        field(1; Parent; Code[20]) { TableRelation = "XRK K Row"."Code"; }
    }
    keys { key(PK; Parent) { Clustered = true; } }
}
