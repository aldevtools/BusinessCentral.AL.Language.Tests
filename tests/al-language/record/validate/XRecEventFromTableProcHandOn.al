// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 71734..71742 (LT XHE Row, LT XHE Row Ext, LT XHE Log, LT XHE Reader,
//   LT XHE Subs, LT XHE Subs Two, LT XHE Library, LT XHE Hand On Tests, LT XHE Manual Subs)
// local object: the field triggers, the table procedure that raises the event, the table extension procedures, the codeunit that
//   gets Rec and xRec by var and the subscribers that read xRec are what is under test.
// Probe (al-runner issue 6924, follow-up to XRecFramesToRaise.al and XRecTableProcThroughSubscriber.al): two shapes of a partner
//   suite that those files stop one step short of.
//   A. A field OnValidate (T for Val, G for Region) calls a table procedure (P) that raises OnBeforeCheck(var Rec, var IsHandled).
//      The subscriber calls a table extension procedure on the record, and that procedure does not read xRec itself: it hands Rec
//      and xRec on by var to a codeunit, which reads xRec (H). Base Application's shape: a Vendor field OnValidate calls
//      VATRegistrationValidation, which raises OnBeforeVATRegistrationValidation(Rec, IsHandled). P2 is the table procedure after
//      the raise (with h = IsHandled), T2 / G2 the trigger after the call.
//   B. A subscriber of OnAfterValidateEvent (A) or OnBeforeValidateEvent (B) of a field that a table extension declares, without
//      and with an OnValidate trigger of its own (XT), calls a table procedure (P; N through a local procedure) and a table
//      extension procedure (X) on Rec, which read xRec. The Validate is called from the test codeunit.
//   Every site logs xRec and Rec as Code/Val/Region/Name/Ext Plain/Ext Trig. The stored row R1 holds OLD/BE/OLDN; the record
//   variable gets Name MID before the Validate, so a read of the stored row shows apart from the record's before-image.
// Cells:
//   - A after Insert (the record variable as Insert left it), after Get and on a fresh record that was never inserted;
//   - A with the subscriber setting IsHandled; with the codeunit assigning a field of Rec after its read; with the codeunit
//     assigning a field of xRec after its read; with the table extension procedure reading xRec itself before it hands on;
//   - A twice on one record: Validate of Region and then of Val, whose triggers call the same table procedure;
//   - A from a codeunit procedure that inserts the row with Insert(true), validates a field without trigger, then Region and Val;
//   - A on an event with two subscribers in two codeunits: the first does nothing, the second hands on;
//   - A on an event with three parameters (var Row, var IsHandled, CallingFieldNo: the Base Application shape) whose subscriber
//     declares a leading part only: the first two (leaves out the trailing CallingFieldNo, sets IsHandled) or the first one
//     (leaves out the var IsHandled and CallingFieldNo);
//   - B on the extension field without trigger: after Insert, after Get, fresh, through a local table procedure, after an earlier
//     Validate of a base field, and from OnBeforeValidateEvent;
//   - B on the extension field with its own OnValidate trigger, from OnAfterValidateEvent and from OnBeforeValidateEvent;
//   - A on the three-parameter event with a manually bound subscriber (EventSubscriberInstance = Manual, BindSubscription) that
//     declares a leading part only (one or two trailing parameters left out), and the same subscriber not bound as control.
// Facts (measured on BC 27.5, 28.5 and 29.0 by CI, identical): every site reads the before-image of the Validate that runs:
//   the trigger, the table procedure, the subscriber, the table extension procedure and the codeunit that gets xRec by var
//   all read the same record, not the stored row and not a copy of Rec. An assignment to xRec in that codeunit shows in the
//   table procedure and in the trigger after the call. A subscriber that declares a leading part of the publisher's
//   parameters runs (bound statically or manually); the same manual subscriber not bound does not.
// BC versions: 27.5, 28.5, 29.0

