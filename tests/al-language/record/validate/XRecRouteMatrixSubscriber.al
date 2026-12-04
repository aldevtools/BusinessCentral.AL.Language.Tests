// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 81000..81019 (XRK S Log, XRK S Line, XRK S Other, the
//   subscribers, helper codeunits, report, page, XmlPort and XRK S Tests)
// local object: the tables, table extension, field triggers, subscribers and callers of the Validate are what is under test.
// Probe (al-runner issue 6924, risk 1 of the xRec work): which xRec a procedure reads when it is reached through an
//   event subscriber or a codeunit the field trigger calls, and under which caller the Validate runs. Every cell logs each
//   site in firing order ('V' the Mode trigger, 'T' the table procedure, 'X' the table extension procedure, 'P' a second
//   table procedure, 'C'/'CP' a codeunit the trigger hands Rec to, 'XS'/'XB'/'XM' the other subscriber shapes, 'I' the
//   "Item No." trigger) as x=<xRec> r=<Rec>, a record as Mode ordinal/Series/"Item No.", then the variable and the stored rows.
//   Before the Validate the stored row holds 0/OLD/I1 and the record variable 0/NEW/I1.
// Cells: reads through a codeunit, an interface, a manual subscriber, a SingleInstance subscriber or codeunit, subscribers with
//   or without the sender, a by-value second parameter, two subscribers on one event, subscribers raised from a procedure; a
//   nested Validate through four procedures, a codeunit, another record, a table extension trigger; a Modify or a Get on the
//   record before the read; the Validate under Codeunit.Run, a report, an interface, a SingleInstance codeunit and a guarded
//   Codeunit.Run; the Validate from a FieldRef, a TestPage (also OpenNew) and an XmlPort (new and existing row). Origins:
//   after Insert, after Get, and a temporary table where marked in the test name.
// Facts (measured on 29.0, 28.5 and 27.5, identical): see the Expect lines; they are the measured route of xRec and Rec for
//   every site and caller above.
// BC versions: 27.5, 28.5, 29.0
table 81001 "XRK S Other" { fields { field(1; "Code"; Code[20]) { } } keys { key(PK; "Code") { Clustered = true; } } }

table 81018 "XRK S Doc"
{
    fields
    {
        field(1; K; Integer) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; K) { Clustered = true; } }
}

