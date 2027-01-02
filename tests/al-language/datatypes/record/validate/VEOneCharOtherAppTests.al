// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe (values pinned): al-runner issue 10092, the shapes next to VEOneCharNameTests.al: a one-character field that a table
// extension adds to a table of another app (Base Application "Source Code"), a one-character name outside ASCII, and
// subscribers that declare xRec and CurrFieldNo, for a Validate from code and through a TestPage. Measured on BC 28.5 with a
// standalone app. Each subscriber appends to Trace of the record: B before, A after, each followed by CurrFieldNo where the
// subscriber declares it; the field's OnValidate trigger appends T.
// BC versions: 27-29

// local object: a one-character and a two-character field on another app's table are under test.
tableextension 68891 "VE Two Source Code Ext" extends "Source Code"
{
    fields
    {
        field(68891; Z; Integer)
        {
            trigger OnValidate()
            begin
                "VE Two Trace" += 'T';
            end;
        }
        field(68892; ZZ; Integer)
        {
            trigger OnValidate()
            begin
                "VE Two Trace" += 'T';
            end;
        }
        field(68893; "VE Two Trace"; Text[50]) { }
    }
}

// local object: the field names are what is under test.
table 68891 "VE Two Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; "Ü"; Integer)
        {
            trigger OnValidate()
            begin
                Trace += 'T';
            end;
        }
        field(3; Q; Integer)
        {
            trigger OnValidate()
            begin
                Trace += 'T';
            end;
        }
        field(4; QQ; Integer)
        {
            trigger OnValidate()
            begin
                Trace += 'T';
            end;
        }
        field(10; Trace; Text[50]) { }
        field(11; Data; Blob) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// local object: the XmlPort import route.
xmlport 68891 "VE Two Port"
{
    schema
    {
        textelement(root)
        {
            tableelement(Row; "VE Two Row")
            {
                fieldelement(K; Row.K) { }
                fieldelement(Q; Row.Q)
                {
                    MinOccurs = Zero;
                }
                fieldelement(QQ; Row.QQ)
                {
                    MinOccurs = Zero;
                }
            }
        }
    }
}

// local object: the TestPage route of the CurrFieldNo cells.
page 68891 "VE Two Card"
{
    PageType = Card;
    SourceTable = "VE Two Row";

    layout
    {
        area(Content)
        {
            field(K; Rec.K) { ApplicationArea = All; }
            field(Q; Rec.Q) { ApplicationArea = All; }
            field(QQ; Rec.QQ) { ApplicationArea = All; }
            field(Trace; Rec.Trace) { ApplicationArea = All; }
        }
    }
}

// local object: subscribers to the fields under test.
codeunit 68891 "VE Two Subscribers"
{
    [EventSubscriber(ObjectType::Table, Database::"Source Code", 'OnBeforeValidateEvent', 'Z', false, false)]
    local procedure BeforeZ(var Rec: Record "Source Code")
    begin
        Rec."VE Two Trace" += 'B';
    end;

    [EventSubscriber(ObjectType::Table, Database::"Source Code", 'OnAfterValidateEvent', 'Z', false, false)]
    local procedure AfterZ(var Rec: Record "Source Code"; var xRec: Record "Source Code"; CurrFieldNo: Integer)
    begin
        Rec."VE Two Trace" += 'A' + Format(CurrFieldNo);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Source Code", 'OnBeforeValidateEvent', 'ZZ', false, false)]
    local procedure BeforeZZ(var Rec: Record "Source Code")
    begin
        Rec."VE Two Trace" += 'B';
    end;

    [EventSubscriber(ObjectType::Table, Database::"Source Code", 'OnAfterValidateEvent', 'ZZ', false, false)]
    local procedure AfterZZ(var Rec: Record "Source Code"; var xRec: Record "Source Code"; CurrFieldNo: Integer)
    begin
        Rec."VE Two Trace" += 'A' + Format(CurrFieldNo);
    end;

    [EventSubscriber(ObjectType::Table, Database::"VE Two Row", 'OnBeforeValidateEvent', 'Ü', false, false)]
    local procedure BeforeU(var Rec: Record "VE Two Row")
    begin
        Rec.Trace += 'B';
    end;

    [EventSubscriber(ObjectType::Table, Database::"VE Two Row", 'OnBeforeValidateEvent', 'Q', false, false)]
    local procedure BeforeQ(var Rec: Record "VE Two Row"; var xRec: Record "VE Two Row"; CurrFieldNo: Integer)
    begin
        Rec.Trace += 'B' + Format(CurrFieldNo);
    end;

    [EventSubscriber(ObjectType::Table, Database::"VE Two Row", 'OnAfterValidateEvent', 'Q', false, false)]
    local procedure AfterQ(var Rec: Record "VE Two Row"; var xRec: Record "VE Two Row"; CurrFieldNo: Integer)
    begin
        Rec.Trace += 'A' + Format(CurrFieldNo);
    end;

    [EventSubscriber(ObjectType::Table, Database::"VE Two Row", 'OnBeforeValidateEvent', 'QQ', false, false)]
    local procedure BeforeQQ(var Rec: Record "VE Two Row"; var xRec: Record "VE Two Row"; CurrFieldNo: Integer)
    begin
        Rec.Trace += 'B' + Format(CurrFieldNo);
    end;

    [EventSubscriber(ObjectType::Table, Database::"VE Two Row", 'OnAfterValidateEvent', 'QQ', false, false)]
    local procedure AfterQQ(var Rec: Record "VE Two Row"; var xRec: Record "VE Two Row"; CurrFieldNo: Integer)
    begin
        Rec.Trace += 'A' + Format(CurrFieldNo);
    end;
}