table 71734 "LT XHE Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Val; Code[20])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XHE Log";
            begin
                Log.Site('T', xRec, Rec);
                case Log.Mode() of
                    'two':
                        CheckProcTwo();
                    'lead1', 'lead2', 'lead-m1', 'lead-m2':
                        CheckProcLead();
                    else
                        CheckProc();
                end;
                Log.Site('T2', xRec, Rec);
            end;
        }
        field(3; Region; Code[10])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XHE Log";
            begin
                Log.Site('G', xRec, Rec);
                CheckProc();
                Log.Site('G2', xRec, Rec);
            end;
        }
        field(4; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    procedure CheckProc()
    var
        Log: Codeunit "LT XHE Log";
        IsHandled: Boolean;
    begin
        Log.Site('P', xRec, Rec);
        OnBeforeCheck(Rec, IsHandled);
        Log.Add('P2 x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec) + ' h=' + Format(IsHandled, 0, 9));
    end;

    procedure CheckProcTwo()
    var
        Log: Codeunit "LT XHE Log";
        IsHandled: Boolean;
    begin
        Log.Site('P', xRec, Rec);
        OnBeforeCheckTwo(Rec, IsHandled);
        Log.Add('P2 x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec) + ' h=' + Format(IsHandled, 0, 9));
    end;

    procedure CheckProcLead()
    var
        Log: Codeunit "LT XHE Log";
        IsHandled: Boolean;
    begin
        Log.Site('P', xRec, Rec);
        OnBeforeCheckLead(Rec, IsHandled, CurrFieldNo);
        Log.Add('P2 x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec) + ' h=' + Format(IsHandled, 0, 9));
    end;

    procedure TblRead(Tag: Text)
    var
        Log: Codeunit "LT XHE Log";
    begin
        Log.Site(Tag, xRec, Rec);
    end;

    procedure TblReadNested(Tag: Text)
    begin
        InnerRead(Tag);
    end;

    local procedure InnerRead(Tag: Text)
    var
        Log: Codeunit "LT XHE Log";
    begin
        Log.Site(Tag, xRec, Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeCheck(var Row: Record "LT XHE Row"; var IsHandled: Boolean)
    begin
    end;

    // The Base Application shape: OnBeforeVATRegistrationValidation(var Vendor; var IsHandled; CurrFieldNo: Integer).
    [IntegrationEvent(false, false)]
    local procedure OnBeforeCheckLead(var Row: Record "LT XHE Row"; var IsHandled: Boolean; CallingFieldNo: Integer)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeCheckTwo(var Row: Record "LT XHE Row"; var IsHandled: Boolean)
    begin
    end;
}

tableextension 71735 "LT XHE Row Ext" extends "LT XHE Row"
{
    fields
    {
        field(71734; "Ext Plain"; Integer) { DataClassification = SystemMetadata; }
        field(71735; "Ext Trig"; Integer)
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "LT XHE Log";
            begin
                Log.Site('XT', xRec, Rec);
            end;
        }
    }

    procedure ExtRead(Tag: Text)
    var
        Log: Codeunit "LT XHE Log";
    begin
        Log.Site(Tag, xRec, Rec);
    end;

    procedure ExtHandOn(Tag: Text)
    var
        Reader: Codeunit "LT XHE Reader";
    begin
        Reader.Read(Rec, xRec, Tag);
    end;
}

codeunit 71736 "LT XHE Log"
{
    SingleInstance = true;

    var
        Lines: Text;
        CurMode: Text;

    procedure Reset(NewMode: Text)
    begin
        Lines := '';
        CurMode := NewMode;
    end;

    procedure Mode(): Text
    begin
        exit(CurMode);
    end;

    procedure Add(Line: Text)
    begin
        Lines += Line + ';';
    end;

    procedure Site(Tag: Text; xRow: Record "LT XHE Row"; Row: Record "LT XHE Row")
    begin
        Add(Tag + ' x=' + Fmt(xRow) + ' r=' + Fmt(Row));
    end;

    procedure Fmt(R: Record "LT XHE Row"): Text
    begin
        exit(R."Code" + '/' + R.Val + '/' + R.Region + '/' + R.Name + '/' + Format(R."Ext Plain", 0, 9) + '/' + Format(R."Ext Trig", 0, 9));
    end;

    procedure Text(): Text
    begin
        exit(Lines);
    end;
}

codeunit 71737 "LT XHE Reader"
{
    procedure Read(var Row: Record "LT XHE Row"; var xRow: Record "LT XHE Row"; Tag: Text)
    var
        Log: Codeunit "LT XHE Log";
    begin
        Log.Site(Tag, xRow, Row);
        case Log.Mode() of
            'hand-assign':
                Row.Name := 'SUB';
            'hand-xassign':
                xRow.Name := 'XSET';
        end;
    end;
}

codeunit 71738 "LT XHE Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XHE Row", 'OnBeforeCheck', '', false, false)]
    local procedure OnBeforeCheck(var Row: Record "LT XHE Row"; var IsHandled: Boolean)
    var
        Log: Codeunit "LT XHE Log";
    begin
        case Log.Mode() of
            'hand', 'hand-xassign':
                Row.ExtHandOn('H');
            'hand-handled', 'hand-assign':
                begin
                    Row.ExtHandOn('H');
                    IsHandled := true;
                end;
            'read-hand':
                begin
                    Row.ExtRead('E');
                    Row.ExtHandOn('H');
                end;
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XHE Row", 'OnBeforeCheckTwo', '', false, false)]
    local procedure OnBeforeCheckTwo(var Row: Record "LT XHE Row"; var IsHandled: Boolean)
    begin
    end;

    // Declares the first two of the publisher's three parameters: leaves out the trailing CallingFieldNo.
    [EventSubscriber(ObjectType::Table, Database::"LT XHE Row", 'OnBeforeCheckLead', '', false, false)]
    local procedure OnBeforeCheckLeadOneLeftOut(var Row: Record "LT XHE Row"; var IsHandled: Boolean)
    var
        Log: Codeunit "LT XHE Log";
    begin
        if Log.Mode() <> 'lead1' then
            exit;
        Row.ExtHandOn('H');
        IsHandled := true;
    end;

    // Declares only the first of the publisher's three parameters: leaves out the var IsHandled and the trailing CallingFieldNo.
    [EventSubscriber(ObjectType::Table, Database::"LT XHE Row", 'OnBeforeCheckLead', '', false, false)]
    local procedure OnBeforeCheckLeadTwoLeftOut(var Row: Record "LT XHE Row")
    var
        Log: Codeunit "LT XHE Log";
    begin
        if Log.Mode() <> 'lead2' then
            exit;
        Row.ExtHandOn('H');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XHE Row", 'OnAfterValidateEvent', 'Ext Plain', false, false)]
    local procedure OnAfterValidateExtPlain(var Rec: Record "LT XHE Row"; var xRec: Record "LT XHE Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "LT XHE Log";
    begin
        case Log.Mode() of
            'after-plain':
                begin
                    Log.Site('A', xRec, Rec);
                    Rec.TblRead('P');
                    Rec.ExtRead('X');
                end;
            'after-nested':
                begin
                    Log.Site('A', xRec, Rec);
                    Rec.TblReadNested('N');
                end;
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XHE Row", 'OnBeforeValidateEvent', 'Ext Plain', false, false)]
    local procedure OnBeforeValidateExtPlain(var Rec: Record "LT XHE Row"; var xRec: Record "LT XHE Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "LT XHE Log";
    begin
        if Log.Mode() <> 'before-plain' then
            exit;
        Log.Site('B', xRec, Rec);
        Rec.TblRead('P');
        Rec.ExtRead('X');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XHE Row", 'OnBeforeValidateEvent', 'Ext Trig', false, false)]
    local procedure OnBeforeValidateExtTrig(var Rec: Record "LT XHE Row"; var xRec: Record "LT XHE Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "LT XHE Log";
    begin
        if Log.Mode() <> 'before-trig' then
            exit;
        Log.Site('B', xRec, Rec);
        Rec.TblRead('P');
        Rec.ExtRead('X');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XHE Row", 'OnAfterValidateEvent', 'Ext Trig', false, false)]
    local procedure OnAfterValidateExtTrig(var Rec: Record "LT XHE Row"; var xRec: Record "LT XHE Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "LT XHE Log";
    begin
        if Log.Mode() <> 'after-trig' then
            exit;
        Log.Site('A', xRec, Rec);
        Rec.TblRead('P');
        Rec.ExtRead('X');
    end;
}

codeunit 71739 "LT XHE Subs Two"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XHE Row", 'OnBeforeCheckTwo', '', false, false)]
    local procedure OnBeforeCheckTwo(var Row: Record "LT XHE Row"; var IsHandled: Boolean)
    var
        Log: Codeunit "LT XHE Log";
    begin
        if Log.Mode() = 'two' then
            Row.ExtHandOn('H');
    end;
}

// Manually bound subscribers of the three-parameter event that declare a leading part of its parameters only.
codeunit 71742 "LT XHE Manual Subs"
{
    EventSubscriberInstance = Manual;

    // Leaves out the trailing CallingFieldNo.
    [EventSubscriber(ObjectType::Table, Database::"LT XHE Row", 'OnBeforeCheckLead', '', false, false)]
    local procedure OnBeforeCheckLeadOneLeftOut(var Row: Record "LT XHE Row"; var IsHandled: Boolean)
    var
        Log: Codeunit "LT XHE Log";
    begin
        if Log.Mode() <> 'lead-m1' then
            exit;
        Row.ExtHandOn('H');
        IsHandled := true;
    end;

    // Leaves out the var IsHandled and the trailing CallingFieldNo.
    [EventSubscriber(ObjectType::Table, Database::"LT XHE Row", 'OnBeforeCheckLead', '', false, false)]
    local procedure OnBeforeCheckLeadTwoLeftOut(var Row: Record "LT XHE Row")
    var
        Log: Codeunit "LT XHE Log";
    begin
        if Log.Mode() <> 'lead-m2' then
            exit;
        Row.ExtHandOn('H');
    end;
}

codeunit 71740 "LT XHE Library"
{
    procedure CreateRow(var Row: Record "LT XHE Row")
    begin
        Row.Init();
        Row."Code" := 'R3';
        Row.Insert(true);
        Row.Validate(Name, 'LIB');
        Row.Validate(Region, 'BE');
        Row.Validate(Val, 'NEW');
    end;
}

codeunit 71741 "LT XHE Hand On Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XHE Log";

    // First line of every test: no row of "LT XHE Row" and an empty log with no mode.
    local procedure Initialize()
    var
        Row: Record "LT XHE Row";
    begin
        Row.DeleteAll();
        Log.Reset('');
    end;

    // The row R1 stored as OLD/BE/OLDN; the record variable is left as Insert left it.
    local procedure Stored(var Row: Record "LT XHE Row")
    begin
        Row.DeleteAll();
        Row.Init();
        Row."Code" := 'R1';
        Row.Val := 'OLD';
        Row.Region := 'BE';
        Row.Name := 'OLDN';
        Row.Insert(false);
    end;

    local procedure Fresh(var Row: Record "LT XHE Row")
    begin
        Row.DeleteAll();
        Row.Init();
        Row."Code" := 'R2';
        Row.Val := 'OLD';
        Row.Region := 'BE';
        Row.Name := 'MID';
    end;

    local procedure Done(var Row: Record "LT XHE Row"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('log', Log.Text());
        Observer.Observe('rec', Log.Fmt(Row));
        Log.Reset('');
    end;

    local procedure S(Tag: Text; X: Text; R: Text): Text
    begin
        exit(Tag + ' x=' + X + ' r=' + R + ';');
    end;

    // The log of one Validate of Val in shape A: trigger, table procedure, the codeunit's read, the procedure after the raise, the trigger after.
    local procedure ChainA(X: Text; R: Text; Handled: Text): Text
    begin
        exit(S('T', X, R) + S('P', X, R) + S('H', X, R) + 'P2 x=' + X + ' r=' + R + ' h=' + Handled + ';' + S('T2', X, R));
    end;

    [Test]
    procedure HandOn_AfterInsert_CodeunitReadsTriggerXRec()
    var
        Row: Record "LT XHE Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Stored(Row);
        Row.Name := 'MID';
        Log.Reset('hand');
        Row.Validate(Val, 'NEW');
        Done(Row, Observer);
        Observer.Expect('log', ChainA('R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0', 'false'));
        Observer.Expect('rec', 'R1/NEW/BE/MID/0/0');
        Observer.Verify();
    end;

    [Test]
    procedure HandOn_AfterGet_CodeunitReadsTriggerXRec()
    var
        Row: Record "LT XHE Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Stored(Row);
        Clear(Row);
        Row.Get('R1');
        Row.Name := 'MID';
        Log.Reset('hand');
        Row.Validate(Val, 'NEW');
        Done(Row, Observer);
        Observer.Expect('log', ChainA('R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0', 'false'));
        Observer.Expect('rec', 'R1/NEW/BE/MID/0/0');
        Observer.Verify();
    end;

    [Test]
    procedure HandOn_FreshRecord_CodeunitReadsTriggerXRec()
    var
        Row: Record "LT XHE Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Fresh(Row);
        Log.Reset('hand');
        Row.Validate(Val, 'NEW');
        Done(Row, Observer);
        Observer.Expect('log', ChainA('R2/OLD/BE/MID/0/0', 'R2/NEW/BE/MID/0/0', 'false'));
        Observer.Expect('rec', 'R2/NEW/BE/MID/0/0');
        Observer.Verify();
    end;

    [Test]
    procedure HandOn_SubscriberSetsIsHandled_ProcedureSeesIt()
    var
        Row: Record "LT XHE Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Stored(Row);
        Row.Name := 'MID';
        Log.Reset('hand-handled');
        Row.Validate(Val, 'NEW');
        Done(Row, Observer);
        Observer.Expect('log', ChainA('R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0', 'true'));
        Observer.Expect('rec', 'R1/NEW/BE/MID/0/0');
        Observer.Verify();
    end;

    [Test]
    procedure HandOn_CodeunitAssignsRec_TriggerSeesItXRecKept()
    var
        Row: Record "LT XHE Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Stored(Row);
        Row.Name := 'MID';
        Log.Reset('hand-assign');
        Row.Validate(Val, 'NEW');
        Done(Row, Observer);
        Observer.Expect('log', S('T', 'R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0') + S('P', 'R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0') + S('H', 'R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0') + 'P2 x=R1/OLD/BE/MID/0/0 r=R1/NEW/BE/SUB/0/0 h=true;' + S('T2', 'R1/OLD/BE/MID/0/0', 'R1/NEW/BE/SUB/0/0'));
        Observer.Expect('rec', 'R1/NEW/BE/SUB/0/0');
        Observer.Verify();
    end;

    [Test]
    procedure HandOn_CodeunitAssignsXRec_TriggerReadsItAfter()
    var
        Row: Record "LT XHE Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Stored(Row);
        Row.Name := 'MID';
        Log.Reset('hand-xassign');
        Row.Validate(Val, 'NEW');
        Done(Row, Observer);
        Observer.Expect('log', S('T', 'R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0') + S('P', 'R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0') + S('H', 'R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0') + 'P2 x=R1/OLD/BE/XSET/0/0 r=R1/NEW/BE/MID/0/0 h=false;' + S('T2', 'R1/OLD/BE/XSET/0/0', 'R1/NEW/BE/MID/0/0'));
        Observer.Expect('rec', 'R1/NEW/BE/MID/0/0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadThenHandOn_ExtProcedureAndCodeunitReadTheSame()
    var
        Row: Record "LT XHE Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Stored(Row);
        Row.Name := 'MID';
        Log.Reset('read-hand');
        Row.Validate(Val, 'NEW');
        Done(Row, Observer);
        Observer.Expect('log', S('T', 'R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0') + S('P', 'R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0') + S('E', 'R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0') + S('H', 'R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0') + 'P2 x=R1/OLD/BE/MID/0/0 r=R1/NEW/BE/MID/0/0 h=false;' + S('T2', 'R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0'));
        Observer.Expect('rec', 'R1/NEW/BE/MID/0/0');
        Observer.Verify();
    end;

    [Test]
    procedure HandOn_RegionThenVal_SecondValidateHasItsOwnBeforeImage()
    var
        Row: Record "LT XHE Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Stored(Row);
        Row.Name := 'MID';
        Log.Reset('hand');
        Row.Validate(Region, 'NL');
        Row.Validate(Val, 'NEW');
        Done(Row, Observer);
        Observer.Expect('log', S('G', 'R1/OLD/BE/MID/0/0', 'R1/OLD/NL/MID/0/0') + S('P', 'R1/OLD/BE/MID/0/0', 'R1/OLD/NL/MID/0/0') + S('H', 'R1/OLD/BE/MID/0/0', 'R1/OLD/NL/MID/0/0') + 'P2 x=R1/OLD/BE/MID/0/0 r=R1/OLD/NL/MID/0/0 h=false;' + S('G2', 'R1/OLD/BE/MID/0/0', 'R1/OLD/NL/MID/0/0') + ChainA('R1/OLD/NL/MID/0/0', 'R1/NEW/NL/MID/0/0', 'false'));
        Observer.Expect('rec', 'R1/NEW/NL/MID/0/0');
        Observer.Verify();
    end;

    [Test]
    procedure HandOn_FromCodeunitAfterInsertTrue_EachValidateHasItsOwnBeforeImage()
    var
        Row: Record "LT XHE Row";
        Library: Codeunit "LT XHE Library";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Row.DeleteAll();
        Log.Reset('hand');
        Library.CreateRow(Row);
        Done(Row, Observer);
        Observer.Expect('log', S('G', 'R3///LIB/0/0', 'R3//BE/LIB/0/0') + S('P', 'R3///LIB/0/0', 'R3//BE/LIB/0/0') + S('H', 'R3///LIB/0/0', 'R3//BE/LIB/0/0') + 'P2 x=R3///LIB/0/0 r=R3//BE/LIB/0/0 h=false;' + S('G2', 'R3///LIB/0/0', 'R3//BE/LIB/0/0') + ChainA('R3//BE/LIB/0/0', 'R3/NEW/BE/LIB/0/0', 'false'));
        Observer.Expect('rec', 'R3/NEW/BE/LIB/0/0');
        Observer.Verify();
    end;

    [Test]
    procedure HandOn_TwoSubscribers_SecondHandsOn()
    var
        Row: Record "LT XHE Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Stored(Row);
        Row.Name := 'MID';
        Log.Reset('two');
        Row.Validate(Val, 'NEW');
        Done(Row, Observer);
        Observer.Expect('log', ChainA('R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0', 'false'));
        Observer.Expect('rec', 'R1/NEW/BE/MID/0/0');
        Observer.Verify();
    end;

    [Test]
    procedure AfterValidateEvent_ExtFieldNoTrigger_AfterInsert()
    var
        Row: Record "LT XHE Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Stored(Row);
        Row.Name := 'MID';
        Log.Reset('after-plain');
        Row.Validate("Ext Plain", 5);
        Done(Row, Observer);
        Observer.Expect('log', S('A', 'R1/OLD/BE/MID/0/0', 'R1/OLD/BE/MID/5/0') + S('P', 'R1/OLD/BE/MID/0/0', 'R1/OLD/BE/MID/5/0') + S('X', 'R1/OLD/BE/MID/0/0', 'R1/OLD/BE/MID/5/0'));
        Observer.Expect('rec', 'R1/OLD/BE/MID/5/0');
        Observer.Verify();
    end;

    [Test]
    procedure AfterValidateEvent_ExtFieldNoTrigger_AfterGet()
    var
        Row: Record "LT XHE Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Stored(Row);
        Clear(Row);
        Row.Get('R1');
        Row.Name := 'MID';
        Log.Reset('after-plain');
        Row.Validate("Ext Plain", 5);
        Done(Row, Observer);
        Observer.Expect('log', S('A', 'R1/OLD/BE/MID/0/0', 'R1/OLD/BE/MID/5/0') + S('P', 'R1/OLD/BE/MID/0/0', 'R1/OLD/BE/MID/5/0') + S('X', 'R1/OLD/BE/MID/0/0', 'R1/OLD/BE/MID/5/0'));
        Observer.Expect('rec', 'R1/OLD/BE/MID/5/0');
        Observer.Verify();
    end;

    [Test]
    procedure AfterValidateEvent_ExtFieldNoTrigger_FreshRecord()
    var
        Row: Record "LT XHE Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Fresh(Row);
        Log.Reset('after-plain');
        Row.Validate("Ext Plain", 5);
        Done(Row, Observer);
        Observer.Expect('log', S('A', 'R2/OLD/BE/MID/0/0', 'R2/OLD/BE/MID/5/0') + S('P', 'R2/OLD/BE/MID/0/0', 'R2/OLD/BE/MID/5/0') + S('X', 'R2/OLD/BE/MID/0/0', 'R2/OLD/BE/MID/5/0'));
        Observer.Expect('rec', 'R2/OLD/BE/MID/5/0');
        Observer.Verify();
    end;

    [Test]
    procedure AfterValidateEvent_ExtFieldNoTrigger_ThroughLocalTableProcedure()
    var
        Row: Record "LT XHE Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Stored(Row);
        Row.Name := 'MID';
        Log.Reset('after-nested');
        Row.Validate("Ext Plain", 5);
        Done(Row, Observer);
        Observer.Expect('log', S('A', 'R1/OLD/BE/MID/0/0', 'R1/OLD/BE/MID/5/0') + S('N', 'R1/OLD/BE/MID/0/0', 'R1/OLD/BE/MID/5/0'));
        Observer.Expect('rec', 'R1/OLD/BE/MID/5/0');
        Observer.Verify();
    end;

    [Test]
    procedure AfterValidateEvent_ExtFieldNoTrigger_AfterEarlierValidateOfBaseField()
    var
        Row: Record "LT XHE Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Stored(Row);
        Row.Name := 'MID';
        Row.Validate(Region, 'NL');
        Log.Reset('after-plain');
        Row.Validate("Ext Plain", 5);
        Done(Row, Observer);
        Observer.Expect('log', S('A', 'R1/OLD/NL/MID/0/0', 'R1/OLD/NL/MID/5/0') + S('P', 'R1/OLD/NL/MID/0/0', 'R1/OLD/NL/MID/5/0') + S('X', 'R1/OLD/NL/MID/0/0', 'R1/OLD/NL/MID/5/0'));
        Observer.Expect('rec', 'R1/OLD/NL/MID/5/0');
        Observer.Verify();
    end;

    [Test]
    procedure BeforeValidateEvent_ExtFieldNoTrigger_AfterInsert()
    var
        Row: Record "LT XHE Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Stored(Row);
        Row.Name := 'MID';
        Log.Reset('before-plain');
        Row.Validate("Ext Plain", 5);
        Done(Row, Observer);
        Observer.Expect('log', S('B', 'R1/OLD/BE/MID/0/0', 'R1/OLD/BE/MID/5/0') + S('P', 'R1/OLD/BE/MID/0/0', 'R1/OLD/BE/MID/5/0') + S('X', 'R1/OLD/BE/MID/0/0', 'R1/OLD/BE/MID/5/0'));
        Observer.Expect('rec', 'R1/OLD/BE/MID/5/0');
        Observer.Verify();
    end;

    [Test]
    procedure AfterValidateEvent_ExtFieldWithOwnTrigger_AfterInsert()
    var
        Row: Record "LT XHE Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Stored(Row);
        Row.Name := 'MID';
        Log.Reset('after-trig');
        Row.Validate("Ext Trig", 7);
        Done(Row, Observer);
        Observer.Expect('log', S('XT', 'R1/OLD/BE/MID/0/0', 'R1/OLD/BE/MID/0/7') + S('A', 'R1/OLD/BE/MID/0/0', 'R1/OLD/BE/MID/0/7') + S('P', 'R1/OLD/BE/MID/0/0', 'R1/OLD/BE/MID/0/7') + S('X', 'R1/OLD/BE/MID/0/0', 'R1/OLD/BE/MID/0/7'));
        Observer.Expect('rec', 'R1/OLD/BE/MID/0/7');
        Observer.Verify();
    end;

    [Test]
    procedure HandOn_SubscriberLeavesOutOneTrailingParam_CodeunitReadsTriggerXRec()
    var
        Row: Record "LT XHE Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Stored(Row);
        Row.Name := 'MID';
        Log.Reset('lead1');
        Row.Validate(Val, 'NEW');
        Done(Row, Observer);
        Observer.Expect('log', ChainA('R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0', 'true'));
        Observer.Expect('rec', 'R1/NEW/BE/MID/0/0');
        Observer.Verify();
    end;

    [Test]
    procedure HandOn_SubscriberLeavesOutTwoTrailingParams_CodeunitReadsTriggerXRec()
    var
        Row: Record "LT XHE Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Stored(Row);
        Row.Name := 'MID';
        Log.Reset('lead2');
        Row.Validate(Val, 'NEW');
        Done(Row, Observer);
        Observer.Expect('log', ChainA('R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0', 'false'));
        Observer.Expect('rec', 'R1/NEW/BE/MID/0/0');
        Observer.Verify();
    end;

    [Test]
    procedure BeforeValidateEvent_ExtFieldWithOwnTrigger_AfterInsert()
    var
        Row: Record "LT XHE Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Stored(Row);
        Row.Name := 'MID';
        Log.Reset('before-trig');
        Row.Validate("Ext Trig", 7);
        Done(Row, Observer);
        Observer.Expect('log', S('B', 'R1/OLD/BE/MID/0/0', 'R1/OLD/BE/MID/0/7') + S('P', 'R1/OLD/BE/MID/0/0', 'R1/OLD/BE/MID/0/7') + S('X', 'R1/OLD/BE/MID/0/0', 'R1/OLD/BE/MID/0/7') + S('XT', 'R1/OLD/BE/MID/0/0', 'R1/OLD/BE/MID/0/7'));
        Observer.Expect('rec', 'R1/OLD/BE/MID/0/7');
        Observer.Verify();
    end;

    [Test]
    procedure HandOn_ManualSubLeavesOutOneTrailingParam_Bound()
    var
        Row: Record "LT XHE Row";
        ManualSubs: Codeunit "LT XHE Manual Subs";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Stored(Row);
        Row.Name := 'MID';
        Log.Reset('lead-m1');
        BindSubscription(ManualSubs);
        Row.Validate(Val, 'NEW');
        UnbindSubscription(ManualSubs);
        Done(Row, Observer);
        Observer.Expect('log', ChainA('R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0', 'true'));
        Observer.Expect('rec', 'R1/NEW/BE/MID/0/0');
        Observer.Verify();
    end;

    [Test]
    procedure HandOn_ManualSubLeavesOutTwoTrailingParams_Bound()
    var
        Row: Record "LT XHE Row";
        ManualSubs: Codeunit "LT XHE Manual Subs";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Stored(Row);
        Row.Name := 'MID';
        Log.Reset('lead-m2');
        BindSubscription(ManualSubs);
        Row.Validate(Val, 'NEW');
        UnbindSubscription(ManualSubs);
        Done(Row, Observer);
        Observer.Expect('log', ChainA('R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0', 'false'));
        Observer.Expect('rec', 'R1/NEW/BE/MID/0/0');
        Observer.Verify();
    end;

    // Control: the manual subscriber is not bound, so nothing hands on.
    [Test]
    procedure HandOn_ManualSubLeavesOutOneTrailingParam_NotBound()
    var
        Row: Record "LT XHE Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Stored(Row);
        Row.Name := 'MID';
        Log.Reset('lead-m1');
        Row.Validate(Val, 'NEW');
        Done(Row, Observer);
        Observer.Expect('log', S('T', 'R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0') + S('P', 'R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0') + 'P2 x=R1/OLD/BE/MID/0/0 r=R1/NEW/BE/MID/0/0 h=false;' + S('T2', 'R1/OLD/BE/MID/0/0', 'R1/NEW/BE/MID/0/0'));
        Observer.Expect('rec', 'R1/NEW/BE/MID/0/0');
        Observer.Verify();
    end;
}
