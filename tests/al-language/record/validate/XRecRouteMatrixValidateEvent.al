// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 81030..81041 (XRK V Log, XRK V Line, the
//   OnAfterValidateEvent subscribers, helper codeunits, page, XmlPort and XRK V Tests)
// local object: the tables, table extension, field triggers, subscribers and callers of the Validate are what is under test.
// Probe (al-runner issue 6924, risk 1 of the xRec work): which xRec an OnAfterValidateEvent subscriber, with and without
//   the xRec and CurrFieldNo parameters, and the code it calls read, and under which caller the Validate runs. Every cell logs each
//   site in firing order ('V' the Mode trigger, 'T' the table procedure, 'X' the table extension procedure, 'P' a second
//   table procedure, 'C'/'CP' a codeunit the trigger hands Rec to, 'XS'/'XB'/'XM' the other subscriber shapes, 'I' the
//   "Item No." trigger) as x=<xRec> r=<Rec>, a record as Mode ordinal/Series/"Item No.", then the variable and the stored rows.
//   Before the Validate the stored row holds 0/OLD/I1 and the record variable 0/NEW/I1.
// Cells: a codeunit the subscriber calls, xRec by value, CurrFieldNo in the second place, a manual subscriber, a SingleInstance
//   subscriber, a Modify, a Get or a field write before the call, a field without OnValidate, a table extension field; the
//   Validate from the table's own OnModify and OnInsert, nested in a trigger, under Codeunit.Run and a TryFunction; the Validate
//   from a FieldRef, a TestPage (also OpenNew) and an XmlPort (new and existing row). Origins: after Insert, after Get, and a
//   temporary table where marked in the test name.
// Facts (measured on 29.0, 28.5 and 27.5, identical): see the Expect lines; they are the measured route of xRec and Rec for
//   every site and caller above.
// BC versions: 27.5, 28.5, 29.0
table 81040 "XRK V Doc"
{
    fields
    {
        field(1; K; Integer) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; K) { Clustered = true; } }
}