table 81002 "XRK S Line"
{
    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; Mode; Option)
        {
            OptionMembers = Purchase,Production;
            trigger OnValidate()
            var
                Log: Codeunit "XRK S Log";
            begin
                if Log.Mode() = '' then
                    exit;
                Log.Add('T x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
                if Log.Mode() = 'sub-validate-first' then
                    Validate(Series, Series);
                case Log.Mode() of
                    'sub-manual':
                        OnModeManual(Rec);
                    'sub-single':
                        OnModeSingle(Rec);
                    'sub-two-single':
                        OnModeTwoSingle(Rec);
                    'sub-wide-other':
                        OnModeWideOther(Rec, OtherRow);
                    'sub-two-noparams':
                        OnModeTwoNoParams(Rec);
                    'sub', 'nested', 'nested4', 'nested-assign', 'nested-cu', 'nested-peer', 'nested-ext',
                    'sub-modify', 'sub-get', 'sub-validate-first', 'sub-oninsert', 'sub-rec-proc':
                        OnModeElse(Rec);
                    'sub-sender':
                        OnModeSender(Rec);
                    'sub-byval2':
                        OnModeByValueSecond(Rec, OtherRow);
                    'sub-fromproc':
                        RaiseFromProc();
                end;
                if Log.Mode() = 'nested-assign' then
                    Log.Add('T after x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
            end;
        }
        field(3; Series; Code[20]) { }
        field(4; "Item No."; Code[20])
        {
            trigger OnValidate()
            var
                Log: Codeunit "XRK S Log";
                Helper: Codeunit "XRK S Helper";
                Peer: Record "XRK S Line";
            begin
                if not (Log.Mode() in ['nested', 'nested4', 'nested-assign', 'nested-cu', 'nested-peer']) then
                    exit;
                Log.Add('I x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
                Series := 'MID';
                case Log.Mode() of
                    'nested', 'nested-assign':
                        CopyFromItem();
                    'nested4':
                        StartFromItem();
                    'nested-cu':
                        Helper.ValidateMode(Rec);
                    'nested-peer':
                        Peer.ValidateModeOn(Rec);
                end;
                if Log.Mode() = 'nested-assign' then
                    Log.Add('I after x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
            end;
        }
        field(5; ViaCodeunit; Boolean)
        {
            trigger OnValidate()
            var
                Log: Codeunit "XRK S Log";
                Helper: Codeunit "XRK S Helper";
                IfaceMover: Codeunit "XRK S Iface Mover";
                SingleHelper: Codeunit "XRK S Single Helper";
                Mover: Interface "XRK S IMover";
            begin
                if Log.Mode() = '' then
                    exit;
                Log.Add('V x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
                case Log.Mode() of
                    'cu-ext':
                        Helper.CallExt(Rec);
                    'cu-iface':
                        begin
                            Mover := IfaceMover;
                            Mover.Handle(Rec);
                        end;
                    'modify-event':
                        Rec.Modify(true);
                    'cu-single':
                        SingleHelper.CallExt(Rec);
                end;
            end;
        }
        field(6; Other; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "XRK S Log";
            begin
                if Log.Mode() <> '' then
                    Log.Add('O x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
            end;
        }
    }
    keys { key(PK; "Line No.") { Clustered = true; } }
    var
        OtherRow: Record "XRK S Other";

    trigger OnInsert()
    var
        Log: Codeunit "XRK S Log";
    begin
        if Log.Mode() = 'sub-oninsert' then
            Validate(Mode, Mode::Production);
    end;

    local procedure StartFromItem() begin PrepareFromItem(); end;
    local procedure PrepareFromItem() begin CopyFromItem(); end;
    local procedure CopyFromItem() begin UpdateMode(); end;
    procedure UpdateMode() begin Validate(Mode, Mode::Production); end;
    local procedure RaiseFromProc() begin OnModeElse(Rec); end;

    procedure ValidateModeOn(var Target: Record "XRK S Line")
    begin
        Target.Validate(Mode, Target.Mode::Production);
    end;

    procedure TableRead(Tag: Text) var Log: Codeunit "XRK S Log"; begin Log.Add(Tag + ' x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec)); end;

    [IntegrationEvent(false, false)]
    local procedure OnModeElse(var Line: Record "XRK S Line") begin end;
    [IntegrationEvent(false, false)]
    local procedure OnModeManual(var Line: Record "XRK S Line") begin end;
    [IntegrationEvent(false, false)]
    local procedure OnModeSingle(var Line: Record "XRK S Line") begin end;
    [IntegrationEvent(false, false)]
    local procedure OnModeTwoSingle(var Line: Record "XRK S Line") begin end;
    [IntegrationEvent(false, false)]
    local procedure OnModeWideOther(var Line: Record "XRK S Line"; var Other: Record "XRK S Other") begin end;
    [IntegrationEvent(false, false)]
    local procedure OnModeTwoNoParams(var Line: Record "XRK S Line") begin end;
    [IntegrationEvent(true, false)]
    local procedure OnModeSender(var Line: Record "XRK S Line") begin end;
    [IntegrationEvent(false, false)]
    local procedure OnModeByValueSecond(var Line: Record "XRK S Line"; Other: Record "XRK S Other") begin end;
}

tableextension 81003 "XRK S Line Ext" extends "XRK S Line"
{
    fields
    {
        field(56800; ExtTrig; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "XRK S Log";
            begin
                if Log.Mode() = '' then
                    exit;
                Log.Add('E x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
                Series := 'MID';
                Validate(Mode, Mode::Production);
            end;
        }
    }
    procedure ExtRead(Tag: Text) var Log: Codeunit "XRK S Log"; begin Log.Add(Tag + ' x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec)); end;
    procedure ExtAssign() var Log: Codeunit "XRK S Log"; begin Log.Add('XS x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec)); xRec.Series := 'SET'; end;
    procedure ExtCallsRecProc() begin Rec.TableRead('R'); end;
}

interface "XRK S IMover"
{
    procedure Handle(var Line: Record "XRK S Line");
}

interface "XRK S IValidator"
{
    procedure ValidateMode(var Line: Record "XRK S Line");
}

page 81016 "XRK S Card"
{
    PageType = Card;
    SourceTable = "XRK S Line";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            field(Mode; Rec.Mode) { ApplicationArea = All; }
            field(ViaCodeunit; Rec.ViaCodeunit) { ApplicationArea = All; }
        }
    }
}

xmlport 81017 "XRK S Import"
{
    Direction = Import;
    Format = Xml;
    schema
    {
        textelement(Root)
        {
            tableelement(Line; "XRK S Line")
            {
                AutoUpdate = true;
                fieldelement(LineNo; Line."Line No.") { }
                fieldelement(Series; Line.Series) { }
                fieldelement(ItemNo; Line."Item No.") { MinOccurs = Zero; }
                fieldelement(Mode; Line.Mode) { FieldValidate = Yes; MinOccurs = Zero; }
                fieldelement(ViaCodeunit; Line.ViaCodeunit) { FieldValidate = Yes; MinOccurs = Zero; }
            }
        }
    }
}

codeunit 81000 "XRK S Log"
{
    SingleInstance = true;
    var
        CfgMode: Text;
        Entries: Text;
    procedure Set(NewMode: Text) begin CfgMode := NewMode; Entries := ''; end;
    procedure Mode(): Text begin exit(CfgMode); end;
    procedure Add(Entry: Text) begin Entries += Entry + ';'; end;
    procedure Take(): Text var R: Text; begin R := Entries; Entries := ''; exit(R); end;
    procedure Fmt(Line: Record "XRK S Line"): Text begin exit(Format(Line.Mode, 0, 2) + '/' + Line.Series + '/' + Line."Item No."); end;
}

codeunit 81007 "XRK S Iface Mover" implements "XRK S IMover"
{
    procedure Handle(var Line: Record "XRK S Line") begin Line.ExtRead('CI'); end;
}

codeunit 81015 "XRK S Iface Validator" implements "XRK S IValidator"
{
    procedure ValidateMode(var Line: Record "XRK S Line") begin Line.Validate(Mode, Line.Mode::Production); end;
}

codeunit 81004 "XRK S Subscriber"
{
    [EventSubscriber(ObjectType::Table, Database::"XRK S Line", 'OnModeElse', '', false, false)]
    local procedure OnModeElse(var Line: Record "XRK S Line")
    var
        Log: Codeunit "XRK S Log";
    begin
        case Log.Mode() of
            'sub-modify':
                Line.Modify();
            'sub-get':
                Line.Get(Line."Line No.");
            'sub-rec-proc':
                begin
                    Line.ExtCallsRecProc();
                    exit;
                end;
        end;
        if Log.Mode() = 'nested-assign' then begin
            Line.ExtAssign();
            exit;
        end;
        Line.ExtRead('X');
        Line.TableRead('P');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRK S Line", 'OnModeTwoSingle', '', false, false)]
    local procedure OnModeTwoSingle(var Line: Record "XRK S Line")
    begin
        Line.ExtRead('X');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRK S Line", 'OnModeWideOther', '', false, false)]
    local procedure OnModeWideOther(var Line: Record "XRK S Line"; var Other: Record "XRK S Other")
    begin
        Line.ExtRead('X');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRK S Line", 'OnModeTwoNoParams', '', false, false)]
    local procedure OnModeTwoNoParams(var Line: Record "XRK S Line")
    begin
        Line.ExtRead('X');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRK S Line", 'OnModeSender', '', false, false)]
    local procedure OnModeSender(var Sender: Record "XRK S Line"; var Line: Record "XRK S Line")
    begin
        Line.ExtRead('XE');
        Sender.ExtRead('XN');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRK S Line", 'OnModeByValueSecond', '', false, false)]
    local procedure OnModeByValueSecond(var Line: Record "XRK S Line"; Other: Record "XRK S Other")
    begin
        Line.ExtRead('XB');
        Line.TableRead('PB');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRK S Line", 'OnBeforeModifyEvent', '', false, false)]
    local procedure OnBeforeModify(var Rec: Record "XRK S Line"; var xRec: Record "XRK S Line"; RunTrigger: Boolean)
    var
        Log: Codeunit "XRK S Log";
    begin
        if Log.Mode() = 'modify-event' then begin
            Log.Add('BM x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
            Rec.ExtRead('XT');
            Rec.TableRead('PT');
        end;
    end;
}

codeunit 81005 "XRK S Manual Subscriber"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"XRK S Line", 'OnModeManual', '', false, false)]
    local procedure OnModeManual(var Line: Record "XRK S Line")
    begin
        Line.ExtRead('XM');
        Line.TableRead('PM');
    end;
}

codeunit 81008 "XRK S Single Subscriber"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Table, Database::"XRK S Line", 'OnModeSingle', '', false, false)]
    local procedure OnModeSingle(var Line: Record "XRK S Line")
    begin
        Line.ExtRead('X');
        Line.TableRead('P');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRK S Line", 'OnModeTwoSingle', '', false, false)]
    local procedure OnModeTwoSingle(var Line: Record "XRK S Line")
    begin
        Line.ExtRead('XS2');
    end;
}

codeunit 81009 "XRK S Second Subscriber"
{
    // Parameters bind by name: only the second parameter of the event.
    [EventSubscriber(ObjectType::Table, Database::"XRK S Line", 'OnModeWideOther', '', false, false)]
    local procedure OnModeWideOther(var Other: Record "XRK S Other")
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRK S Line", 'OnModeTwoNoParams', '', false, false)]
    local procedure OnModeTwoNoParams()
    begin
    end;
}

codeunit 81010 "XRK S Single Helper"
{
    SingleInstance = true;
    procedure CallExt(var Line: Record "XRK S Line") begin Line.ExtRead('C'); Line.TableRead('CP'); end;
    procedure ValidateMode(var Line: Record "XRK S Line") begin Line.Validate(Mode, Line.Mode::Production); end;
}

codeunit 81011 "XRK S Runner"
{
    TableNo = "XRK S Line";

    trigger OnRun()
    var
        Log: Codeunit "XRK S Log";
    begin
        case Log.Mode() of
            'cu-ext':
                Rec.Validate(ViaCodeunit, true);
            else
                Rec.Validate(Mode, Rec.Mode::Production);
        end;
    end;
}

report 81013 "XRK S Direct Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    dataset
    {
        dataitem(Line; "XRK S Line")
        {
            trigger OnAfterGetRecord()
            begin
                Line.Series := 'NEW';
                Line.Validate(Mode, Line.Mode::Production);
            end;
        }
    }
}

