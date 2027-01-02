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
        Log: Codeunit "VE OC Log";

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

    [Test]
    procedure OneCharacterFieldsOfEveryType_RaiseNoEvents()
    // CLAIM: Validate of a one-character field of any type, and of one named 7 or %, raises no validate event; its
    // two-character twin raises both.
    var
        Row: Record "VE OC Types";
        Formula: DateFormula;
        Big: BigInteger;
        Span: Duration;
    begin
        Big := 5000000000L;
        Span := 1000;
        Evaluate(Formula, '<1D>');
        Log.Take();
        Row.Validate(B, true);
        Seen('B');
        Row.Validate(BB, true);
        Seen('BB');
        Row.Validate(D, 1.5);
        Seen('D');
        Row.Validate(DD, 1.5);
        Seen('DD');
        Row.Validate(I, Big);
        Seen('I');
        Row.Validate(II, Big);
        Seen('II');
        Row.Validate(X, 'v');
        Seen('X');
        Row.Validate(XX, 'v');
        Seen('XX');
        Row.Validate(A, 20200101D);
        Seen('A');
        Row.Validate(AA, 20200101D);
        Seen('AA');
        Row.Validate(M, 120000T);
        Seen('M');
        Row.Validate(MM, 120000T);
        Seen('MM');
        Row.Validate(W, CreateDateTime(20200101D, 120000T));
        Seen('W');
        Row.Validate(WW, CreateDateTime(20200101D, 120000T));
        Seen('WW');
        Row.Validate(O, Row.O::b);
        Seen('O');
        Row.Validate(OO, Row.OO::b);
        Seen('OO');
        Row.Validate(E, "VE OC Enum"::Two);
        Seen('E');
        Row.Validate(EE, "VE OC Enum"::Two);
        Seen('EE');
        Row.Validate(G, CreateGuid());
        Seen('G');
        Row.Validate(GG, CreateGuid());
        Seen('GG');
        Row.Validate(R, Row.RecordId());
        Seen('R');
        Row.Validate(RR, Row.RecordId());
        Seen('RR');
        Row.Validate(U, Span);
        Seen('U');
        Row.Validate(UU, Span);
        Seen('UU');
        Row.Validate(F, Formula);
        Seen('F');
        Row.Validate(FF, Formula);
        Seen('FF');
        Row.Validate("7", 5);
        Seen('7');
        Row.Validate("77", 5);
        Seen('77');
        Row.Validate("%", 5);
        Seen('%');
        Row.Validate("%%", 5);
        Seen('%%');

        Observer.Expect('B', '');
        Observer.Expect('BB', '<BB;>BB;');
        Observer.Expect('D', '');
        Observer.Expect('DD', '<DD;>DD;');
        Observer.Expect('I', '');
        Observer.Expect('II', '<II;>II;');
        Observer.Expect('X', '');
        Observer.Expect('XX', '<XX;>XX;');
        Observer.Expect('A', '');
        Observer.Expect('AA', '<AA;>AA;');
        Observer.Expect('M', '');
        Observer.Expect('MM', '<MM;>MM;');
        Observer.Expect('W', '');
        Observer.Expect('WW', '<WW;>WW;');
        Observer.Expect('O', '');
        Observer.Expect('OO', '<OO;>OO;');
        Observer.Expect('E', '');
        Observer.Expect('EE', '<EE;>EE;');
        Observer.Expect('G', '');
        Observer.Expect('GG', '<GG;>GG;');
        Observer.Expect('R', '');
        Observer.Expect('RR', '<RR;>RR;');
        Observer.Expect('U', '');
        Observer.Expect('UU', '<UU;>UU;');
        Observer.Expect('F', '');
        Observer.Expect('FF', '<FF;>FF;');
        Observer.Expect('7', '');
        Observer.Expect('77', '<77;>77;');
        Observer.Expect('%', '');
        Observer.Expect('%%', '<%%;>%%;');
        Observer.Verify();
    end;

    [Test]
    procedure OneCharacterFlowFields_RaiseNoEvents()
    // CLAIM: Validate of a one-character Sum, Count, Lookup or FlowFilter field raises no validate event, also where
    // Validate ends in the FlowField type error. The two-character Sum and FlowFilter fields raise both events.
    var
        Row: Record "VE OC Flow";
    begin
        SeedFlow();
        Row.Get('A');
        Row.Validate(S, 7);
        Observer.Observe('S', Log.Take() + Format(Row.S, 0, 9));
        Row.Get('A');
        Row.Validate(SS, 7);
        Observer.Observe('SS', Log.Take() + Format(Row.SS, 0, 9));
        Row.Get('A');
        asserterror Row.Validate(C, 7);
        Observer.Observe('C', Log.Take() + GetLastErrorText());
        Row.Get('A');
        asserterror Row.Validate(L, 7);
        Observer.Observe('L', Log.Take() + GetLastErrorText());
        Row.Get('A');
        asserterror Row.Validate(J, 7);
        Observer.Observe('J', Log.Take() + GetLastErrorText());
        Row.Get('A');
        Row.Validate(V, 20200101D);
        Seen('V');
        Row.Validate(VV, 20200101D);
        Seen('VV');

        Observer.Expect('S', '7');
        Observer.Expect('SS', '<SS;>SS;7');
        Observer.Expect('C', 'The type of the C FlowField in the VE OC Flow table must be Decimal.');
        Observer.Expect('L', 'The Calculation formula for the L FlowField in the VE OC Flow table must start with ''Sum(...''.');
        Observer.Expect('J', 'The type of the J FlowField in the VE OC Flow table must be Decimal.');
        Observer.Expect('V', '');
        Observer.Expect('VV', '<VV;>VV;');
        Observer.Verify();
    end;

    [Test]
    procedure PlatformValidation_OneCharacterRaisesNoEvents()
    // CLAIM: A page filter or a part link that fills the key fields P and PP of a new line, and an XmlPort import of the
    // fields H and HH with a TableRelation, raise the validate events of PP and HH only.
    var
        Head: Record "VE OC Head";
        Line: Record "VE OC Line";
        Rel: Record "VE OC Rel";
        Imp: Record "VE OC Imp";
        LineCard: TestPage "VE OC Line Card";
        HeadCard: TestPage "VE OC Head Card";
        Output: OutStream;
        Input: InStream;
    begin
        Line.DeleteAll();
        Head.DeleteAll();
        Rel.DeleteAll();
        Imp.DeleteAll();

        Log.Take();
        LineCard.OpenEdit();
        LineCard.Filter.SetFilter(P, 'F1');
        LineCard.Filter.SetFilter(PP, 'F2');
        LineCard.New();
        LineCard.Note.SetValue('x');
        Observer.Observe('page filter values', LineCard.P.Value() + '/' + LineCard.PP.Value());
        LineCard.Close();
        Seen('page filter events');

        Head.No := 'H1';
        Head.Insert();
        Log.Take();
        HeadCard.OpenEdit();
        HeadCard.GoToRecord(Head);
        HeadCard.Lines.New();
        HeadCard.Lines.Note.SetValue('x');
        Observer.Observe('part link values', HeadCard.Lines.P.Value() + '/' + HeadCard.Lines.PP.Value());
        HeadCard.Close();
        Seen('part link events');

        Rel."Code" := 'A';
        Rel.Insert();
        Imp.K := 'SRC';
        Imp.Data.CreateOutStream(Output);
        Output.WriteText('<Root><Imp><K>1</K><H>A</H><HH>A</HH></Imp></Root>');
        Imp.Insert();
        Imp.CalcFields(Data);
        Imp.Data.CreateInStream(Input);
        Log.Take();
        Xmlport.Import(Xmlport::"VE OC Imp Port", Input);
        Seen('XmlPort events');
        Imp.Get('1');
        Observer.Observe('XmlPort values', Imp.H + '/' + Imp.HH);

        Observer.Expect('page filter values', 'F1/F2');
        Observer.Expect('page filter events', '<PP;>PP;<PP;>PP;');
        Observer.Expect('part link values', 'H1/H1');
        Observer.Expect('part link events', '<PP;>PP;<PP;>PP;<PP;>PP;');
        Observer.Expect('XmlPort events', 'AAF H;AAF HH;<HH;>HH;');
        Observer.Expect('XmlPort values', 'A/A');
        Observer.Verify();
    end;

    [Test]
    procedure TwoCharacterFlowFields_RaiseEventsBeforeTheTypeError()
    // CLAIM: Validate of a two-character Count, Lookup or whole-number Sum FlowField raises both validate events and then
    // ends in the FlowField type error, code FlowFieldValidation.
    var
        Row: Record "VE OC Flow";
    begin
        SeedFlow();
        Row.Get('A');
        asserterror Row.Validate(CC, 7);
        ObserveError('CC');
        Row.Get('A');
        asserterror Row.Validate(LL, 7);
        ObserveError('LL');
        Row.Get('A');
        asserterror Row.Validate(JJ, 7);
        ObserveError('JJ');

        Observer.Expect('CC', '<CC;>CC;FlowFieldValidation:The type of the CC FlowField in the VE OC Flow table must be Decimal.');
        Observer.Expect('LL', '<LL;>LL;FlowFieldValidation:The Calculation formula for the LL FlowField in the VE OC Flow table must start with ''Sum(...''.');
        Observer.Expect('JJ', '<JJ;>JJ;FlowFieldValidation:The type of the JJ FlowField in the VE OC Flow table must be Decimal.');
        Observer.Verify();
    end;

    local procedure Seen(ObservedName: Text)
    begin
        Observer.Observe(ObservedName, Log.Take());
    end;

    local procedure ObserveError(ObservedName: Text)
    begin
        Observer.Observe(ObservedName, Log.Take() + GetLastErrorCode() + ':' + GetLastErrorText());
    end;

    local procedure SeedFlow()
    var
        Source: Record "VE OC Src";
        Row: Record "VE OC Flow";
    begin
        Source.DeleteAll();
        Row.DeleteAll();
        Source."Entry" := 1;
        Source.K := 'A';
        Source.Amt := 3;
        Source.Qty := 3;
        Source.Insert();
        Row.K := 'A';
        Row.Insert();
        Commit();
        Log.Take();
    end;
}
