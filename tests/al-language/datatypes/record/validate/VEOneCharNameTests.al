// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe (values pinned): al-runner issue 10092. OnBeforeValidateEvent and OnAfterValidateEvent of a table field whose name has one
// character, next to a field of two characters: a table extension field, a non-Code field, FieldRef.Validate, a TestPage SetValue, a
// page control named differently from its field, and a name that is an underscore. Each subscriber appends to Trace of the record:
// B before, A after; the field's OnValidate trigger appends T.
// BC versions: 27-29

// local object: the field names are what is under test.
table 68812 "VE One Char Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; Q; Integer)
        {
            trigger OnValidate()
            begin
                Trace += 'T';
            end;
        }
        field(3; QQ; Integer)
        {
            trigger OnValidate()
            begin
                Trace += 'T';
            end;
        }
        field(4; CD; Code[10]) { }
        field(5; E; Code[10]) { }
        field(6; "_"; Code[10]) { }
        field(7; "12"; Code[10]) { }
        field(10; Trace; Text[50]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// local object: table extension fields with one-character and two-character names are under test.
tableextension 68812 "VE One Char Row Ext" extends "VE One Char Row"
{
    fields
    {
        field(68812; X; Code[10])
        {
            trigger OnValidate()
            begin
                Trace += 'T';
            end;
        }
        field(68813; XY; Code[10])
        {
            trigger OnValidate()
            begin
                Trace += 'T';
            end;
        }
    }
}

// local object: controls over the fields under test, two of them named with the other length than their field.
page 68813 "VE One Char Card"
{
    PageType = Card;
    SourceTable = "VE One Char Row";

    layout
    {
        area(Content)
        {
            field(K; Rec.K) { ApplicationArea = All; }
            field(Q; Rec.Q) { ApplicationArea = All; }
            field(QQ; Rec.QQ) { ApplicationArea = All; }
            field(C; Rec.CD) { ApplicationArea = All; }
            field(ECtl; Rec.E) { ApplicationArea = All; }
            field(Trace; Rec.Trace) { ApplicationArea = All; }
        }
    }
}

codeunit 68973 "VE One Char Name Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    EventSubscriberInstance = Manual;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        Row: Record "VE One Char Row";
    begin
        Row.DeleteAll();
    end;

    [EventSubscriber(ObjectType::Table, Database::"VE One Char Row", 'OnBeforeValidateEvent', 'Q', false, false)]
    local procedure BeforeQ(var Rec: Record "VE One Char Row")
    begin
        Rec.Trace += 'B';
    end;

    [EventSubscriber(ObjectType::Table, Database::"VE One Char Row", 'OnAfterValidateEvent', 'Q', false, false)]
    local procedure AfterQ(var Rec: Record "VE One Char Row")
    begin
        Rec.Trace += 'A';
    end;

    [EventSubscriber(ObjectType::Table, Database::"VE One Char Row", 'OnBeforeValidateEvent', 'QQ', false, false)]
    local procedure BeforeQQ(var Rec: Record "VE One Char Row")
    begin
        Rec.Trace += 'B';
    end;

    [EventSubscriber(ObjectType::Table, Database::"VE One Char Row", 'OnAfterValidateEvent', 'QQ', false, false)]
    local procedure AfterQQ(var Rec: Record "VE One Char Row")
    begin
        Rec.Trace += 'A';
    end;

    [EventSubscriber(ObjectType::Table, Database::"VE One Char Row", 'OnBeforeValidateEvent', 'CD', false, false)]
    local procedure BeforeCD(var Rec: Record "VE One Char Row")
    begin
        Rec.Trace += 'B';
    end;

    [EventSubscriber(ObjectType::Table, Database::"VE One Char Row", 'OnAfterValidateEvent', 'CD', false, false)]
    local procedure AfterCD(var Rec: Record "VE One Char Row")
    begin
        Rec.Trace += 'A';
    end;

    [EventSubscriber(ObjectType::Table, Database::"VE One Char Row", 'OnBeforeValidateEvent', 'E', false, false)]
    local procedure BeforeE(var Rec: Record "VE One Char Row")
    begin
        Rec.Trace += 'B';
    end;

    [EventSubscriber(ObjectType::Table, Database::"VE One Char Row", 'OnAfterValidateEvent', 'E', false, false)]
    local procedure AfterE(var Rec: Record "VE One Char Row")
    begin
        Rec.Trace += 'A';
    end;

    [EventSubscriber(ObjectType::Table, Database::"VE One Char Row", 'OnBeforeValidateEvent', '_', false, false)]
    local procedure BeforeUnderscore(var Rec: Record "VE One Char Row")
    begin
        Rec.Trace += 'B';
    end;

    [EventSubscriber(ObjectType::Table, Database::"VE One Char Row", 'OnAfterValidateEvent', '_', false, false)]
    local procedure AfterUnderscore(var Rec: Record "VE One Char Row")
    begin
        Rec.Trace += 'A';
    end;

    [EventSubscriber(ObjectType::Table, Database::"VE One Char Row", 'OnBeforeValidateEvent', '12', false, false)]
    local procedure BeforeOneTwo(var Rec: Record "VE One Char Row")
    begin
        Rec.Trace += 'B';
    end;

    [EventSubscriber(ObjectType::Table, Database::"VE One Char Row", 'OnAfterValidateEvent', '12', false, false)]
    local procedure AfterOneTwo(var Rec: Record "VE One Char Row")
    begin
        Rec.Trace += 'A';
    end;

    [EventSubscriber(ObjectType::Table, Database::"VE One Char Row", 'OnBeforeValidateEvent', 'X', false, false)]
    local procedure BeforeX(var Rec: Record "VE One Char Row")
    begin
        Rec.Trace += 'B';
    end;

    [EventSubscriber(ObjectType::Table, Database::"VE One Char Row", 'OnAfterValidateEvent', 'X', false, false)]
    local procedure AfterX(var Rec: Record "VE One Char Row")
    begin
        Rec.Trace += 'A';
    end;

    [EventSubscriber(ObjectType::Table, Database::"VE One Char Row", 'OnBeforeValidateEvent', 'XY', false, false)]
    local procedure BeforeXY(var Rec: Record "VE One Char Row")
    begin
        Rec.Trace += 'B';
    end;

    [EventSubscriber(ObjectType::Table, Database::"VE One Char Row", 'OnAfterValidateEvent', 'XY', false, false)]
    local procedure AfterXY(var Rec: Record "VE One Char Row")
    begin
        Rec.Trace += 'A';
    end;

    [Test]
    procedure Validate_ExtensionFieldOfOneCharacter_RaisesNoEvents()
    // CLAIM: Validate of the table extension field X runs its trigger only; the extension field XY also raises both events.
    var
        Subscribers: Codeunit "VE One Char Name Tests";
        Row: Record "VE One Char Row";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Row.Validate(X, 'V');
        Observer.Observe('X', Row.Trace);
        Row.Trace := '';
        Row.Validate(XY, 'V');
        Observer.Observe('XY', Row.Trace);
        Observer.Expect('X', 'T');
        Observer.Expect('XY', 'BTA');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_IntegerFieldOfOneCharacter_RaisesNoEvents()
    // CLAIM: Validate of the Integer field Q runs its trigger only; the Integer field QQ also raises both events.
    var
        Subscribers: Codeunit "VE One Char Name Tests";
        Row: Record "VE One Char Row";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Row.Validate(Q, 7);
        Observer.Observe('Q', Row.Trace);
        Row.Trace := '';
        Row.Validate(QQ, 7);
        Observer.Observe('QQ', Row.Trace);
        Observer.Expect('Q', 'T');
        Observer.Expect('QQ', 'BTA');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefValidate_FieldOfOneCharacter_RaisesNoEvents()
    // CLAIM: FieldRef.Validate of the field Q runs its trigger only; of the field QQ it also raises both events.
    var
        Subscribers: Codeunit "VE One Char Name Tests";
        Row: Record "VE One Char Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        Initialize();
        BindSubscription(Subscribers);
        RecRef.Open(Database::"VE One Char Row");
        FldRef := RecRef.Field(Row.FieldNo(Q));
        FldRef.Validate(7);
        RecRef.SetTable(Row);
        Observer.Observe('Q', Row.Trace);
        Row.Trace := '';
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(Row.FieldNo(QQ));
        FldRef.Validate(7);
        RecRef.SetTable(Row);
        Observer.Observe('QQ', Row.Trace);
        Observer.Expect('Q', 'T');
        Observer.Expect('QQ', 'BTA');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageSetValue_FieldOfOneCharacter_RaisesNoEvents()
    // CLAIM: SetValue on the control of the field Q runs the trigger only; on the control of QQ it also raises both events.
    var
        Subscribers: Codeunit "VE One Char Name Tests";
        Card: TestPage "VE One Char Card";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Card.OpenNew();
        Card.K.SetValue('Q');
        Card.Q.SetValue(7);
        Observer.Observe('Q', Card.Trace.Value);
        Card.Close();
        Card.OpenNew();
        Card.K.SetValue('QQ');
        Card.QQ.SetValue(7);
        Observer.Observe('QQ', Card.Trace.Value);
        Card.Close();
        Observer.Expect('Q', 'T');
        Observer.Expect('QQ', 'BTA');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageSetValue_ControlNameLength_DoesNotCount()
    // CLAIM: the field name decides, not the control name: control C over field CD raises both events, control ECtl over field E none.
    var
        Subscribers: Codeunit "VE One Char Name Tests";
        Card: TestPage "VE One Char Card";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Card.OpenNew();
        Card.K.SetValue('C');
        Card.C.SetValue('V');
        Observer.Observe('control C, field CD', Card.Trace.Value);
        Card.Close();
        Card.OpenNew();
        Card.K.SetValue('ECTL');
        Card.ECtl.SetValue('V');
        Observer.Observe('control ECtl, field E', Card.Trace.Value);
        Observer.Observe('E', Card.ECtl.Value);
        Card.Close();
        Observer.Expect('control C, field CD', 'BA');
        Observer.Expect('control ECtl, field E', '');
        Observer.Expect('E', 'V');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_UnderscoreFieldName_RaisesNoEvents()
    // CLAIM: Validate of the field named _ raises no events; the field named 12 raises both.
    var
        Subscribers: Codeunit "VE One Char Name Tests";
        Row: Record "VE One Char Row";
    begin
        Initialize();
        BindSubscription(Subscribers);
        Row.Validate("_", 'V');
        Observer.Observe('_', Row.Trace);
        Observer.Observe('_ value', Row."_");
        Row.Trace := '';
        Row.Validate("12", 'V');
        Observer.Observe('12', Row.Trace);
        Observer.Expect('_', '');
        Observer.Expect('_ value', 'V');
        Observer.Expect('12', 'BA');
        Observer.Verify();
    end;
}