codeunit 81006 "XRK S Helper"
{
    procedure CallExt(var Line: Record "XRK S Line") begin Line.ExtRead('C'); Line.TableRead('CP'); end;
    procedure ValidateMode(var Line: Record "XRK S Line") begin Line.Validate(Mode, Line.Mode::Production); end;
}
codeunit 81019 "XRK S Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XRK S Log";

    local procedure Fresh(var Line: Record "XRK S Line")
    begin
        Log.Set('');
        Line.DeleteAll();
        Line.Init();
        Line."Line No." := 1;
        Line.Series := 'NEW';
        Line."Item No." := 'I1';
    end;

    local procedure AfterInsert(var Line: Record "XRK S Line")
    begin
        Log.Set('');
        Line.DeleteAll();
        Line.Init();
        Line."Line No." := 1;
        Line.Series := 'OLD';
        Line."Item No." := 'I1';
        Line.Insert(false);
        Line.Series := 'NEW';
    end;

    local procedure AfterGet(var Line: Record "XRK S Line")
    begin
        AfterInsert(Line);
        Clear(Line);
        Line.Get(1);
        Line.Series := 'NEW';
    end;

    local procedure ValidateMode(var Line: Record "XRK S Line"; CfgMode: Text)
    begin
        Log.Set(CfgMode);
        Line.Validate(Mode, Line.Mode::Production);
    end;

    local procedure ValidateItem(var Line: Record "XRK S Line"; CfgMode: Text)
    begin
        Log.Set(CfgMode);
        Line.Validate("Item No.", 'I2');
    end;

    local procedure ValidateViaCodeunit(var Line: Record "XRK S Line"; CfgMode: Text)
    begin
        Log.Set(CfgMode);
        Line.Validate(ViaCodeunit, true);
    end;

    local procedure Import(Xml: Text)
    var
        Doc: Record "XRK S Doc";
        OutS: OutStream;
        InS: InStream;
    begin
        Doc.Data.CreateOutStream(OutS);
        OutS.WriteText(Xml);
        Doc.Data.CreateInStream(InS);
        Xmlport.Import(Xmlport::"XRK S Import", InS);
    end;

    local procedure Rows(var Line: Record "XRK S Line"): Text
    var
        Stored: Record "XRK S Line";
        Tmp: Record "XRK S Line" temporary;
        R: Text;
    begin
        if Line.IsTemporary() then begin
            Tmp.Copy(Line, true);
            Tmp.Reset();
            if Tmp.FindSet() then
                repeat
                    R += Format(Tmp."Line No.") + ':' + Log.Fmt(Tmp) + ',';
                until Tmp.Next() = 0;
            exit(R);
        end;
        if Stored.FindSet() then
            repeat
                R += Format(Stored."Line No.") + ':' + Log.Fmt(Stored) + ',';
            until Stored.Next() = 0;
        exit(R);
    end;

    local procedure Done(var Line: Record "XRK S Line"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('rec', Log.Fmt(Line));
        Observer.Observe('rows', Rows(Line));
        Log.Set('');
    end;

    [Test]
    procedure Codeunit_ReadByFindFirst()
    var
        L: Record "XRK S Line";
        R: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        R.FindFirst();
        ValidateViaCodeunit(R, 'cu-ext');
        L := R;
        Done(L, Observer);
        Observer.Expect('log', 'V x=0/OLD/I1 r=0/OLD/I1;C x=0/OLD/I1 r=0/OLD/I1;CP x=0/OLD/I1 r=0/OLD/I1;');
        Observer.Expect('rec', '0/OLD/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_SubscriberAssigns_AfterGet()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterGet(L);
        ValidateItem(L, 'nested-assign');
        Done(L, Observer);
        Observer.Expect('log', 'I x=0/NEW/I1 r=0/NEW/I2;T x=0/NEW/I1 r=1/MID/I2;XS x=0/NEW/I1 r=1/MID/I2;T after x=0/SET/I1 r=1/MID/I2;I after x=0/SET/I1 r=1/MID/I2;');
        Observer.Expect('rec', '1/MID/I2');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_SubscriberAssigns_Temporary()
    var
        L: Record "XRK S Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateItem(L, 'nested-assign');
        Done(L, Observer);
        Observer.Expect('log', 'I x=0/NEW/I1 r=0/NEW/I2;T x=0/NEW/I1 r=1/MID/I2;XS x=0/NEW/I1 r=1/MID/I2;T after x=0/SET/I1 r=1/MID/I2;I after x=0/SET/I1 r=1/MID/I2;');
        Observer.Expect('rec', '1/MID/I2');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Codeunit_ThroughInterfaceFromTrigger_AfterInsert()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateViaCodeunit(L, 'cu-iface');
        Done(L, Observer);
        Observer.Expect('log', 'V x=0/NEW/I1 r=0/NEW/I1;CI x=0/NEW/I1 r=0/NEW/I1;');
        Observer.Expect('rec', '0/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Codeunit_ThroughInterfaceFromTrigger_AfterGet()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterGet(L);
        ValidateViaCodeunit(L, 'cu-iface');
        Done(L, Observer);
        Observer.Expect('log', 'V x=0/NEW/I1 r=0/NEW/I1;CI x=0/NEW/I1 r=0/NEW/I1;');
        Observer.Expect('rec', '0/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Codeunit_ThroughInterfaceFromTrigger_Temporary()
    var
        L: Record "XRK S Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateViaCodeunit(L, 'cu-iface');
        Done(L, Observer);
        Observer.Expect('log', 'V x=0/NEW/I1 r=0/NEW/I1;CI x=0/NEW/I1 r=0/NEW/I1;');
        Observer.Expect('rec', '0/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_IncludeSender_AfterInsert()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'sub-sender');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;XE x=0/NEW/I1 r=1/NEW/I1;XN x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_IncludeSender_AfterGet()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterGet(L);
        ValidateMode(L, 'sub-sender');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;XE x=0/NEW/I1 r=1/NEW/I1;XN x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_IncludeSender_Temporary()
    var
        L: Record "XRK S Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'sub-sender');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;XE x=0/NEW/I1 r=1/NEW/I1;XN x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_SecondParamByValue_AfterInsert()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'sub-byval2');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;XB x=0/NEW/I1 r=1/NEW/I1;PB x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_RaisedFromProcedure_AfterInsert()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'sub-fromproc');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=1/NEW/I1;P x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_FourProcedures_AfterInsert()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateItem(L, 'nested4');
        Done(L, Observer);
        Observer.Expect('log', 'I x=0/NEW/I1 r=0/NEW/I2;T x=0/NEW/I1 r=1/MID/I2;X x=0/NEW/I1 r=1/MID/I2;P x=0/NEW/I1 r=1/MID/I2;');
        Observer.Expect('rec', '1/MID/I2');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_ThroughCodeunit_AfterInsert()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateItem(L, 'nested-cu');
        Done(L, Observer);
        Observer.Expect('log', 'I x=0/NEW/I1 r=0/NEW/I2;T x=0/MID/I2 r=1/MID/I2;X x=0/MID/I2 r=1/MID/I2;P x=0/MID/I2 r=1/MID/I2;');
        Observer.Expect('rec', '1/MID/I2');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_ThroughCodeunit_AfterGet()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterGet(L);
        ValidateItem(L, 'nested-cu');
        Done(L, Observer);
        Observer.Expect('log', 'I x=0/NEW/I1 r=0/NEW/I2;T x=0/MID/I2 r=1/MID/I2;X x=0/MID/I2 r=1/MID/I2;P x=0/MID/I2 r=1/MID/I2;');
        Observer.Expect('rec', '1/MID/I2');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_ThroughCodeunit_Temporary()
    var
        L: Record "XRK S Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateItem(L, 'nested-cu');
        Done(L, Observer);
        Observer.Expect('log', 'I x=0/NEW/I1 r=0/NEW/I2;T x=0/MID/I2 r=1/MID/I2;X x=0/MID/I2 r=1/MID/I2;P x=0/MID/I2 r=1/MID/I2;');
        Observer.Expect('rec', '1/MID/I2');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_ThroughOtherRecord_AfterInsert()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateItem(L, 'nested-peer');
        Done(L, Observer);
        Observer.Expect('log', 'I x=0/NEW/I1 r=0/NEW/I2;T x=0/MID/I2 r=1/MID/I2;X x=0/MID/I2 r=1/MID/I2;P x=0/MID/I2 r=1/MID/I2;');
        Observer.Expect('rec', '1/MID/I2');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_ThroughOtherRecord_AfterGet()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterGet(L);
        ValidateItem(L, 'nested-peer');
        Done(L, Observer);
        Observer.Expect('log', 'I x=0/NEW/I1 r=0/NEW/I2;T x=0/MID/I2 r=1/MID/I2;X x=0/MID/I2 r=1/MID/I2;P x=0/MID/I2 r=1/MID/I2;');
        Observer.Expect('rec', '1/MID/I2');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_ThroughOtherRecord_Temporary()
    var
        L: Record "XRK S Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateItem(L, 'nested-peer');
        Done(L, Observer);
        Observer.Expect('log', 'I x=0/NEW/I1 r=0/NEW/I2;T x=0/MID/I2 r=1/MID/I2;X x=0/MID/I2 r=1/MID/I2;P x=0/MID/I2 r=1/MID/I2;');
        Observer.Expect('rec', '1/MID/I2');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure TableEventSubscriberAboveTrigger_AfterInsert()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateViaCodeunit(L, 'modify-event');
        Done(L, Observer);
        Observer.Expect('log', 'V x=0/NEW/I1 r=0/NEW/I1;BM x=0/NEW/I1 r=0/NEW/I1;XT x=0/NEW/I1 r=0/NEW/I1;PT x=0/NEW/I1 r=0/NEW/I1;');
        Observer.Expect('rec', '0/NEW/I1');
        Observer.Expect('rows', '1:0/NEW/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure TableEventSubscriberAboveTrigger_AfterGet()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterGet(L);
        ValidateViaCodeunit(L, 'modify-event');
        Done(L, Observer);
        Observer.Expect('log', 'V x=0/NEW/I1 r=0/NEW/I1;BM x=0/NEW/I1 r=0/NEW/I1;XT x=0/NEW/I1 r=0/NEW/I1;PT x=0/NEW/I1 r=0/NEW/I1;');
        Observer.Expect('rec', '0/NEW/I1');
        Observer.Expect('rows', '1:0/NEW/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure TableEventSubscriberAboveTrigger_Temporary()
    var
        L: Record "XRK S Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateViaCodeunit(L, 'modify-event');
        Done(L, Observer);
        Observer.Expect('log', 'V x=0/NEW/I1 r=0/NEW/I1;BM x=0/NEW/I1 r=0/NEW/I1;XT x=0/NEW/I1 r=0/NEW/I1;PT x=0/NEW/I1 r=0/NEW/I1;');
        Observer.Expect('rec', '0/NEW/I1');
        Observer.Expect('rows', '1:0/NEW/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_SingleInstanceSubscriber_AfterInsert()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'sub-single');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=1/NEW/I1;P x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Codeunit_SingleInstanceHelper_AfterInsert()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateViaCodeunit(L, 'cu-single');
        Done(L, Observer);
        Observer.Expect('log', 'V x=0/NEW/I1 r=0/NEW/I1;C x=0/NEW/I1 r=0/NEW/I1;CP x=0/NEW/I1 r=0/NEW/I1;');
        Observer.Expect('rec', '0/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_ModifyBeforeRead_AfterInsert()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'sub-modify');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=1/NEW/I1;P x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:1/NEW/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_ModifyBeforeRead_AfterGet()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterGet(L);
        ValidateMode(L, 'sub-modify');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=1/NEW/I1;P x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:1/NEW/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_ModifyBeforeRead_Temporary()
    var
        L: Record "XRK S Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'sub-modify');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=1/NEW/I1;P x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:1/NEW/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_GetBeforeRead_AfterInsert()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'sub-get');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=0/OLD/I1;P x=0/NEW/I1 r=0/OLD/I1;');
        Observer.Expect('rec', '0/OLD/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_GetBeforeRead_AfterGet()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterGet(L);
        ValidateMode(L, 'sub-get');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=0/OLD/I1;P x=0/NEW/I1 r=0/OLD/I1;');
        Observer.Expect('rec', '0/OLD/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_GetBeforeRead_Temporary()
    var
        L: Record "XRK S Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'sub-get');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=0/OLD/I1;P x=0/NEW/I1 r=0/OLD/I1;');
        Observer.Expect('rec', '0/OLD/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_OtherFieldValidatedFirst_AfterInsert()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'sub-validate-first');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=1/NEW/I1;P x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_RecDotProcInSharedProc_AfterInsert()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'sub-rec-proc');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;R x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_TwoSubscribersOneSingleInstance_AfterInsert()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'sub-two-single');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=1/NEW/I1;XS2 x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_TwoSubscribersOneWithoutParams_AfterInsert()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'sub-two-noparams');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_TwoSubscribersOtherDeclaresOnlySecond_AfterInsert()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'sub-wide-other');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_ManualSubscriber_AfterInsert()
    var
        L: Record "XRK S Line";
        M: Codeunit "XRK S Manual Subscriber";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        BindSubscription(M);
        ValidateMode(L, 'sub-manual');
        UnbindSubscription(M);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;XM x=0/NEW/I1 r=1/NEW/I1;PM x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_ManualSubscriber_AfterGet()
    var
        L: Record "XRK S Line";
        M: Codeunit "XRK S Manual Subscriber";
        Observer: Codeunit "Probe Observer";
    begin
        AfterGet(L);
        BindSubscription(M);
        ValidateMode(L, 'sub-manual');
        UnbindSubscription(M);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;XM x=0/NEW/I1 r=1/NEW/I1;PM x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_ManualSubscriber_Temporary()
    var
        L: Record "XRK S Line" temporary;
        M: Codeunit "XRK S Manual Subscriber";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        BindSubscription(M);
        ValidateMode(L, 'sub-manual');
        UnbindSubscription(M);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;XM x=0/NEW/I1 r=1/NEW/I1;PM x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_FromExtensionTrigger_AfterInsert()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('nested-ext');
        L.Validate(ExtTrig, 1);
        Done(L, Observer);
        Observer.Expect('log', 'E x=0/NEW/I1 r=0/NEW/I1;T x=0/NEW/I1 r=1/MID/I1;X x=0/NEW/I1 r=1/MID/I1;P x=0/NEW/I1 r=1/MID/I1;');
        Observer.Expect('rec', '1/MID/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_FromExtensionTrigger_Temporary()
    var
        L: Record "XRK S Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('nested-ext');
        L.Validate(ExtTrig, 1);
        Done(L, Observer);
        Observer.Expect('log', 'E x=0/NEW/I1 r=0/NEW/I1;T x=0/NEW/I1 r=1/MID/I1;X x=0/NEW/I1 r=1/MID/I1;P x=0/NEW/I1 r=1/MID/I1;');
        Observer.Expect('rec', '1/MID/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_ValidateFromOnInsert_Fresh()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        Fresh(L);
        Log.Set('sub-oninsert');
        L.Insert(true);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=1/NEW/I1;P x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:1/NEW/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_ValidateFromOnInsert_FreshTemporary()
    var
        L: Record "XRK S Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Fresh(L);
        Log.Set('sub-oninsert');
        L.Insert(true);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=1/NEW/I1;P x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:1/NEW/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Codeunit_FromCodeunitRun()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('cu-ext');
        Codeunit.Run(Codeunit::"XRK S Runner", L);
        Done(L, Observer);
        Observer.Expect('log', 'V x=0/NEW/I1 r=0/NEW/I1;C x=0/NEW/I1 r=0/NEW/I1;CP x=0/NEW/I1 r=0/NEW/I1;');
        Observer.Expect('rec', '0/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_FromCodeunitRun_AfterGet()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterGet(L);
        Log.Set('sub');
        Codeunit.Run(Codeunit::"XRK S Runner", L);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=1/NEW/I1;P x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_FromReportDirectly()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('sub');
        L.SetRange("Line No.", 1);
        Report.Run(Report::"XRK S Direct Report", false, false, L);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=1/NEW/I1;P x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '0/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_FromSingleInstanceCodeunit()
    var
        L: Record "XRK S Line";
        H: Codeunit "XRK S Single Helper";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('sub');
        H.ValidateMode(L);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=1/NEW/I1;P x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_FromInterface()
    var
        L: Record "XRK S Line";
        V: Codeunit "XRK S Iface Validator";
        I: Interface "XRK S IValidator";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('sub');
        I := V;
        I.ValidateMode(L);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=1/NEW/I1;P x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure Sub_FromGuardedCodeunitRunInTest()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('sub');
        Commit();
        if Codeunit.Run(Codeunit::"XRK S Runner", L) then Log.Add('run ok') else Log.Add('run failed: ' + GetLastErrorText());
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=1/NEW/I1;P x=0/NEW/I1 r=1/NEW/I1;run ok;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_Sub_AfterInsert()
    var
        L: Record "XRK S Line";
        RR: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        RR.GetTable(L);
        Log.Set('sub');
        RR.Field(2).Validate(1);
        Log.Add('RR x/r=' + Format(RR.Field(2).Value) + '/' + Format(RR.Field(3).Value));
        RR.SetTable(L);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=1/NEW/I1;P x=0/NEW/I1 r=1/NEW/I1;RR x/r=Production/NEW;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_Sub_Temporary()
    var
        L: Record "XRK S Line" temporary;
        RR: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        RR.GetTable(L);
        Log.Set('sub');
        RR.Field(2).Validate(1);
        RR.SetTable(L);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=1/NEW/I1;P x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_CodeunitExt_AfterInsert()
    var
        L: Record "XRK S Line";
        RR: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        RR.GetTable(L);
        Log.Set('cu-ext');
        RR.Field(5).Validate(true);
        RR.SetTable(L);
        Done(L, Observer);
        Observer.Expect('log', 'V x=0/NEW/I1 r=0/NEW/I1;C x=0/NEW/I1 r=0/NEW/I1;CP x=0/NEW/I1 r=0/NEW/I1;');
        Observer.Expect('rec', '0/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_Nested_AfterInsert()
    var
        L: Record "XRK S Line";
        RR: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        RR.GetTable(L);
        Log.Set('nested');
        RR.Field(4).Validate('I2');
        RR.SetTable(L);
        Done(L, Observer);
        Observer.Expect('log', 'I x=0/NEW/I1 r=0/NEW/I2;T x=0/NEW/I1 r=1/MID/I2;X x=0/NEW/I1 r=1/MID/I2;P x=0/NEW/I1 r=1/MID/I2;');
        Observer.Expect('rec', '1/MID/I2');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_Sub_OpenFindFirst()
    var
        L: Record "XRK S Line";
        RR: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        RR.Open(Database::"XRK S Line");
        RR.FindFirst();
        RR.Field(3).Value := 'NEW';
        Log.Set('sub');
        RR.Field(2).Validate(1);
        RR.SetTable(L);
        RR.Close();
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=1/NEW/I1;P x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure TestPage_Sub_AfterInsert()
    var
        L: Record "XRK S Line";
        P: TestPage "XRK S Card";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        L.Modify();
        P.OpenEdit();
        P.GoToRecord(L);
        Log.Set('sub');
        P.Mode.SetValue(L.Mode::Production);
        Log.Add('page set');
        P.Close();
        L.Get(1);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=1/NEW/I1;P x=0/NEW/I1 r=1/NEW/I1;page set;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:1/NEW/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure TestPage_Sub_UnsavedChange()
    var
        L: Record "XRK S Line";
        P: TestPage "XRK S Card";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        P.OpenEdit();
        P.GoToRecord(L);
        Log.Set('sub');
        P.Mode.SetValue(L.Mode::Production);
        P.Close();
        L.Get(1);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/OLD/I1 r=1/OLD/I1;X x=0/OLD/I1 r=1/OLD/I1;P x=0/OLD/I1 r=1/OLD/I1;');
        Observer.Expect('rec', '1/OLD/I1');
        Observer.Expect('rows', '1:1/OLD/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure TestPage_CodeunitExt_AfterInsert()
    var
        L: Record "XRK S Line";
        P: TestPage "XRK S Card";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        L.Modify();
        P.OpenEdit();
        P.GoToRecord(L);
        Log.Set('cu-ext');
        P.ViaCodeunit.SetValue(true);
        P.Close();
        L.Get(1);
        Done(L, Observer);
        Observer.Expect('log', 'V x=0/NEW/I1 r=0/NEW/I1;C x=0/NEW/I1 r=0/NEW/I1;CP x=0/NEW/I1 r=0/NEW/I1;');
        Observer.Expect('rec', '0/NEW/I1');
        Observer.Expect('rows', '1:0/NEW/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure TestPage_Sub_ThenNext()
    var
        L: Record "XRK S Line";
        P: TestPage "XRK S Card";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        L.Modify();
        P.OpenEdit();
        P.GoToRecord(L);
        Log.Set('sub');
        P.Mode.SetValue(L.Mode::Production);
        P.Next();
        P.Close();
        L.Get(1);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW/I1 r=1/NEW/I1;X x=0/NEW/I1 r=1/NEW/I1;P x=0/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:1/NEW/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure TestPage_Sub_OpenNew()
    var
        L: Record "XRK S Line";
        P: TestPage "XRK S Card";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        P.OpenNew();
        P.LineNo.SetValue(2);
        Log.Set('sub');
        P.Mode.SetValue(L.Mode::Production);
        P.Close();
        L.Get(2);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0// r=1//;X x=0// r=1//;P x=0// r=1//;');
        Observer.Expect('rec', '1//');
        Observer.Expect('rows', '1:0/OLD/I1,2:1//,');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_Sub_NewRow()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('sub');
        Import('<Root><Line><LineNo>2</LineNo><Series>NEW</Series><ItemNo>I1</ItemNo><Mode>Production</Mode></Line></Root>');
        L.Get(2);
        Done(L, Observer);
        Observer.Expect('log', 'T x=1/NEW/I1 r=1/NEW/I1;X x=1/NEW/I1 r=1/NEW/I1;P x=1/NEW/I1 r=1/NEW/I1;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:0/OLD/I1,2:1/NEW/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_Sub_ExistingRow()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('sub');
        Import('<Root><Line><LineNo>1</LineNo><Series>NEW</Series><Mode>Production</Mode></Line></Root>');
        L.Get(1);
        Done(L, Observer);
        Observer.Expect('log', 'T x=1/NEW/ r=1/NEW/;X x=1/NEW/ r=1/NEW/;P x=1/NEW/ r=1/NEW/;');
        Observer.Expect('rec', '1/NEW/I1');
        Observer.Expect('rows', '1:1/NEW/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_CodeunitExt_ExistingRow()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('cu-ext');
        Import('<Root><Line><LineNo>1</LineNo><Series>NEW</Series><ViaCodeunit>true</ViaCodeunit></Line></Root>');
        L.Get(1);
        Done(L, Observer);
        Observer.Expect('log', 'V x=0/NEW/ r=0/NEW/;C x=0/NEW/ r=0/NEW/;CP x=0/NEW/ r=0/NEW/;');
        Observer.Expect('rec', '0/NEW/I1');
        Observer.Expect('rows', '1:0/NEW/I1,');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_Nested_ExistingRow()
    var
        L: Record "XRK S Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('nested');
        Import('<Root><Line><LineNo>1</LineNo><Series>NEW</Series><ItemNo>I2</ItemNo></Line></Root>');
        L.Get(1);
        Done(L, Observer);
        Observer.Expect('log', 'I x=0/NEW/I2 r=0/NEW/I2;T x=0/NEW/I2 r=1/MID/I2;X x=0/NEW/I2 r=1/MID/I2;P x=0/NEW/I2 r=1/MID/I2;');
        Observer.Expect('rec', '0/MID/I2');
        Observer.Expect('rows', '1:0/MID/I2,');
        Observer.Verify();
    end;

}