codeunit 68892 "VE One Char Other App Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Validate_OneCharacterFieldOfAnotherAppsTable_RaisesNoEvents()
    // CLAIM: Validate of the extension field Z of "Source Code" runs its trigger only; the field ZZ also raises both events.
    var
        SourceCode: Record "Source Code";
    begin
        SourceCode.Validate(Z, 7);
        Observer.Observe('Z', SourceCode."VE Two Trace");
        SourceCode."VE Two Trace" := '';
        SourceCode.Validate(ZZ, 7);
        Observer.Observe('ZZ', SourceCode."VE Two Trace");
        Observer.Expect('Z', 'T');
        Observer.Expect('ZZ', 'BTA0');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_OneCharacterNameOutsideAscii_RaisesNoEvents()
    // CLAIM: Validate of the field Ü runs its trigger only.
    var
        Row: Record "VE Two Row";
    begin
        Row.Validate("Ü", 7);
        Observer.Observe('U', Row.Trace);
        Observer.Expect('U', 'T');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_SubscribersWithCurrFieldNo_OneCharacterRaisesNoEvents()
    // CLAIM: Subscribers that declare xRec and CurrFieldNo are not called for the field Q; they are for QQ, CurrFieldNo 0.
    var
        Row: Record "VE Two Row";
    begin
        Row.Validate(Q, 7);
        Observer.Observe('Q', Row.Trace);
        Row.Trace := '';
        Row.Validate(QQ, 7);
        Observer.Observe('QQ', Row.Trace);
        Observer.Expect('Q', 'T');
        Observer.Expect('QQ', 'B0TA0');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageSetValue_SubscribersWithCurrFieldNo_OneCharacterRaisesNoEvents()
    // CLAIM: SetValue on the control of Q runs the trigger only; on the control of QQ the subscribers see CurrFieldNo 4.
    var
        Card: TestPage "VE Two Card";
    begin
        Card.OpenNew();
        Card.K.SetValue('A');
        Card.Q.SetValue(7);
        Observer.Observe('Q', Card.Trace.Value());
        Card.Close();
        Card.OpenNew();
        Card.K.SetValue('B');
        Card.QQ.SetValue(7);
        Observer.Observe('QQ', Card.Trace.Value());
        Card.Close();
        Observer.Expect('Q', 'T');
        Observer.Expect('QQ', 'B4TA4');
        Observer.Verify();
    end;

    [Test]
    procedure TemporaryAndNoValue_OneCharacterRaisesNoEvents()
    // CLAIM: A temporary record, Validate(Q) without a value and FieldRef.Validate() run the trigger of Q only.
    var
        Temp: Record "VE Two Row" temporary;
        Row: Record "VE Two Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        Temp.Validate(Q, 7);
        Observer.Observe('temporary Q', Temp.Trace);
        Temp.Trace := '';
        Temp.Validate(QQ, 7);
        Observer.Observe('temporary QQ', Temp.Trace);
        Row.Validate(Q);
        Observer.Observe('Validate(Q)', Row.Trace);
        Row.Trace := '';
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(Row.FieldNo(Q));
        FldRef.Validate();
        RecRef.SetTable(Row);
        Observer.Observe('FieldRef.Validate()', Row.Trace);
        Observer.Expect('temporary Q', 'T');
        Observer.Expect('temporary QQ', 'B0TA0');
        Observer.Expect('Validate(Q)', 'T');
        Observer.Expect('FieldRef.Validate()', 'T');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPortImport_OneCharacterRaisesNoEvents()
    // CLAIM: An XmlPort import runs the trigger of Q only; for QQ it also raises both events.
    var
        Source: Record "VE Two Row";
        Row: Record "VE Two Row";
        Port: XmlPort "VE Two Port";
        Input: InStream;
        Output: OutStream;
    begin
        Source.K := 'SOURCE';
        Source.Data.CreateOutStream(Output);
        Output.WriteText('<root><Row><K>X1</K><Q>7</Q></Row><Row><K>X2</K><QQ>7</QQ></Row></root>');
        Source.Insert();
        Source.CalcFields(Data);
        Source.Data.CreateInStream(Input);
        Port.SetSource(Input);
        Port.Import();
        Row.Get('X1');
        Observer.Observe('Q', Row.Trace);
        Row.Get('X2');
        Observer.Observe('QQ', Row.Trace);
        Observer.Expect('Q', 'T');
        Observer.Expect('QQ', 'B0TA0');
        Observer.Verify();
    end;
}