table 81031 "XRK V Line"
{
    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; Mode; Option)
        {
            OptionMembers = Purchase,Production;
            trigger OnValidate()
            var
                Log: Codeunit "XRK V Log";
            begin
                if Log.Mode() <> '' then
                    Log.Add('T x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
            end;
        }
        field(3; Series; Code[20]) { }
        field(4; Outer; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "XRK V Log";
            begin
                if Log.Mode() <> '' then
                    Log.Add('OT x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
                Series := 'MID';
                Validate(Mode, Mode::Production);
            end;
        }
    }
    keys { key(PK; "Line No.") { Clustered = true; } }

    trigger OnInsert()
    var
        Log: Codeunit "XRK V Log";
    begin
        if Log.Mode() in ['own-insert', 'own-insert-after'] then begin
            Log.Add('TI x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
            Validate(Mode, Mode::Production);
        end;
    end;

    trigger OnModify()
    var
        Log: Codeunit "XRK V Log";
        RR: RecordRef;
    begin
        if Log.Mode() in ['own-modify', 'own-modify-after'] then begin
            Log.Add('TM x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
            Validate(Mode, Mode::Production);
        end;
        if Log.Mode() = 'own-modify-fieldref' then begin
            Log.Add('TM x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
            RR.GetTable(Rec);
            RR.Field(2).Validate(1);
            RR.SetTable(Rec);
        end;
    end;

    procedure TableRead(Tag: Text) var Log: Codeunit "XRK V Log"; begin Log.Add(Tag + ' x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec)); end;
}

tableextension 81032 "XRK V Line Ext" extends "XRK V Line"
{
    fields
    {
        field(56830; ExtField; Integer) { trigger OnValidate() begin end; }
    }
    procedure ExtRead(Tag: Text) var Log: Codeunit "XRK V Log"; begin Log.Add(Tag + ' x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec)); end;
    procedure ExtCallsRecProc() begin Rec.TableRead('R'); end;
    procedure ExtThroughHelper() var Helper: Codeunit "XRK V Helper"; begin Helper.CallExt(Rec); end;
}

page 81038 "XRK V Card"
{
    PageType = Card;
    SourceTable = "XRK V Line";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            field(Mode; Rec.Mode) { ApplicationArea = All; }
        }
    }
}

xmlport 81039 "XRK V Import"
{
    Direction = Import;
    Format = Xml;
    schema
    {
        textelement(Root)
        {
            tableelement(Line; "XRK V Line")
            {
                AutoUpdate = true;
                fieldelement(LineNo; Line."Line No.") { }
                fieldelement(Series; Line.Series) { MinOccurs = Zero; }
                fieldelement(Mode; Line.Mode) { FieldValidate = Yes; MinOccurs = Zero; }
            }
        }
    }
}

codeunit 81030 "XRK V Log"
{
    SingleInstance = true;
    var
        CfgMode: Text;
        Entries: Text;
    procedure Set(NewMode: Text) begin CfgMode := NewMode; Entries := ''; end;
    procedure Mode(): Text begin exit(CfgMode); end;
    procedure Add(Entry: Text) begin Entries += Entry + ';'; end;
    procedure Take(): Text var R: Text; begin R := Entries; Entries := ''; exit(R); end;
    procedure Fmt(Line: Record "XRK V Line"): Text begin exit(Format(Line.Mode, 0, 2) + '/' + Line.Series); end;
}

codeunit 81033 "XRK V Helper"
{
    procedure CallExt(var Line: Record "XRK V Line") begin Line.ExtRead('C'); Line.TableRead('CP'); end;
}

codeunit 81034 "XRK V Subscriber"
{
    [EventSubscriber(ObjectType::Table, Database::"XRK V Line", 'OnAfterValidateEvent', 'Mode', false, false)]
    local procedure OnAfterValidateMode(var Rec: Record "XRK V Line"; var xRec: Record "XRK V Line"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XRK V Log";
        Helper: Codeunit "XRK V Helper";
    begin
        case Log.Mode() of
            'after', 'own-modify-after', 'own-insert-after', 'own-modify-fieldref':
                begin
                    Log.Add('A x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec) + ' f=' + Format(CurrFieldNo));
                    Rec.ExtRead('X');
                    Rec.TableRead('P');
                end;
            'after-helper':
                Helper.CallExt(Rec);
            'after-descendant':
                Rec.ExtThroughHelper();
            'after-modify':
                begin
                    Rec.Modify();
                    Rec.ExtRead('X');
                end;
            'after-get':
                begin
                    Rec.Get(Rec."Line No.");
                    Rec.ExtRead('X');
                end;
            'after-write':
                begin
                    Rec.Series := 'SUB';
                    Rec.ExtRead('X');
                end;
            'after-rec-proc':
                Rec.ExtCallsRecProc();
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRK V Line", 'OnAfterValidateEvent', 'Mode', false, false)]
    local procedure OnAfterValidateModeRecOnly(var Rec: Record "XRK V Line")
    var
        Log: Codeunit "XRK V Log";
    begin
        if Log.Mode() in ['rec-only', 'own-modify', 'own-insert'] then begin
            Rec.ExtRead('X');
            Rec.TableRead('P');
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRK V Line", 'OnAfterValidateEvent', 'Mode', false, false)]
    local procedure OnAfterValidateModeXRecByValue(var Rec: Record "XRK V Line"; xRec: Record "XRK V Line"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XRK V Log";
    begin
        if Log.Mode() <> 'xrec-by-value' then
            exit;
        Log.Add('AV x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
        Rec.ExtRead('X');
        Rec.TableRead('P');
    end;

    // Parameters bind by name: CurrFieldNo by value in the second place, xRec third.
    [EventSubscriber(ObjectType::Table, Database::"XRK V Line", 'OnAfterValidateEvent', 'Mode', false, false)]
    local procedure OnAfterValidateModeFieldNoSecond(var Rec: Record "XRK V Line"; CurrFieldNo: Integer; xRec: Record "XRK V Line")
    var
        Log: Codeunit "XRK V Log";
    begin
        if Log.Mode() <> 'fieldno-second' then
            exit;
        Log.Add('AF x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec) + ' f=' + Format(CurrFieldNo));
        Rec.ExtRead('X');
        Rec.TableRead('P');
    end;
}

codeunit 81035 "XRK V Single Subscriber"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Table, Database::"XRK V Line", 'OnAfterValidateEvent', 'Mode', false, false)]
    local procedure OnAfterValidateMode(var Rec: Record "XRK V Line")
    var
        Log: Codeunit "XRK V Log";
    begin
        if Log.Mode() = 'single' then begin
            Rec.ExtRead('X');
            Rec.TableRead('P');
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRK V Line", 'OnAfterValidateEvent', 'Series', false, false)]
    local procedure OnAfterValidateSeries(var Rec: Record "XRK V Line"; var xRec: Record "XRK V Line")
    var
        Log: Codeunit "XRK V Log";
    begin
        if Log.Mode() = 'no-trigger' then begin
            Log.Add('AS x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
            Rec.ExtRead('X');
            Rec.TableRead('P');
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRK V Line", 'OnAfterValidateEvent', 'ExtField', false, false)]
    local procedure OnAfterValidateExtField(var Rec: Record "XRK V Line"; var xRec: Record "XRK V Line")
    var
        Log: Codeunit "XRK V Log";
    begin
        if Log.Mode() = 'ext-field' then begin
            Log.Add('AE x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
            Rec.ExtRead('X');
            Rec.TableRead('P');
        end;
    end;
}

codeunit 81036 "XRK V Runner"
{
    TableNo = "XRK V Line";
    trigger OnRun()
    begin
        Rec.Validate(Mode, Rec.Mode::Production);
    end;
}

codeunit 81037 "XRK V Manual Subscriber"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"XRK V Line", 'OnAfterValidateEvent', 'Mode', false, false)]
    local procedure OnAfterValidateMode(var Rec: Record "XRK V Line"; var xRec: Record "XRK V Line"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XRK V Log";
    begin
        Log.Add('AM x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
        Rec.ExtRead('X');
        Rec.TableRead('P');
    end;
}
codeunit 81041 "XRK V Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XRK V Log";

    local procedure Fresh(var Line: Record "XRK V Line")
    begin
        Log.Set('');
        Line.DeleteAll();
        Line.Init();
        Line."Line No." := 1;
        Line.Series := 'NEW';
    end;

    local procedure AfterInsert(var Line: Record "XRK V Line")
    begin
        Log.Set('');
        Line.DeleteAll();
        Line.Init();
        Line."Line No." := 1;
        Line.Series := 'OLD';
        Line.Insert(false);
        Line.Series := 'NEW';
    end;

    local procedure AfterGet(var Line: Record "XRK V Line")
    begin
        AfterInsert(Line);
        Clear(Line);
        Line.Get(1);
        Line.Series := 'NEW';
    end;

    local procedure ValidateMode(var Line: Record "XRK V Line"; CfgMode: Text)
    begin
        Log.Set(CfgMode);
        Line.Validate(Mode, Line.Mode::Production);
    end;

    [TryFunction]
    local procedure TryValidate(var Line: Record "XRK V Line")
    begin
        Line.Validate(Mode, Line.Mode::Production);
    end;

    local procedure Import(Xml: Text)
    var
        Doc: Record "XRK V Doc";
        OutS: OutStream;
        InS: InStream;
    begin
        Doc.Data.CreateOutStream(OutS);
        OutS.WriteText(Xml);
        Doc.Data.CreateInStream(InS);
        Xmlport.Import(Xmlport::"XRK V Import", InS);
    end;

    local procedure Rows(var Line: Record "XRK V Line"): Text
    var
        Stored: Record "XRK V Line";
        Tmp: Record "XRK V Line" temporary;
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

    local procedure Done(var Line: Record "XRK V Line"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('rec', Log.Fmt(Line));
        Observer.Observe('rows', Rows(Line));
        Log.Set('');
    end;

    [Test]
    procedure After_DescendantThroughCodeunit_AfterInsert()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'after-descendant');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;C x=0/NEW r=1/NEW;CP x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure After_ThroughCodeunit_AfterInsert()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'after-helper');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;C x=0/NEW r=1/NEW;CP x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure After_ThroughCodeunit_AfterGet()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterGet(L);
        ValidateMode(L, 'after-helper');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;C x=0/NEW r=1/NEW;CP x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure After_ThroughCodeunit_Temporary()
    var
        L: Record "XRK V Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'after-helper');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;C x=0/NEW r=1/NEW;CP x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure After_XRecByValue_AfterInsert()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'xrec-by-value');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;AV x=0/NEW r=1/NEW;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure After_XRecByValue_AfterGet()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterGet(L);
        ValidateMode(L, 'xrec-by-value');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;AV x=0/NEW r=1/NEW;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure After_XRecByValue_Temporary()
    var
        L: Record "XRK V Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'xrec-by-value');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;AV x=0/NEW r=1/NEW;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure After_CurrFieldNoSecondXRecThird_AfterInsert()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'fieldno-second');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;AF x=0/NEW r=1/NEW f=0;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure After_ManualSubscriber_AfterInsert()
    var
        L: Record "XRK V Line";
        M: Codeunit "XRK V Manual Subscriber";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        BindSubscription(M);
        ValidateMode(L, 'manual');
        UnbindSubscription(M);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;AM x=0/NEW r=1/NEW;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure After_ManualSubscriber_AfterGet()
    var
        L: Record "XRK V Line";
        M: Codeunit "XRK V Manual Subscriber";
        Observer: Codeunit "Probe Observer";
    begin
        AfterGet(L);
        BindSubscription(M);
        ValidateMode(L, 'manual');
        UnbindSubscription(M);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;AM x=0/NEW r=1/NEW;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure After_ManualSubscriber_Temporary()
    var
        L: Record "XRK V Line" temporary;
        M: Codeunit "XRK V Manual Subscriber";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        BindSubscription(M);
        ValidateMode(L, 'manual');
        UnbindSubscription(M);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;AM x=0/NEW r=1/NEW;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateFromOwnOnModify_RecOnly_AfterInsert()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('own-modify');
        L.Modify(true);
        Done(L, Observer);
        Observer.Expect('log', 'TM x=0/NEW r=0/NEW;T x=0/NEW r=1/NEW;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:1/NEW,');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateFromOwnOnModify_RecOnly_Temporary()
    var
        L: Record "XRK V Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('own-modify');
        L.Modify(true);
        Done(L, Observer);
        Observer.Expect('log', 'TM x=0/NEW r=0/NEW;T x=0/NEW r=1/NEW;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:1/NEW,');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateFromOwnOnModify_WithXRec_AfterInsert()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('own-modify-after');
        L.Modify(true);
        Done(L, Observer);
        Observer.Expect('log', 'TM x=0/NEW r=0/NEW;T x=0/NEW r=1/NEW;A x=0/NEW r=1/NEW f=0;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:1/NEW,');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateFromOwnOnModify_WithXRec_Temporary()
    var
        L: Record "XRK V Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('own-modify-after');
        L.Modify(true);
        Done(L, Observer);
        Observer.Expect('log', 'TM x=0/NEW r=0/NEW;T x=0/NEW r=1/NEW;A x=0/NEW r=1/NEW f=0;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:1/NEW,');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateFromOwnOnInsert_RecOnly_Fresh()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        Fresh(L);
        Log.Set('own-insert');
        L.Insert(true);
        Done(L, Observer);
        Observer.Expect('log', 'TI x=0/NEW r=0/NEW;T x=0/NEW r=1/NEW;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:1/NEW,');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateFromOwnOnInsert_RecOnly_Temporary()
    var
        L: Record "XRK V Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Fresh(L);
        Log.Set('own-insert');
        L.Insert(true);
        Done(L, Observer);
        Observer.Expect('log', 'TI x=0/NEW r=0/NEW;T x=0/NEW r=1/NEW;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:1/NEW,');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateFromOwnOnInsert_WithXRec_Fresh()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        Fresh(L);
        Log.Set('own-insert-after');
        L.Insert(true);
        Done(L, Observer);
        Observer.Expect('log', 'TI x=0/NEW r=0/NEW;T x=0/NEW r=1/NEW;A x=0/NEW r=1/NEW f=0;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:1/NEW,');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateFromOwnOnInsert_WithXRec_Temporary()
    var
        L: Record "XRK V Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Fresh(L);
        Log.Set('own-insert-after');
        L.Insert(true);
        Done(L, Observer);
        Observer.Expect('log', 'TI x=0/NEW r=0/NEW;T x=0/NEW r=1/NEW;A x=0/NEW r=1/NEW f=0;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:1/NEW,');
        Observer.Verify();
    end;

    [Test]
    procedure NestedInTrigger_RecOnly()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('rec-only');
        L.Validate(Outer, 1);
        Done(L, Observer);
        Observer.Expect('log', 'OT x=0/NEW r=0/NEW;T x=0/NEW r=1/MID;X x=0/NEW r=1/MID;P x=0/NEW r=1/MID;');
        Observer.Expect('rec', '1/MID');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure NestedInTrigger_WithXRec()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('after');
        L.Validate(Outer, 1);
        Done(L, Observer);
        Observer.Expect('log', 'OT x=0/NEW r=0/NEW;T x=0/NEW r=1/MID;A x=0/NEW r=1/MID f=0;X x=0/NEW r=1/MID;P x=0/NEW r=1/MID;');
        Observer.Expect('rec', '1/MID');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure After_SingleInstanceSubscriber_AfterInsert()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'single');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure After_SingleInstanceSubscriber_Temporary()
    var
        L: Record "XRK V Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'single');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure After_ModifyBeforeCall_AfterInsert()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'after-modify');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;X x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:1/NEW,');
        Observer.Verify();
    end;

    [Test]
    procedure After_ModifyBeforeCall_AfterGet()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterGet(L);
        ValidateMode(L, 'after-modify');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;X x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:1/NEW,');
        Observer.Verify();
    end;

    [Test]
    procedure After_GetBeforeCall_AfterInsert()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'after-get');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;X x=0/NEW r=0/OLD;');
        Observer.Expect('rec', '0/OLD');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure After_GetBeforeCall_Temporary()
    var
        L: Record "XRK V Line" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'after-get');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;X x=0/NEW r=0/OLD;');
        Observer.Expect('rec', '0/OLD');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure After_FieldWrittenBeforeCall_AfterInsert()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'after-write');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;X x=0/NEW r=1/SUB;');
        Observer.Expect('rec', '1/SUB');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure After_RecDotProcInSharedProc_AfterInsert()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        ValidateMode(L, 'after-rec-proc');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;R x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure FieldWithoutOnValidate()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('no-trigger');
        L.Validate(Series, 'NEW2');
        Done(L, Observer);
        Observer.Expect('log', 'AS x=0/NEW r=0/NEW2;X x=0/NEW r=0/NEW2;P x=0/NEW r=0/NEW2;');
        Observer.Expect('rec', '0/NEW2');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure TableExtensionField()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('ext-field');
        L.Validate(ExtField, 1);
        Done(L, Observer);
        Observer.Expect('log', 'AE x=0/NEW r=0/NEW;X x=0/NEW r=0/NEW;P x=0/NEW r=0/NEW;');
        Observer.Expect('rec', '0/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateFromCodeunitRun_RecOnly()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('rec-only');
        Codeunit.Run(Codeunit::"XRK V Runner", L);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateFromCodeunitRun_WithXRec()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('after');
        Codeunit.Run(Codeunit::"XRK V Runner", L);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;A x=0/NEW r=1/NEW f=0;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateFromTryFunction_RecOnly()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('rec-only');
        if TryValidate(L) then Log.Add('try ok');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;try ok;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure ValidateFromTryFunction_WithXRec()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('after');
        if TryValidate(L) then Log.Add('try ok');
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;A x=0/NEW r=1/NEW f=0;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;try ok;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_WithXRec_AfterInsert()
    var
        L: Record "XRK V Line";
        RR: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        RR.GetTable(L);
        Log.Set('after');
        RR.Field(2).Validate(1);
        RR.SetTable(L);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;A x=0/NEW r=1/NEW f=0;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_WithXRec_Temporary()
    var
        L: Record "XRK V Line" temporary;
        RR: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        RR.GetTable(L);
        Log.Set('after');
        RR.Field(2).Validate(1);
        RR.SetTable(L);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;A x=0/NEW r=1/NEW f=0;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_ThroughCodeunit_AfterInsert()
    var
        L: Record "XRK V Line";
        RR: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        RR.GetTable(L);
        Log.Set('after-helper');
        RR.Field(2).Validate(1);
        RR.SetTable(L);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;C x=0/NEW r=1/NEW;CP x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_WithXRec_OpenFindFirst()
    var
        L: Record "XRK V Line";
        RR: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        RR.Open(Database::"XRK V Line");
        RR.FindFirst();
        RR.Field(3).Value := 'NEW';
        Log.Set('after');
        RR.Field(2).Validate(1);
        RR.SetTable(L);
        RR.Close();
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/NEW r=1/NEW;A x=0/NEW r=1/NEW f=0;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_UnderOwnOnModify()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('own-modify-fieldref');
        L.Modify(true);
        Done(L, Observer);
        Observer.Expect('log', 'TM x=0/NEW r=0/NEW;T x=0/NEW r=1/NEW;A x=0/NEW r=1/NEW f=0;X x=0/NEW r=1/NEW;P x=0/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:1/NEW,');
        Observer.Verify();
    end;

    [Test]
    procedure TestPage_WithXRec_AfterInsert()
    var
        L: Record "XRK V Line";
        P: TestPage "XRK V Card";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        P.OpenEdit();
        P.GoToRecord(L);
        Log.Set('after');
        P.Mode.SetValue(L.Mode::Production);
        P.Close();
        L.Get(1);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/OLD r=1/OLD;A x=0/OLD r=1/OLD f=2;X x=0/OLD r=1/OLD;P x=0/OLD r=1/OLD;');
        Observer.Expect('rec', '1/OLD');
        Observer.Expect('rows', '1:1/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure TestPage_ThroughCodeunit_AfterInsert()
    var
        L: Record "XRK V Line";
        P: TestPage "XRK V Card";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        P.OpenEdit();
        P.GoToRecord(L);
        Log.Set('after-helper');
        P.Mode.SetValue(L.Mode::Production);
        P.Close();
        L.Get(1);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/OLD r=1/OLD;C x=0/OLD r=1/OLD;CP x=0/OLD r=1/OLD;');
        Observer.Expect('rec', '1/OLD');
        Observer.Expect('rows', '1:1/OLD,');
        Observer.Verify();
    end;

    [Test]
    procedure TestPage_WithXRec_OpenNew()
    var
        L: Record "XRK V Line";
        P: TestPage "XRK V Card";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        P.OpenNew();
        P.LineNo.SetValue(2);
        Log.Set('after');
        P.Mode.SetValue(L.Mode::Production);
        P.Close();
        L.Get(2);
        Done(L, Observer);
        Observer.Expect('log', 'T x=0/ r=1/;A x=0/ r=1/ f=2;X x=0/ r=1/;P x=0/ r=1/;');
        Observer.Expect('rec', '1/');
        Observer.Expect('rows', '1:0/OLD,2:1/,');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_WithXRec_NewRow()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('after');
        Import('<Root><Line><LineNo>2</LineNo><Series>NEW</Series><Mode>Production</Mode></Line></Root>');
        L.Get(2);
        Done(L, Observer);
        Observer.Expect('log', 'T x=1/NEW r=1/NEW;A x=1/NEW r=1/NEW f=0;X x=1/NEW r=1/NEW;P x=1/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:0/OLD,2:1/NEW,');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_WithXRec_ExistingRow()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('after');
        Import('<Root><Line><LineNo>1</LineNo><Series>NEW</Series><Mode>Production</Mode></Line></Root>');
        L.Get(1);
        Done(L, Observer);
        Observer.Expect('log', 'T x=1/NEW r=1/NEW;A x=1/NEW r=1/NEW f=0;X x=1/NEW r=1/NEW;P x=1/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:1/NEW,');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_ThroughCodeunit_ExistingRow()
    var
        L: Record "XRK V Line";
        Observer: Codeunit "Probe Observer";
    begin
        AfterInsert(L);
        Log.Set('after-helper');
        Import('<Root><Line><LineNo>1</LineNo><Series>NEW</Series><Mode>Production</Mode></Line></Root>');
        L.Get(1);
        Done(L, Observer);
        Observer.Expect('log', 'T x=1/NEW r=1/NEW;C x=1/NEW r=1/NEW;CP x=1/NEW r=1/NEW;');
        Observer.Expect('rec', '1/NEW');
        Observer.Expect('rows', '1:1/NEW,');
        Observer.Verify();
    end;

}
