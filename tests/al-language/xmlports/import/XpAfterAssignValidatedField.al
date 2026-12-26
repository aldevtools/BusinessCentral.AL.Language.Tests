// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/xmlport/devenv-onafterassignfield-xmlport-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), ALTFixtureCleanup (60019), Temp Blob (System Application); own tables 59451 and 59452, enum 59451,
//   codeunits 59451 to 59453, xmlports 59451 to 59483, test codeunits 59454 to 59456.
// local object: the fields' OnValidate triggers and TableRelations, the ports' properties and their OnAfterAssignField triggers are what is under test.
// Probe: al-runner issues 11634 and 11623. An Xml import into a field with an OnValidate trigger, a TableRelation or subscribers to its validate
//   events, from a field node with an OnAfterAssignField trigger. XpAfterAssignTableRelation.al has the reporter's shapes of one relation field and one row.
// Area, as a matrix (names: <port>_<field>_<case> in the Types codeunit, <port>_<case> in the Port codeunit, both in the Row codeunit,
//   which holds Break before the last field of a row and AutoUpdate of an existing row; E = fieldelement, A = fieldattribute):
//   Types ports: 14 field types with OnValidate, a field with subscribers only, one with both, one with neither, and five Code fields with a
//     TableRelation (with and without OnValidate, ValidateTableRelation = false, conditional, filtered) x a value, a blank value, the trigger sets
//     another value x stored and temporary table element x with and without the trigger.
//     A Time also as one space and as a self-closing element.
//   Port ports (Text and Integer field): FieldValidate absent, No, Yes x DefaultFieldsValidation true, false; UseTemporary; AutoReplace and AutoUpdate
//     with a new and an existing row; AutoSave = false; Direction, Encoding and FormatEvaluate set; a nested table element; an attribute before elements.
//   What the trigger does: reads, sets its own field, sets another field, clears, validates its own field, Error, Skip, Break, BreakUnbound, Quit.
//   What OnValidate does: logs, Error, sets its own field, sets another field.
//   Routes: Xmlport.Import as a statement, with the result used and with a record, and Import on a variable after SetSource.
// Each result is: outcome ## rows in the table (row 9 stands there before) ## trace. In the trace A. is OnAfterAssignField with the value it sees,
//   V. is OnValidate with Rec/xRec, S. a subscriber with Rec/xRec/CurrFieldNo, BI, AI, BM, AM the insert and modify triggers of the table element.
// Facts, the same in every cell: the value is assigned, OnAfterAssignField runs, then the field is validated with the value the trigger left (the
//   TableRelation, OnBeforeValidateEvent, OnValidate, OnAfterValidateEvent; xRec already holds that value). Skip, Break and BreakUnbound do not stop
//   that validation; Quit and Error do. The field is not validated with FieldValidate = No, without FieldValidate on a port with
//   DefaultFieldsValidation = false, and on a table element with UseTemporary = true. A blank attribute runs neither OnAfterAssignField nor the
//   validation; a blank element runs both. A Time
//   element without text is 00:00:00 (FormatEvaluate = Xml), one of a single space fails the schema check, an attribute of a space is blank.
// Not covered: a TableRelation to a field of a table extension and validate triggers of a table extension (an app cannot extend its own table);
//   Format = VariableText and FixedText.
// singleinstance-shared-on-purpose: every import starts with Log.Reset, and the trace is read by the test that wrote it.
// BC versions: 27, 28, 29 (values observed on local BC 28.5; the corpus CI run checks all three)


enum 59451 "XP AAV Enum"
{
    // local object: an Enum field whose OnValidate is logged.
    Extensible = false;
    value(0; Zero) { }
    value(1; One) { }
    value(2; Two) { }
}

table 59452 "XP AAV Rel"
{
    // local object: the related table of the fields with a TableRelation.
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Blocked; Boolean) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

table 59451 "XP AAV Row"
{
    // local object: the fields' OnValidate triggers are under test.
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { trigger OnValidate() begin Log.Add('V.Id ' + Format(Id)); end; }
        field(2; FTxt; Text[50]) { trigger OnValidate() begin Log.Add('V.FTxt ' + Format(FTxt, 0, 9) + '/' + Format(xRec.FTxt, 0, 9)); case Log.ModeOf('FTxt') of 20: Error('validate error'); 21: FTxt := 'own'; 22: FInt := 88; end; end; }
        field(3; FCod; Code[20]) { trigger OnValidate() begin Log.Add('V.FCod ' + Format(FCod, 0, 9) + '/' + Format(xRec.FCod, 0, 9)); end; }
        field(4; FInt; Integer) { trigger OnValidate() begin Log.Add('V.FInt ' + Format(FInt, 0, 9) + '/' + Format(xRec.FInt, 0, 9)); case Log.ModeOf('FInt') of 20: Error('validate error'); 21: FInt := 55; 22: FTxt := 'oth'; end; end; }
        field(5; FDec; Decimal) { trigger OnValidate() begin Log.Add('V.FDec ' + Format(FDec, 0, 9) + '/' + Format(xRec.FDec, 0, 9)); end; }
        field(6; FBoo; Boolean) { trigger OnValidate() begin Log.Add('V.FBoo ' + Format(FBoo, 0, 9) + '/' + Format(xRec.FBoo, 0, 9)); end; }
        field(7; FDat; Date) { trigger OnValidate() begin Log.Add('V.FDat ' + Format(FDat, 0, 9) + '/' + Format(xRec.FDat, 0, 9)); end; }
        field(8; FOpt; Option) { OptionMembers = Zero,One,Two; trigger OnValidate() begin Log.Add('V.FOpt ' + Format(FOpt, 0, 9) + '/' + Format(xRec.FOpt, 0, 9)); end; }
        field(9; FEnu; Enum "XP AAV Enum") { trigger OnValidate() begin Log.Add('V.FEnu ' + Format(FEnu, 0, 9) + '/' + Format(xRec.FEnu, 0, 9)); end; }
        field(10; FGui; Guid) { trigger OnValidate() begin Log.Add('V.FGui ' + Format(FGui, 0, 9) + '/' + Format(xRec.FGui, 0, 9)); end; }
        field(11; FBig; BigInteger) { trigger OnValidate() begin Log.Add('V.FBig ' + Format(FBig, 0, 9) + '/' + Format(xRec.FBig, 0, 9)); end; }
        field(12; FDtm; DateTime) { trigger OnValidate() begin Log.Add('V.FDtm ' + Format(FDtm, 0, 9) + '/' + Format(xRec.FDtm, 0, 9)); end; }
        field(13; FTim; Time) { trigger OnValidate() begin Log.Add('V.FTim ' + Format(FTim, 0, 9) + '/' + Format(xRec.FTim, 0, 9)); end; }
        field(14; FDur; Duration) { trigger OnValidate() begin Log.Add('V.FDur ' + Format(FDur, 0, 9) + '/' + Format(xRec.FDur, 0, 9)); end; }
        field(15; FDfo; DateFormula) { trigger OnValidate() begin Log.Add('V.FDfo ' + Format(FDfo, 0, 9) + '/' + Format(xRec.FDfo, 0, 9)); end; }
        field(16; FSub; Text[50]) {}
        field(17; FBth; Text[50]) { trigger OnValidate() begin Log.Add('V.FBth ' + Format(FBth, 0, 9) + '/' + Format(xRec.FBth, 0, 9)); end; }
        field(18; FPln; Text[50]) {}
        field(19; FRel; Code[20]) { TableRelation = "XP AAV Rel"; trigger OnValidate() begin Log.Add('V.FRel ' + Format(FRel, 0, 9) + '/' + Format(xRec.FRel, 0, 9)); end; }
        field(20; FRnv; Code[20]) { TableRelation = "XP AAV Rel";}
        field(21; FRnc; Code[20]) { TableRelation = "XP AAV Rel"; ValidateTableRelation = false; trigger OnValidate() begin Log.Add('V.FRnc ' + Format(FRnc, 0, 9) + '/' + Format(xRec.FRnc, 0, 9)); end; }
        field(22; FRco; Code[20]) { TableRelation = if (FOpt = const(One)) "XP AAV Rel"; trigger OnValidate() begin Log.Add('V.FRco ' + Format(FRco, 0, 9) + '/' + Format(xRec.FRco, 0, 9)); end; }
        field(23; FRwh; Code[20]) { TableRelation = "XP AAV Rel" where(Blocked = const(false)); trigger OnValidate() begin Log.Add('V.FRwh ' + Format(FRwh, 0, 9) + '/' + Format(xRec.FRwh, 0, 9)); end; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    var
        Log: Codeunit "XP AAV Log";

    trigger OnInsert()
    begin
        Log.Add('T.Insert ' + Format(Id));
    end;

    trigger OnModify()
    begin
        Log.Add('T.Modify ' + Format(Id));
    end;
}

codeunit 59451 "XP AAV Log"
{
    // local object: the trace of the triggers and what the trigger of one field does (used by this file only).
    SingleInstance = true;

    var
        Trace: Text;
        TheMode: Integer;
        TheField: Text;
        TheDoc: Text;
        ThePort: Integer;
        TheRoute: Integer;

    procedure Reset(Port: Integer; Doc: Text; NewMode: Integer; FieldName: Text; Route: Integer)
    begin
        Trace := '';
        ThePort := Port;
        TheDoc := Doc;
        TheMode := NewMode;
        TheField := FieldName;
        TheRoute := Route;
    end;

    procedure Add(Line: Text)
    begin
        Trace += Line + ', ';
    end;

    procedure ModeOf(FieldName: Text): Integer
    begin
        if FieldName = TheField then
            exit(TheMode);
    end;

    procedure Get(): Text
    begin
        exit(Trace);
    end;

    procedure Doc(): Text
    begin
        exit(TheDoc);
    end;

    procedure Port(): Integer
    begin
        exit(ThePort);
    end;

    procedure Route(): Integer
    begin
        exit(TheRoute);
    end;
}

codeunit 59452 "XP AAV Subscriber"
{
    // local object: subscribers to the validate events of two fields.
    [EventSubscriber(ObjectType::Table, Database::"XP AAV Row", 'OnBeforeValidateEvent', 'FSub', false, false)]
    local procedure BeforeSub(var Rec: Record "XP AAV Row"; var xRec: Record "XP AAV Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XP AAV Log";
    begin
        Log.Add('S.Before ' + Rec.FSub + '/' + xRec.FSub + '/' + Format(CurrFieldNo));
    end;

    [EventSubscriber(ObjectType::Table, Database::"XP AAV Row", 'OnAfterValidateEvent', 'FSub', false, false)]
    local procedure AfterSub(var Rec: Record "XP AAV Row"; var xRec: Record "XP AAV Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XP AAV Log";
    begin
        Log.Add('S.After ' + Rec.FSub + '/' + xRec.FSub + '/' + Format(CurrFieldNo));
    end;

    [EventSubscriber(ObjectType::Table, Database::"XP AAV Row", 'OnBeforeValidateEvent', 'FBth', false, false)]
    local procedure BeforeBth(var Rec: Record "XP AAV Row"; var xRec: Record "XP AAV Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XP AAV Log";
    begin
        Log.Add('S.Before ' + Rec.FBth + '/' + xRec.FBth + '/' + Format(CurrFieldNo));
    end;

    [EventSubscriber(ObjectType::Table, Database::"XP AAV Row", 'OnAfterValidateEvent', 'FBth', false, false)]
    local procedure AfterBth(var Rec: Record "XP AAV Row"; var xRec: Record "XP AAV Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XP AAV Log";
    begin
        Log.Add('S.After ' + Rec.FBth + '/' + xRec.FBth + '/' + Format(CurrFieldNo));
    end;
}

codeunit 59453 "XP AAV Runner"
{
    // local object: one import per Codeunit.Run, so a failed import is rolled back.
    trigger OnRun()
    var
        Row: Record "XP AAV Row";
        Small: XmlPort "XP AAV E";
        Log: Codeunit "XP AAV Log";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Log.Doc());
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        case Log.Route() of
            0:
                Xmlport.Import(Log.Port(), InS);
            1:
                begin
                    Small.SetSource(InS);
                    Small.Import();
                end;
            2:
                if not Xmlport.Import(Log.Port(), InS) then
                    Log.Add('returned false');
            3:
                Xmlport.Import(Log.Port(), InS, Row);
        end;
    end;
}

xmlport 59451 "XP AAV E Types"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                fieldelement(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        if Log.ModeOf('FTxt') = 1 then
                            Row.FTxt := 'n2';
                    end;
                }
                fieldelement(FCod; Row.FCod)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FCod ' + Format(Row.FCod, 0, 9));
                        if Log.ModeOf('FCod') = 1 then
                            Row.FCod := 'C2';
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        if Log.ModeOf('FInt') = 1 then
                            Row.FInt := 2;
                    end;
                }
                fieldelement(FDec; Row.FDec)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FDec ' + Format(Row.FDec, 0, 9));
                        if Log.ModeOf('FDec') = 1 then
                            Row.FDec := 2.5;
                    end;
                }
                fieldelement(FBoo; Row.FBoo)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FBoo ' + Format(Row.FBoo, 0, 9));
                        if Log.ModeOf('FBoo') = 1 then
                            Row.FBoo := false;
                    end;
                }
                fieldelement(FDat; Row.FDat)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FDat ' + Format(Row.FDat, 0, 9));
                        if Log.ModeOf('FDat') = 1 then
                            Row.FDat := 20240506D;
                    end;
                }
                fieldelement(FOpt; Row.FOpt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FOpt ' + Format(Row.FOpt, 0, 9));
                        if Log.ModeOf('FOpt') = 1 then
                            Row.FOpt := Row.FOpt::Two;
                    end;
                }
                fieldelement(FEnu; Row.FEnu)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FEnu ' + Format(Row.FEnu, 0, 9));
                        if Log.ModeOf('FEnu') = 1 then
                            Row.FEnu := Enum::"XP AAV Enum"::Two;
                    end;
                }
                fieldelement(FGui; Row.FGui)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FGui ' + Format(Row.FGui, 0, 9));
                        if Log.ModeOf('FGui') = 1 then
                            Row.FGui := '{99999999-2222-3333-4444-555555555555}';
                    end;
                }
                fieldelement(FBig; Row.FBig)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FBig ' + Format(Row.FBig, 0, 9));
                        if Log.ModeOf('FBig') = 1 then
                            Row.FBig := 6000000000L;
                    end;
                }
                fieldelement(FDtm; Row.FDtm)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FDtm ' + Format(Row.FDtm, 0, 9));
                        if Log.ModeOf('FDtm') = 1 then
                            Row.FDtm := CreateDateTime(20240506D, 010203T);
                    end;
                }
                fieldelement(FTim; Row.FTim)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTim ' + Format(Row.FTim, 0, 9));
                        if Log.ModeOf('FTim') = 1 then
                            Row.FTim := 010203T;
                    end;
                }
                fieldelement(FDur; Row.FDur)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FDur ' + Format(Row.FDur, 0, 9));
                        if Log.ModeOf('FDur') = 1 then
                            Row.FDur := 2000;
                    end;
                }
                fieldelement(FDfo; Row.FDfo)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FDfo ' + Format(Row.FDfo, 0, 9));
                        if Log.ModeOf('FDfo') = 1 then
                            Evaluate(Row.FDfo, '<2D>');
                    end;
                }
                fieldelement(FSub; Row.FSub)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FSub ' + Format(Row.FSub, 0, 9));
                        if Log.ModeOf('FSub') = 1 then
                            Row.FSub := 'n2';
                    end;
                }
                fieldelement(FBth; Row.FBth)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FBth ' + Format(Row.FBth, 0, 9));
                        if Log.ModeOf('FBth') = 1 then
                            Row.FBth := 'n2';
                    end;
                }
                fieldelement(FPln; Row.FPln)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FPln ' + Format(Row.FPln, 0, 9));
                        if Log.ModeOf('FPln') = 1 then
                            Row.FPln := 'n2';
                    end;
                }
                fieldelement(FRel; Row.FRel)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FRel ' + Format(Row.FRel, 0, 9));
                        case Log.ModeOf('FRel') of
                            1:
                                Row.FRel := 'P2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FRel, 'P2');
                            7:
                                Clear(Row.FRel);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                            11:
                                Row.FRel := 'MISS';
                        end;
                    end;
                }
                fieldelement(FRnv; Row.FRnv)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FRnv ' + Format(Row.FRnv, 0, 9));
                        if Log.ModeOf('FRnv') = 1 then
                            Row.FRnv := 'P2';
                        if Log.ModeOf('FRnv') = 11 then
                            Row.FRnv := 'MISS';
                    end;
                }
                fieldelement(FRnc; Row.FRnc)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FRnc ' + Format(Row.FRnc, 0, 9));
                        if Log.ModeOf('FRnc') = 1 then
                            Row.FRnc := 'P2';
                        if Log.ModeOf('FRnc') = 11 then
                            Row.FRnc := 'MISS';
                    end;
                }
                fieldelement(FRco; Row.FRco)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FRco ' + Format(Row.FRco, 0, 9));
                        if Log.ModeOf('FRco') = 1 then
                            Row.FRco := 'P2';
                        if Log.ModeOf('FRco') = 11 then
                            Row.FRco := 'MISS';
                    end;
                }
                fieldelement(FRwh; Row.FRwh)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FRwh ' + Format(Row.FRwh, 0, 9));
                        if Log.ModeOf('FRwh') = 1 then
                            Row.FRwh := 'P2';
                        if Log.ModeOf('FRwh') = 11 then
                            Row.FRwh := 'MISS';
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59452 "XP AAV A Types"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                fieldattribute(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        if Log.ModeOf('FTxt') = 1 then
                            Row.FTxt := 'n2';
                    end;
                }
                fieldattribute(FCod; Row.FCod)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FCod ' + Format(Row.FCod, 0, 9));
                        if Log.ModeOf('FCod') = 1 then
                            Row.FCod := 'C2';
                    end;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        if Log.ModeOf('FInt') = 1 then
                            Row.FInt := 2;
                    end;
                }
                fieldattribute(FDec; Row.FDec)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FDec ' + Format(Row.FDec, 0, 9));
                        if Log.ModeOf('FDec') = 1 then
                            Row.FDec := 2.5;
                    end;
                }
                fieldattribute(FBoo; Row.FBoo)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FBoo ' + Format(Row.FBoo, 0, 9));
                        if Log.ModeOf('FBoo') = 1 then
                            Row.FBoo := false;
                    end;
                }
                fieldattribute(FDat; Row.FDat)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FDat ' + Format(Row.FDat, 0, 9));
                        if Log.ModeOf('FDat') = 1 then
                            Row.FDat := 20240506D;
                    end;
                }
                fieldattribute(FOpt; Row.FOpt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FOpt ' + Format(Row.FOpt, 0, 9));
                        if Log.ModeOf('FOpt') = 1 then
                            Row.FOpt := Row.FOpt::Two;
                    end;
                }
                fieldattribute(FEnu; Row.FEnu)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FEnu ' + Format(Row.FEnu, 0, 9));
                        if Log.ModeOf('FEnu') = 1 then
                            Row.FEnu := Enum::"XP AAV Enum"::Two;
                    end;
                }
                fieldattribute(FGui; Row.FGui)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FGui ' + Format(Row.FGui, 0, 9));
                        if Log.ModeOf('FGui') = 1 then
                            Row.FGui := '{99999999-2222-3333-4444-555555555555}';
                    end;
                }
                fieldattribute(FBig; Row.FBig)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FBig ' + Format(Row.FBig, 0, 9));
                        if Log.ModeOf('FBig') = 1 then
                            Row.FBig := 6000000000L;
                    end;
                }
                fieldattribute(FDtm; Row.FDtm)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FDtm ' + Format(Row.FDtm, 0, 9));
                        if Log.ModeOf('FDtm') = 1 then
                            Row.FDtm := CreateDateTime(20240506D, 010203T);
                    end;
                }
                fieldattribute(FTim; Row.FTim)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTim ' + Format(Row.FTim, 0, 9));
                        if Log.ModeOf('FTim') = 1 then
                            Row.FTim := 010203T;
                    end;
                }
                fieldattribute(FDur; Row.FDur)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FDur ' + Format(Row.FDur, 0, 9));
                        if Log.ModeOf('FDur') = 1 then
                            Row.FDur := 2000;
                    end;
                }
                fieldattribute(FDfo; Row.FDfo)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FDfo ' + Format(Row.FDfo, 0, 9));
                        if Log.ModeOf('FDfo') = 1 then
                            Evaluate(Row.FDfo, '<2D>');
                    end;
                }
                fieldattribute(FSub; Row.FSub)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FSub ' + Format(Row.FSub, 0, 9));
                        if Log.ModeOf('FSub') = 1 then
                            Row.FSub := 'n2';
                    end;
                }
                fieldattribute(FBth; Row.FBth)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FBth ' + Format(Row.FBth, 0, 9));
                        if Log.ModeOf('FBth') = 1 then
                            Row.FBth := 'n2';
                    end;
                }
                fieldattribute(FPln; Row.FPln)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FPln ' + Format(Row.FPln, 0, 9));
                        if Log.ModeOf('FPln') = 1 then
                            Row.FPln := 'n2';
                    end;
                }
                fieldattribute(FRel; Row.FRel)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FRel ' + Format(Row.FRel, 0, 9));
                        case Log.ModeOf('FRel') of
                            1:
                                Row.FRel := 'P2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FRel, 'P2');
                            7:
                                Clear(Row.FRel);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                            11:
                                Row.FRel := 'MISS';
                        end;
                    end;
                }
                fieldattribute(FRnv; Row.FRnv)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FRnv ' + Format(Row.FRnv, 0, 9));
                        if Log.ModeOf('FRnv') = 1 then
                            Row.FRnv := 'P2';
                        if Log.ModeOf('FRnv') = 11 then
                            Row.FRnv := 'MISS';
                    end;
                }
                fieldattribute(FRnc; Row.FRnc)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FRnc ' + Format(Row.FRnc, 0, 9));
                        if Log.ModeOf('FRnc') = 1 then
                            Row.FRnc := 'P2';
                        if Log.ModeOf('FRnc') = 11 then
                            Row.FRnc := 'MISS';
                    end;
                }
                fieldattribute(FRco; Row.FRco)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FRco ' + Format(Row.FRco, 0, 9));
                        if Log.ModeOf('FRco') = 1 then
                            Row.FRco := 'P2';
                        if Log.ModeOf('FRco') = 11 then
                            Row.FRco := 'MISS';
                    end;
                }
                fieldattribute(FRwh; Row.FRwh)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FRwh ' + Format(Row.FRwh, 0, 9));
                        if Log.ModeOf('FRwh') = 1 then
                            Row.FRwh := 'P2';
                        if Log.ModeOf('FRwh') = 11 then
                            Row.FRwh := 'MISS';
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59453 "XP AAV A Types Plain"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                fieldattribute(Id; Row.Id)
                {
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FCod; Row.FCod)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FDec; Row.FDec)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FBoo; Row.FBoo)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FDat; Row.FDat)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FOpt; Row.FOpt)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FEnu; Row.FEnu)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FGui; Row.FGui)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FBig; Row.FBig)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FDtm; Row.FDtm)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FTim; Row.FTim)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FDur; Row.FDur)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FDfo; Row.FDfo)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FSub; Row.FSub)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FBth; Row.FBth)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FPln; Row.FPln)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FRel; Row.FRel)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FRnv; Row.FRnv)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FRnc; Row.FRnc)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FRco; Row.FRco)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FRwh; Row.FRwh)
                {
                    Occurrence = Optional;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59454 "XP AAV E Types Temp"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                UseTemporary = true;
                fieldelement(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        if Log.ModeOf('FTxt') = 1 then
                            Row.FTxt := 'n2';
                    end;
                }
                fieldelement(FCod; Row.FCod)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FCod ' + Format(Row.FCod, 0, 9));
                        if Log.ModeOf('FCod') = 1 then
                            Row.FCod := 'C2';
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        if Log.ModeOf('FInt') = 1 then
                            Row.FInt := 2;
                    end;
                }
                fieldelement(FDec; Row.FDec)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FDec ' + Format(Row.FDec, 0, 9));
                        if Log.ModeOf('FDec') = 1 then
                            Row.FDec := 2.5;
                    end;
                }
                fieldelement(FBoo; Row.FBoo)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FBoo ' + Format(Row.FBoo, 0, 9));
                        if Log.ModeOf('FBoo') = 1 then
                            Row.FBoo := false;
                    end;
                }
                fieldelement(FDat; Row.FDat)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FDat ' + Format(Row.FDat, 0, 9));
                        if Log.ModeOf('FDat') = 1 then
                            Row.FDat := 20240506D;
                    end;
                }
                fieldelement(FOpt; Row.FOpt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FOpt ' + Format(Row.FOpt, 0, 9));
                        if Log.ModeOf('FOpt') = 1 then
                            Row.FOpt := Row.FOpt::Two;
                    end;
                }
                fieldelement(FEnu; Row.FEnu)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FEnu ' + Format(Row.FEnu, 0, 9));
                        if Log.ModeOf('FEnu') = 1 then
                            Row.FEnu := Enum::"XP AAV Enum"::Two;
                    end;
                }
                fieldelement(FGui; Row.FGui)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FGui ' + Format(Row.FGui, 0, 9));
                        if Log.ModeOf('FGui') = 1 then
                            Row.FGui := '{99999999-2222-3333-4444-555555555555}';
                    end;
                }
                fieldelement(FBig; Row.FBig)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FBig ' + Format(Row.FBig, 0, 9));
                        if Log.ModeOf('FBig') = 1 then
                            Row.FBig := 6000000000L;
                    end;
                }
                fieldelement(FDtm; Row.FDtm)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FDtm ' + Format(Row.FDtm, 0, 9));
                        if Log.ModeOf('FDtm') = 1 then
                            Row.FDtm := CreateDateTime(20240506D, 010203T);
                    end;
                }
                fieldelement(FTim; Row.FTim)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTim ' + Format(Row.FTim, 0, 9));
                        if Log.ModeOf('FTim') = 1 then
                            Row.FTim := 010203T;
                    end;
                }
                fieldelement(FDur; Row.FDur)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FDur ' + Format(Row.FDur, 0, 9));
                        if Log.ModeOf('FDur') = 1 then
                            Row.FDur := 2000;
                    end;
                }
                fieldelement(FDfo; Row.FDfo)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FDfo ' + Format(Row.FDfo, 0, 9));
                        if Log.ModeOf('FDfo') = 1 then
                            Evaluate(Row.FDfo, '<2D>');
                    end;
                }
                fieldelement(FSub; Row.FSub)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FSub ' + Format(Row.FSub, 0, 9));
                        if Log.ModeOf('FSub') = 1 then
                            Row.FSub := 'n2';
                    end;
                }
                fieldelement(FBth; Row.FBth)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FBth ' + Format(Row.FBth, 0, 9));
                        if Log.ModeOf('FBth') = 1 then
                            Row.FBth := 'n2';
                    end;
                }
                fieldelement(FPln; Row.FPln)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FPln ' + Format(Row.FPln, 0, 9));
                        if Log.ModeOf('FPln') = 1 then
                            Row.FPln := 'n2';
                    end;
                }
                fieldelement(FRel; Row.FRel)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FRel ' + Format(Row.FRel, 0, 9));
                        case Log.ModeOf('FRel') of
                            1:
                                Row.FRel := 'P2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FRel, 'P2');
                            7:
                                Clear(Row.FRel);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                            11:
                                Row.FRel := 'MISS';
                        end;
                    end;
                }
                fieldelement(FRnv; Row.FRnv)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FRnv ' + Format(Row.FRnv, 0, 9));
                        if Log.ModeOf('FRnv') = 1 then
                            Row.FRnv := 'P2';
                        if Log.ModeOf('FRnv') = 11 then
                            Row.FRnv := 'MISS';
                    end;
                }
                fieldelement(FRnc; Row.FRnc)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FRnc ' + Format(Row.FRnc, 0, 9));
                        if Log.ModeOf('FRnc') = 1 then
                            Row.FRnc := 'P2';
                        if Log.ModeOf('FRnc') = 11 then
                            Row.FRnc := 'MISS';
                    end;
                }
                fieldelement(FRco; Row.FRco)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FRco ' + Format(Row.FRco, 0, 9));
                        if Log.ModeOf('FRco') = 1 then
                            Row.FRco := 'P2';
                        if Log.ModeOf('FRco') = 11 then
                            Row.FRco := 'MISS';
                    end;
                }
                fieldelement(FRwh; Row.FRwh)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FRwh ' + Format(Row.FRwh, 0, 9));
                        if Log.ModeOf('FRwh') = 1 then
                            Row.FRwh := 'P2';
                        if Log.ModeOf('FRwh') = 11 then
                            Row.FRwh := 'MISS';
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59455 "XP AAV A Types Temp"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                UseTemporary = true;
                fieldattribute(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        if Log.ModeOf('FTxt') = 1 then
                            Row.FTxt := 'n2';
                    end;
                }
                fieldattribute(FCod; Row.FCod)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FCod ' + Format(Row.FCod, 0, 9));
                        if Log.ModeOf('FCod') = 1 then
                            Row.FCod := 'C2';
                    end;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        if Log.ModeOf('FInt') = 1 then
                            Row.FInt := 2;
                    end;
                }
                fieldattribute(FDec; Row.FDec)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FDec ' + Format(Row.FDec, 0, 9));
                        if Log.ModeOf('FDec') = 1 then
                            Row.FDec := 2.5;
                    end;
                }
                fieldattribute(FBoo; Row.FBoo)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FBoo ' + Format(Row.FBoo, 0, 9));
                        if Log.ModeOf('FBoo') = 1 then
                            Row.FBoo := false;
                    end;
                }
                fieldattribute(FDat; Row.FDat)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FDat ' + Format(Row.FDat, 0, 9));
                        if Log.ModeOf('FDat') = 1 then
                            Row.FDat := 20240506D;
                    end;
                }
                fieldattribute(FOpt; Row.FOpt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FOpt ' + Format(Row.FOpt, 0, 9));
                        if Log.ModeOf('FOpt') = 1 then
                            Row.FOpt := Row.FOpt::Two;
                    end;
                }
                fieldattribute(FEnu; Row.FEnu)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FEnu ' + Format(Row.FEnu, 0, 9));
                        if Log.ModeOf('FEnu') = 1 then
                            Row.FEnu := Enum::"XP AAV Enum"::Two;
                    end;
                }
                fieldattribute(FGui; Row.FGui)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FGui ' + Format(Row.FGui, 0, 9));
                        if Log.ModeOf('FGui') = 1 then
                            Row.FGui := '{99999999-2222-3333-4444-555555555555}';
                    end;
                }
                fieldattribute(FBig; Row.FBig)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FBig ' + Format(Row.FBig, 0, 9));
                        if Log.ModeOf('FBig') = 1 then
                            Row.FBig := 6000000000L;
                    end;
                }
                fieldattribute(FDtm; Row.FDtm)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FDtm ' + Format(Row.FDtm, 0, 9));
                        if Log.ModeOf('FDtm') = 1 then
                            Row.FDtm := CreateDateTime(20240506D, 010203T);
                    end;
                }
                fieldattribute(FTim; Row.FTim)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTim ' + Format(Row.FTim, 0, 9));
                        if Log.ModeOf('FTim') = 1 then
                            Row.FTim := 010203T;
                    end;
                }
                fieldattribute(FDur; Row.FDur)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FDur ' + Format(Row.FDur, 0, 9));
                        if Log.ModeOf('FDur') = 1 then
                            Row.FDur := 2000;
                    end;
                }
                fieldattribute(FDfo; Row.FDfo)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FDfo ' + Format(Row.FDfo, 0, 9));
                        if Log.ModeOf('FDfo') = 1 then
                            Evaluate(Row.FDfo, '<2D>');
                    end;
                }
                fieldattribute(FSub; Row.FSub)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FSub ' + Format(Row.FSub, 0, 9));
                        if Log.ModeOf('FSub') = 1 then
                            Row.FSub := 'n2';
                    end;
                }
                fieldattribute(FBth; Row.FBth)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FBth ' + Format(Row.FBth, 0, 9));
                        if Log.ModeOf('FBth') = 1 then
                            Row.FBth := 'n2';
                    end;
                }
                fieldattribute(FPln; Row.FPln)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FPln ' + Format(Row.FPln, 0, 9));
                        if Log.ModeOf('FPln') = 1 then
                            Row.FPln := 'n2';
                    end;
                }
                fieldattribute(FRel; Row.FRel)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FRel ' + Format(Row.FRel, 0, 9));
                        case Log.ModeOf('FRel') of
                            1:
                                Row.FRel := 'P2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FRel, 'P2');
                            7:
                                Clear(Row.FRel);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                            11:
                                Row.FRel := 'MISS';
                        end;
                    end;
                }
                fieldattribute(FRnv; Row.FRnv)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FRnv ' + Format(Row.FRnv, 0, 9));
                        if Log.ModeOf('FRnv') = 1 then
                            Row.FRnv := 'P2';
                        if Log.ModeOf('FRnv') = 11 then
                            Row.FRnv := 'MISS';
                    end;
                }
                fieldattribute(FRnc; Row.FRnc)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FRnc ' + Format(Row.FRnc, 0, 9));
                        if Log.ModeOf('FRnc') = 1 then
                            Row.FRnc := 'P2';
                        if Log.ModeOf('FRnc') = 11 then
                            Row.FRnc := 'MISS';
                    end;
                }
                fieldattribute(FRco; Row.FRco)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FRco ' + Format(Row.FRco, 0, 9));
                        if Log.ModeOf('FRco') = 1 then
                            Row.FRco := 'P2';
                        if Log.ModeOf('FRco') = 11 then
                            Row.FRco := 'MISS';
                    end;
                }
                fieldattribute(FRwh; Row.FRwh)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FRwh ' + Format(Row.FRwh, 0, 9));
                        if Log.ModeOf('FRwh') = 1 then
                            Row.FRwh := 'P2';
                        if Log.ModeOf('FRwh') = 11 then
                            Row.FRwh := 'MISS';
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59456 "XP AAV E Types Plain Temp"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                UseTemporary = true;
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FCod; Row.FCod)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FInt; Row.FInt)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FDec; Row.FDec)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FBoo; Row.FBoo)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FDat; Row.FDat)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FOpt; Row.FOpt)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FEnu; Row.FEnu)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FGui; Row.FGui)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FBig; Row.FBig)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FDtm; Row.FDtm)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FTim; Row.FTim)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FDur; Row.FDur)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FDfo; Row.FDfo)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FSub; Row.FSub)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FBth; Row.FBth)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FPln; Row.FPln)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FRel; Row.FRel)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FRnv; Row.FRnv)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FRnc; Row.FRnc)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FRco; Row.FRco)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FRwh; Row.FRwh)
                {
                    MinOccurs = Zero;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59457 "XP AAV A Types Plain Temp"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                UseTemporary = true;
                fieldattribute(Id; Row.Id)
                {
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FCod; Row.FCod)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FDec; Row.FDec)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FBoo; Row.FBoo)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FDat; Row.FDat)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FOpt; Row.FOpt)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FEnu; Row.FEnu)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FGui; Row.FGui)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FBig; Row.FBig)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FDtm; Row.FDtm)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FTim; Row.FTim)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FDur; Row.FDur)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FDfo; Row.FDfo)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FSub; Row.FSub)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FBth; Row.FBth)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FPln; Row.FPln)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FRel; Row.FRel)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FRnv; Row.FRnv)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FRnc; Row.FRnc)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FRco; Row.FRco)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FRwh; Row.FRwh)
                {
                    Occurrence = Optional;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59458 "XP AAV E"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                fieldelement(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59459 "XP AAV E No"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                fieldelement(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    FieldValidate = No;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    FieldValidate = No;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59460 "XP AAV E Yes"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                fieldelement(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    FieldValidate = Yes;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    FieldValidate = Yes;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59461 "XP AAV E Dfv"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    DefaultFieldsValidation = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                fieldelement(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59462 "XP AAV E Dfv Yes"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    DefaultFieldsValidation = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                fieldelement(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    FieldValidate = Yes;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    FieldValidate = Yes;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59463 "XP AAV E Dfv No"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    DefaultFieldsValidation = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                fieldelement(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    FieldValidate = No;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    FieldValidate = No;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59464 "XP AAV E Temp"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                UseTemporary = true;
                fieldelement(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59465 "XP AAV E Temp Yes"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                UseTemporary = true;
                fieldelement(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    FieldValidate = Yes;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    FieldValidate = Yes;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59466 "XP AAV E Replace"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                AutoReplace = true;
                fieldelement(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59467 "XP AAV E Update"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                AutoUpdate = true;
                fieldelement(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59468 "XP AAV E NoSave"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                AutoSave = false;
                fieldelement(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59469 "XP AAV A"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                fieldattribute(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59470 "XP AAV A No"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                fieldattribute(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    FieldValidate = No;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    FieldValidate = No;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59471 "XP AAV A Yes"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                fieldattribute(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    FieldValidate = Yes;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    FieldValidate = Yes;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59472 "XP AAV A Dfv"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    DefaultFieldsValidation = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                fieldattribute(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59473 "XP AAV A Dfv Yes"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    DefaultFieldsValidation = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                fieldattribute(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    FieldValidate = Yes;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    FieldValidate = Yes;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59474 "XP AAV A Dfv No"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    DefaultFieldsValidation = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                fieldattribute(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    FieldValidate = No;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    FieldValidate = No;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59475 "XP AAV A Temp"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                UseTemporary = true;
                fieldattribute(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59476 "XP AAV A Temp Yes"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                UseTemporary = true;
                fieldattribute(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    FieldValidate = Yes;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    FieldValidate = Yes;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59477 "XP AAV A Replace"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                AutoReplace = true;
                fieldattribute(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59478 "XP AAV A Update"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                AutoUpdate = true;
                fieldattribute(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59479 "XP AAV A NoSave"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                AutoSave = false;
                fieldattribute(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59480 "XP AAV E Import"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    Direction = Import;
    Encoding = UTF8;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                fieldelement(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59481 "XP AAV E Kid"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                fieldelement(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }


                tableelement(Kid; "XP AAV Row")
                {
                    fieldelement(Id; Kid.Id) { }
                    fieldelement(FTxt; Kid.FTxt)
                    {
                        trigger OnAfterAssignField()
                        begin
                            Log.Add('A.FTxt ' + Format(Kid.FTxt, 0, 9));
                            case Log.ModeOf('FTxt') of
                                1:
                                    Kid.FTxt := 'n2';
                                2:
                                    Kid.FInt := 77;
                                3:
                                    Error('trigger error');
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                6:
                                    Kid.Validate(FTxt, 'n2');
                                7:
                                    Clear(Kid.FTxt);
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59482 "XP AAV Mixed"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                fieldattribute(FTxt; Row.FTxt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FTxt, 'n2');
                            7:
                                Clear(Row.FTxt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(Id; Row.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.Id ' + Format(Row.Id, 0, 9));
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            6:
                                Row.Validate(FInt, 2);
                            7:
                                Clear(Row.FInt);
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

xmlport 59483 "XP AAV E Types Plain"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AAV Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FCod; Row.FCod)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FInt; Row.FInt)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FDec; Row.FDec)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FBoo; Row.FBoo)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FDat; Row.FDat)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FOpt; Row.FOpt)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FEnu; Row.FEnu)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FGui; Row.FGui)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FBig; Row.FBig)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FDtm; Row.FDtm)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FTim; Row.FTim)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FDur; Row.FDur)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FDfo; Row.FDfo)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FSub; Row.FSub)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FBth; Row.FBth)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FPln; Row.FPln)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FRel; Row.FRel)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FRnv; Row.FRnv)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FRnc; Row.FRnc)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FRco; Row.FRco)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FRwh; Row.FRwh)
                {
                    MinOccurs = Zero;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI');
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt));
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM');
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AAV Log";
}

codeunit 59454 "XP AAV Types Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        FixtureCleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    var
        Row: Record "XP AAV Row";
        Rel: Record "XP AAV Rel";
    begin
        FixtureCleanup.Initialize();
        Rel.DeleteAll();
        Rel.Code := 'P1';
        Rel.Insert();
        Rel.Code := 'P2';
        Rel.Insert();
        Rel.Code := 'B1';
        Rel.Blocked := true;
        Rel.Insert();
        Row.DeleteAll();
        Row.Id := 9;
        Row.FTxt := 's';
        Row.FInt := 9;
        Row.Insert();
        Commit();
    end;

    local procedure Rows() Result: Text
    var
        Row: Record "XP AAV Row";
        RecRef: RecordRef;
        i: Integer;
    begin
        if Row.FindSet() then
            repeat
                RecRef.GetTable(Row);
                Result += Format(Row.Id);
                for i := 2 to 23 do
                    if not (Format(RecRef.Field(i).Value, 0, 9) in ['', '0', 'false', 'P0DT0H0M0.0S', '{00000000-0000-0000-0000-000000000000}']) then
                        Result += ' ' + RecRef.Field(i).Name + '=' + Format(RecRef.Field(i).Value, 0, 9);
                Result += '; ';
            until Row.Next() = 0;
    end;

    // One import: outcome ## committed rows ## trace. Row 9 stands in the table before every import.
    local procedure Import(Port: Integer; Doc: Text; Mode: Integer; FieldName: Text; Route: Integer): Text
    var
        Log: Codeunit "XP AAV Log";
        Outcome: Text;
    begin
        Log.Reset(Port, Doc, Mode, FieldName, Route);
        ClearLastError();
        if Codeunit.Run(Codeunit::"XP AAV Runner") then
            Outcome := 'ok'
        else
            Outcome := 'error ' + GetLastErrorText() + '|' + GetLastErrorCode();
        exit(Outcome + ' ## ' + Rows() + '## ' + Log.Get());
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FTxt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FTxt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FTxt></FTxt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt , V.FTxt /, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FTxt_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, BI 1:n2:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FCod_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FCod>c1</FCod></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FCod=C1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FCod C1, V.FCod C1/C1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FCod_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FCod></FCod></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FCod , V.FCod /, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FCod_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FCod>c1</FCod></Row></Root>', 1, 'FCod', 0));
        Observer.Expect('import', 'ok ## 1 FCod=C2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FCod C1, V.FCod C2/C2, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FInt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FInt 1, V.FInt 1/1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FInt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FInt></FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FInt 0, V.FInt 0/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FInt_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FInt>1</FInt></Row></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FInt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FInt 1, V.FInt 2/2, BI 1::2, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FDec_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FDec>1.5</FDec></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FDec=1.5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDec 1.5, V.FDec 1.5/1.5, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FDec_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FDec></FDec></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDec 0, V.FDec 0/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FDec_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FDec>1.5</FDec></Row></Root>', 1, 'FDec', 0));
        Observer.Expect('import', 'ok ## 1 FDec=2.5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDec 1.5, V.FDec 2.5/2.5, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FBoo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FBoo>true</FBoo></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FBoo=true; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FBoo true, V.FBoo true/true, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FBoo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FBoo></FBoo></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FBoo false, V.FBoo false/false, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FBoo_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FBoo>true</FBoo></Row></Root>', 1, 'FBoo', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FBoo true, V.FBoo false/false, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FDat_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FDat>2024-02-03</FDat></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FDat=2024-02-03; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDat 2024-02-03, V.FDat 2024-02-03/2024-02-03, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FDat_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FDat></FDat></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDat , V.FDat /, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FDat_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FDat>2024-02-03</FDat></Row></Root>', 1, 'FDat', 0));
        Observer.Expect('import', 'ok ## 1 FDat=2024-05-06; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDat 2024-02-03, V.FDat 2024-05-06/2024-05-06, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FOpt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FOpt>1</FOpt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FOpt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FOpt 1, V.FOpt 1/1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FOpt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FOpt></FOpt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FOpt 0, V.FOpt 0/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FOpt_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FOpt>1</FOpt></Row></Root>', 1, 'FOpt', 0));
        Observer.Expect('import', 'ok ## 1 FOpt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FOpt 1, V.FOpt 2/2, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FEnu_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FEnu>1</FEnu></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FEnu=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FEnu 1, V.FEnu 1/1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FEnu_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FEnu></FEnu></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FEnu 0, V.FEnu 0/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FEnu_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FEnu>1</FEnu></Row></Root>', 1, 'FEnu', 0));
        Observer.Expect('import', 'ok ## 1 FEnu=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FEnu 1, V.FEnu 2/2, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FGui_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FGui>{11111111-2222-3333-4444-555555555555}</FGui></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FGui={11111111-2222-3333-4444-555555555555}; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FGui {11111111-2222-3333-4444-555555555555}, V.FGui {11111111-2222-3333-4444-555555555555}/{11111111-2222-3333-4444-555555555555}, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FGui_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FGui></FGui></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FGui {00000000-0000-0000-0000-000000000000}, V.FGui {00000000-0000-0000-0000-000000000000}/{00000000-0000-0000-0000-000000000000}, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FGui_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FGui>{11111111-2222-3333-4444-555555555555}</FGui></Row></Root>', 1, 'FGui', 0));
        Observer.Expect('import', 'ok ## 1 FGui={99999999-2222-3333-4444-555555555555}; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FGui {11111111-2222-3333-4444-555555555555}, V.FGui {99999999-2222-3333-4444-555555555555}/{99999999-2222-3333-4444-555555555555}, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FBig_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FBig>5000000000</FBig></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FBig=5000000000; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FBig 5000000000, V.FBig 5000000000/5000000000, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FBig_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FBig></FBig></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FBig 0, V.FBig 0/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FBig_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FBig>5000000000</FBig></Row></Root>', 1, 'FBig', 0));
        Observer.Expect('import', 'ok ## 1 FBig=6000000000; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FBig 5000000000, V.FBig 6000000000/6000000000, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FDtm_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FDtm>2024-02-03T04:05:06Z</FDtm></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FDtm=2024-02-03T04:05:06Z; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDtm 2024-02-03T04:05:06Z, V.FDtm 2024-02-03T04:05:06Z/2024-02-03T04:05:06Z, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FDtm_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FDtm></FDtm></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDtm , V.FDtm /, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FDtm_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FDtm>2024-02-03T04:05:06Z</FDtm></Row></Root>', 1, 'FDtm', 0));
        Observer.Expect('import', 'ok ## 1 FDtm=2024-05-06T01:02:03Z; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDtm 2024-02-03T04:05:06Z, V.FDtm 2024-05-06T01:02:03Z/2024-05-06T01:02:03Z, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FTim>04:05:06</FTim></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTim=04:05:06; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTim 04:05:06, V.FTim 04:05:06/04:05:06, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FTim_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FTim></FTim></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTim=00:00:00; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTim 00:00:00, V.FTim 00:00:00/00:00:00, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FTim_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FTim>04:05:06</FTim></Row></Root>', 1, 'FTim', 0));
        Observer.Expect('import', 'ok ## 1 FTim=01:02:03; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTim 04:05:06, V.FTim 01:02:03/01:02:03, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FDur_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FDur>PT1M</FDur></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FDur=P0DT0H1M0.0S; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDur P0DT0H1M0.0S, V.FDur P0DT0H1M0.0S/P0DT0H1M0.0S, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FDur_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FDur></FDur></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDur P0DT0H0M0.0S, V.FDur P0DT0H0M0.0S/P0DT0H0M0.0S, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FDur_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FDur>PT1M</FDur></Row></Root>', 1, 'FDur', 0));
        Observer.Expect('import', 'ok ## 1 FDur=P0DT0H0M2.0S; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDur P0DT0H1M0.0S, V.FDur P0DT0H0M2.0S/P0DT0H0M2.0S, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FDfo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FDfo>1D</FDfo></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FDfo=1D; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDfo 1D, V.FDfo 1D/1D, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FDfo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FDfo></FDfo></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDfo , V.FDfo /, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FDfo_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FDfo>1D</FDfo></Row></Root>', 1, 'FDfo', 0));
        Observer.Expect('import', 'ok ## 1 FDfo=2D; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDfo 1D, V.FDfo 2D/2D, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FSub_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FSub>n1</FSub></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FSub=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FSub n1, S.Before n1/n1/0, S.After n1/n1/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FSub_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FSub></FSub></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FSub , S.Before //0, S.After //0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FSub_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FSub>n1</FSub></Row></Root>', 1, 'FSub', 0));
        Observer.Expect('import', 'ok ## 1 FSub=n2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FSub n1, S.Before n2/n2/0, S.After n2/n2/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FBth_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FBth>n1</FBth></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FBth=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FBth n1, S.Before n1/n1/0, V.FBth n1/n1, S.After n1/n1/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FBth_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FBth></FBth></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FBth , S.Before //0, V.FBth /, S.After //0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FBth_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FBth>n1</FBth></Row></Root>', 1, 'FBth', 0));
        Observer.Expect('import', 'ok ## 1 FBth=n2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FBth n1, S.Before n2/n2/0, V.FBth n2/n2, S.After n2/n2/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FPln_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FPln>n1</FPln></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FPln=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FPln n1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FPln_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FPln></FPln></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FPln , BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FPln_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FPln>n1</FPln></Row></Root>', 1, 'FPln', 0));
        Observer.Expect('import', 'ok ## 1 FPln=n2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FPln n1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRel_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRel>P1</FRel></Row><Row><Id>2</Id><FRel>MISS</FRel></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'error The field FRel of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel P1, V.FRel P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRel MISS, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRel_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRel>P1</FRel></Row><Row><Id>2</Id><FRel></FRel></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRel=P1; 2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel P1, V.FRel P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRel , V.FRel /, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRel_TriggerSetsExisting()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRel>MISS</FRel></Row><Row><Id>2</Id><FRel>P1</FRel></Row></Root>', 1, 'FRel', 0));
        Observer.Expect('import', 'ok ## 1 FRel=P2; 2 FRel=P2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel MISS, V.FRel P2/P2, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRel P1, V.FRel P2/P2, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRel_TriggerSetsMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRel>P1</FRel></Row><Row><Id>2</Id><FRel>P2</FRel></Row></Root>', 11, 'FRel', 0));
        Observer.Expect('import', 'error The field FRel of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel P1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRel_TriggerError()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRel>P1</FRel></Row><Row><Id>2</Id><FRel>MISS</FRel></Row></Root>', 3, 'FRel', 0));
        Observer.Expect('import', 'error trigger error|Dialog ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel P1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRel_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRel>P1</FRel></Row><Row><Id>2</Id><FRel>MISS</FRel></Row></Root>', 4, 'FRel', 0));
        Observer.Expect('import', 'error The field FRel of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel P1, V.FRel P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRel MISS, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRel_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRel>P1</FRel></Row><Row><Id>2</Id><FRel>MISS</FRel></Row></Root>', 5, 'FRel', 0));
        Observer.Expect('import', 'error The field FRel of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel P1, V.FRel P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRel MISS, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRel_TriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRel>P1</FRel></Row><Row><Id>2</Id><FRel>MISS</FRel></Row></Root>', 6, 'FRel', 0));
        Observer.Expect('import', 'ok ## 1 FRel=P2; 2 FRel=P2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel P1, V.FRel P2/P1, V.FRel P2/P2, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRel MISS, V.FRel P2/MISS, V.FRel P2/P2, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRel_TriggerClears()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRel>P1</FRel></Row><Row><Id>2</Id><FRel>MISS</FRel></Row></Root>', 7, 'FRel', 0));
        Observer.Expect('import', 'ok ## 1; 2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel P1, V.FRel /, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRel MISS, V.FRel /, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRel_Quit()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRel>P1</FRel></Row><Row><Id>2</Id><FRel>MISS</FRel></Row></Root>', 8, 'FRel', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel P1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRel_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRel>P1</FRel></Row><Row><Id>2</Id><FRel>MISS</FRel></Row></Root>', 9, 'FRel', 0));
        Observer.Expect('import', 'error The field FRel of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel P1, V.FRel P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRel MISS, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRnv_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRnv>P1</FRnv></Row><Row><Id>2</Id><FRnv>MISS</FRnv></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'error The field FRnv of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRnv P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRnv MISS, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRnv_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRnv>P1</FRnv></Row><Row><Id>2</Id><FRnv></FRnv></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRnv=P1; 2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRnv P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRnv , BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRnv_TriggerSetsExisting()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRnv>MISS</FRnv></Row><Row><Id>2</Id><FRnv>P1</FRnv></Row></Root>', 1, 'FRnv', 0));
        Observer.Expect('import', 'ok ## 1 FRnv=P2; 2 FRnv=P2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRnv MISS, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRnv P1, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRnv_TriggerSetsMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRnv>P1</FRnv></Row><Row><Id>2</Id><FRnv>P2</FRnv></Row></Root>', 11, 'FRnv', 0));
        Observer.Expect('import', 'error The field FRnv of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRnv P1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRnc_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRnc>P1</FRnc></Row><Row><Id>2</Id><FRnc>MISS</FRnc></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRnc=P1; 2 FRnc=MISS; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRnc P1, V.FRnc P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRnc MISS, V.FRnc MISS/MISS, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRnc_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRnc>P1</FRnc></Row><Row><Id>2</Id><FRnc></FRnc></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRnc=P1; 2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRnc P1, V.FRnc P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRnc , V.FRnc /, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRnc_TriggerSetsExisting()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRnc>MISS</FRnc></Row><Row><Id>2</Id><FRnc>P1</FRnc></Row></Root>', 1, 'FRnc', 0));
        Observer.Expect('import', 'ok ## 1 FRnc=P2; 2 FRnc=P2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRnc MISS, V.FRnc P2/P2, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRnc P1, V.FRnc P2/P2, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRnc_TriggerSetsMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRnc>P1</FRnc></Row><Row><Id>2</Id><FRnc>P2</FRnc></Row></Root>', 11, 'FRnc', 0));
        Observer.Expect('import', 'ok ## 1 FRnc=MISS; 2 FRnc=MISS; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRnc P1, V.FRnc MISS/MISS, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRnc P2, V.FRnc MISS/MISS, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRco_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FOpt>1</FOpt><FRco>P1</FRco></Row><Row><Id>2</Id><FOpt>1</FOpt><FRco>MISS</FRco></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'error The field FRco of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FOpt 1, V.FOpt 1/1, A.FRco P1, V.FRco P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FOpt 1, V.FOpt 1/1, A.FRco MISS, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRco_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FOpt>1</FOpt><FRco>P1</FRco></Row><Row><Id>2</Id><FOpt>1</FOpt><FRco></FRco></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FOpt=1 FRco=P1; 2 FOpt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FOpt 1, V.FOpt 1/1, A.FRco P1, V.FRco P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FOpt 1, V.FOpt 1/1, A.FRco , V.FRco /, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRco_ConditionNotMet()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRco>P1</FRco></Row><Row><Id>2</Id><FRco>MISS</FRco></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRco=P1; 2 FRco=MISS; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRco P1, V.FRco P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRco MISS, V.FRco MISS/MISS, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRco_TriggerSetsExisting()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FOpt>1</FOpt><FRco>MISS</FRco></Row><Row><Id>2</Id><FOpt>1</FOpt><FRco>P1</FRco></Row></Root>', 1, 'FRco', 0));
        Observer.Expect('import', 'ok ## 1 FOpt=1 FRco=P2; 2 FOpt=1 FRco=P2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FOpt 1, V.FOpt 1/1, A.FRco MISS, V.FRco P2/P2, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FOpt 1, V.FOpt 1/1, A.FRco P1, V.FRco P2/P2, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRco_TriggerSetsMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FOpt>1</FOpt><FRco>P1</FRco></Row><Row><Id>2</Id><FOpt>1</FOpt><FRco>P2</FRco></Row></Root>', 11, 'FRco', 0));
        Observer.Expect('import', 'error The field FRco of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FOpt 1, V.FOpt 1/1, A.FRco P1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRwh_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRwh>P1</FRwh></Row><Row><Id>2</Id><FRwh>MISS</FRwh></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'error The field FRwh of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:NothingInsideFilter ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRwh P1, V.FRwh P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRwh MISS, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRwh_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRwh>P1</FRwh></Row><Row><Id>2</Id><FRwh></FRwh></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRwh=P1; 2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRwh P1, V.FRwh P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRwh , V.FRwh /, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRwh_FilteredOut()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRwh>P1</FRwh></Row><Row><Id>2</Id><FRwh>B1</FRwh></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'error The field FRwh of table XP AAV Row contains a value (B1) that cannot be found in the related table (XP AAV Rel).|DB:NothingInsideFilter ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRwh P1, V.FRwh P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRwh B1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRwh_TriggerSetsExisting()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRwh>MISS</FRwh></Row><Row><Id>2</Id><FRwh>P1</FRwh></Row></Root>', 1, 'FRwh', 0));
        Observer.Expect('import', 'ok ## 1 FRwh=P2; 2 FRwh=P2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRwh MISS, V.FRwh P2/P2, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRwh P1, V.FRwh P2/P2, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FRwh_TriggerSetsMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FRwh>P1</FRwh></Row><Row><Id>2</Id><FRwh>P2</FRwh></Row></Root>', 11, 'FRwh', 0));
        Observer.Expect('import', 'error The field FRwh of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:NothingInsideFilter ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRwh P1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_Absent()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FTim_BlankSpace()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FTim> </FTim></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''FTim'' element is invalid - The value '' '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypes_FTim_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(59451, '<Root><Row><Id>1</Id><FTim /></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTim=00:00:00; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTim 00:00:00, V.FTim 00:00:00/00:00:00, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FTxt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FTxt="n1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FTxt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FTxt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FTxt_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FTxt="n1" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, BI 1:n2:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FCod_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FCod="c1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FCod=C1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FCod C1, V.FCod C1/C1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FCod_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FCod="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FCod_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FCod="c1" /></Root>', 1, 'FCod', 0));
        Observer.Expect('import', 'ok ## 1 FCod=C2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FCod C1, V.FCod C2/C2, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FInt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FInt 1, V.FInt 1/1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FInt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FInt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FInt_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FInt="1" /></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FInt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FInt 1, V.FInt 2/2, BI 1::2, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FDec_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FDec="1.5" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FDec=1.5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDec 1.5, V.FDec 1.5/1.5, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FDec_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FDec="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FDec_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FDec="1.5" /></Root>', 1, 'FDec', 0));
        Observer.Expect('import', 'ok ## 1 FDec=2.5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDec 1.5, V.FDec 2.5/2.5, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FBoo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FBoo="true" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FBoo=true; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FBoo true, V.FBoo true/true, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FBoo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FBoo="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FBoo_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FBoo="true" /></Root>', 1, 'FBoo', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FBoo true, V.FBoo false/false, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FDat_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FDat="2024-02-03" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FDat=2024-02-03; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDat 2024-02-03, V.FDat 2024-02-03/2024-02-03, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FDat_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FDat="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FDat_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FDat="2024-02-03" /></Root>', 1, 'FDat', 0));
        Observer.Expect('import', 'ok ## 1 FDat=2024-05-06; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDat 2024-02-03, V.FDat 2024-05-06/2024-05-06, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FOpt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FOpt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FOpt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FOpt 1, V.FOpt 1/1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FOpt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FOpt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FOpt_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FOpt="1" /></Root>', 1, 'FOpt', 0));
        Observer.Expect('import', 'ok ## 1 FOpt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FOpt 1, V.FOpt 2/2, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FEnu_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FEnu="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FEnu=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FEnu 1, V.FEnu 1/1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FEnu_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FEnu="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FEnu_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FEnu="1" /></Root>', 1, 'FEnu', 0));
        Observer.Expect('import', 'ok ## 1 FEnu=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FEnu 1, V.FEnu 2/2, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FGui_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FGui="{11111111-2222-3333-4444-555555555555}" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FGui={11111111-2222-3333-4444-555555555555}; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FGui {11111111-2222-3333-4444-555555555555}, V.FGui {11111111-2222-3333-4444-555555555555}/{11111111-2222-3333-4444-555555555555}, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FGui_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FGui="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FGui_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FGui="{11111111-2222-3333-4444-555555555555}" /></Root>', 1, 'FGui', 0));
        Observer.Expect('import', 'ok ## 1 FGui={99999999-2222-3333-4444-555555555555}; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FGui {11111111-2222-3333-4444-555555555555}, V.FGui {99999999-2222-3333-4444-555555555555}/{99999999-2222-3333-4444-555555555555}, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FBig_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FBig="5000000000" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FBig=5000000000; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FBig 5000000000, V.FBig 5000000000/5000000000, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FBig_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FBig="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FBig_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FBig="5000000000" /></Root>', 1, 'FBig', 0));
        Observer.Expect('import', 'ok ## 1 FBig=6000000000; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FBig 5000000000, V.FBig 6000000000/6000000000, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FDtm_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FDtm="2024-02-03T04:05:06Z" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FDtm=2024-02-03T04:05:06Z; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDtm 2024-02-03T04:05:06Z, V.FDtm 2024-02-03T04:05:06Z/2024-02-03T04:05:06Z, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FDtm_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FDtm="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FDtm_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FDtm="2024-02-03T04:05:06Z" /></Root>', 1, 'FDtm', 0));
        Observer.Expect('import', 'ok ## 1 FDtm=2024-05-06T01:02:03Z; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDtm 2024-02-03T04:05:06Z, V.FDtm 2024-05-06T01:02:03Z/2024-05-06T01:02:03Z, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FTim="04:05:06" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTim=04:05:06; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTim 04:05:06, V.FTim 04:05:06/04:05:06, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FTim_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FTim="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FTim_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FTim="04:05:06" /></Root>', 1, 'FTim', 0));
        Observer.Expect('import', 'ok ## 1 FTim=01:02:03; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTim 04:05:06, V.FTim 01:02:03/01:02:03, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FDur_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FDur="PT1M" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FDur=P0DT0H1M0.0S; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDur P0DT0H1M0.0S, V.FDur P0DT0H1M0.0S/P0DT0H1M0.0S, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FDur_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FDur="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FDur_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FDur="PT1M" /></Root>', 1, 'FDur', 0));
        Observer.Expect('import', 'ok ## 1 FDur=P0DT0H0M2.0S; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDur P0DT0H1M0.0S, V.FDur P0DT0H0M2.0S/P0DT0H0M2.0S, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FDfo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FDfo="1D" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FDfo=1D; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDfo 1D, V.FDfo 1D/1D, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FDfo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FDfo="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FDfo_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FDfo="1D" /></Root>', 1, 'FDfo', 0));
        Observer.Expect('import', 'ok ## 1 FDfo=2D; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FDfo 1D, V.FDfo 2D/2D, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FSub_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FSub="n1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FSub=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FSub n1, S.Before n1/n1/0, S.After n1/n1/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FSub_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FSub="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FSub_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FSub="n1" /></Root>', 1, 'FSub', 0));
        Observer.Expect('import', 'ok ## 1 FSub=n2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FSub n1, S.Before n2/n2/0, S.After n2/n2/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FBth_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FBth="n1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FBth=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FBth n1, S.Before n1/n1/0, V.FBth n1/n1, S.After n1/n1/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FBth_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FBth="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FBth_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FBth="n1" /></Root>', 1, 'FBth', 0));
        Observer.Expect('import', 'ok ## 1 FBth=n2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FBth n1, S.Before n2/n2/0, V.FBth n2/n2, S.After n2/n2/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FPln_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FPln="n1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FPln=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FPln n1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FPln_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FPln="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FPln_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FPln="n1" /></Root>', 1, 'FPln', 0));
        Observer.Expect('import', 'ok ## 1 FPln=n2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FPln n1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRel_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRel="P1" /><Row Id="2" FRel="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'error The field FRel of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel P1, V.FRel P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRel MISS, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRel_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRel="P1" /><Row Id="2" FRel="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRel=P1; 2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel P1, V.FRel P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRel_TriggerSetsExisting()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRel="MISS" /><Row Id="2" FRel="P1" /></Root>', 1, 'FRel', 0));
        Observer.Expect('import', 'ok ## 1 FRel=P2; 2 FRel=P2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel MISS, V.FRel P2/P2, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRel P1, V.FRel P2/P2, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRel_TriggerSetsMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRel="P1" /><Row Id="2" FRel="P2" /></Root>', 11, 'FRel', 0));
        Observer.Expect('import', 'error The field FRel of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel P1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRel_TriggerError()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRel="P1" /><Row Id="2" FRel="MISS" /></Root>', 3, 'FRel', 0));
        Observer.Expect('import', 'error trigger error|Dialog ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel P1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRel_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRel="P1" /><Row Id="2" FRel="MISS" /></Root>', 4, 'FRel', 0));
        Observer.Expect('import', 'error The field FRel of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel P1, V.FRel P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRel MISS, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRel_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRel="P1" /><Row Id="2" FRel="MISS" /></Root>', 5, 'FRel', 0));
        Observer.Expect('import', 'error The field FRel of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel P1, V.FRel P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRel MISS, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRel_TriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRel="P1" /><Row Id="2" FRel="MISS" /></Root>', 6, 'FRel', 0));
        Observer.Expect('import', 'ok ## 1 FRel=P2; 2 FRel=P2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel P1, V.FRel P2/P1, V.FRel P2/P2, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRel MISS, V.FRel P2/MISS, V.FRel P2/P2, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRel_TriggerClears()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRel="P1" /><Row Id="2" FRel="MISS" /></Root>', 7, 'FRel', 0));
        Observer.Expect('import', 'ok ## 1; 2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel P1, V.FRel /, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRel MISS, V.FRel /, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRel_Quit()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRel="P1" /><Row Id="2" FRel="MISS" /></Root>', 8, 'FRel', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel P1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRel_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRel="P1" /><Row Id="2" FRel="MISS" /></Root>', 9, 'FRel', 0));
        Observer.Expect('import', 'error The field FRel of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRel P1, V.FRel P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRel MISS, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRnv_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRnv="P1" /><Row Id="2" FRnv="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'error The field FRnv of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRnv P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRnv MISS, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRnv_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRnv="P1" /><Row Id="2" FRnv="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRnv=P1; 2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRnv P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRnv_TriggerSetsExisting()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRnv="MISS" /><Row Id="2" FRnv="P1" /></Root>', 1, 'FRnv', 0));
        Observer.Expect('import', 'ok ## 1 FRnv=P2; 2 FRnv=P2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRnv MISS, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRnv P1, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRnv_TriggerSetsMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRnv="P1" /><Row Id="2" FRnv="P2" /></Root>', 11, 'FRnv', 0));
        Observer.Expect('import', 'error The field FRnv of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRnv P1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRnc_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRnc="P1" /><Row Id="2" FRnc="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRnc=P1; 2 FRnc=MISS; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRnc P1, V.FRnc P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRnc MISS, V.FRnc MISS/MISS, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRnc_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRnc="P1" /><Row Id="2" FRnc="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRnc=P1; 2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRnc P1, V.FRnc P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRnc_TriggerSetsExisting()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRnc="MISS" /><Row Id="2" FRnc="P1" /></Root>', 1, 'FRnc', 0));
        Observer.Expect('import', 'ok ## 1 FRnc=P2; 2 FRnc=P2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRnc MISS, V.FRnc P2/P2, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRnc P1, V.FRnc P2/P2, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRnc_TriggerSetsMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRnc="P1" /><Row Id="2" FRnc="P2" /></Root>', 11, 'FRnc', 0));
        Observer.Expect('import', 'ok ## 1 FRnc=MISS; 2 FRnc=MISS; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRnc P1, V.FRnc MISS/MISS, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRnc P2, V.FRnc MISS/MISS, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRco_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FOpt="1" FRco="P1" /><Row Id="2" FOpt="1" FRco="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'error The field FRco of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FOpt 1, V.FOpt 1/1, A.FRco P1, V.FRco P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FOpt 1, V.FOpt 1/1, A.FRco MISS, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRco_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FOpt="1" FRco="P1" /><Row Id="2" FOpt="1" FRco="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FOpt=1 FRco=P1; 2 FOpt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FOpt 1, V.FOpt 1/1, A.FRco P1, V.FRco P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FOpt 1, V.FOpt 1/1, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRco_ConditionNotMet()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRco="P1" /><Row Id="2" FRco="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRco=P1; 2 FRco=MISS; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRco P1, V.FRco P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRco MISS, V.FRco MISS/MISS, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRco_TriggerSetsExisting()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FOpt="1" FRco="MISS" /><Row Id="2" FOpt="1" FRco="P1" /></Root>', 1, 'FRco', 0));
        Observer.Expect('import', 'ok ## 1 FOpt=1 FRco=P2; 2 FOpt=1 FRco=P2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FOpt 1, V.FOpt 1/1, A.FRco MISS, V.FRco P2/P2, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FOpt 1, V.FOpt 1/1, A.FRco P1, V.FRco P2/P2, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRco_TriggerSetsMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FOpt="1" FRco="P1" /><Row Id="2" FOpt="1" FRco="P2" /></Root>', 11, 'FRco', 0));
        Observer.Expect('import', 'error The field FRco of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FOpt 1, V.FOpt 1/1, A.FRco P1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRwh_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRwh="P1" /><Row Id="2" FRwh="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'error The field FRwh of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:NothingInsideFilter ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRwh P1, V.FRwh P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRwh MISS, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRwh_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRwh="P1" /><Row Id="2" FRwh="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRwh=P1; 2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRwh P1, V.FRwh P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRwh_FilteredOut()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRwh="P1" /><Row Id="2" FRwh="B1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'error The field FRwh of table XP AAV Row contains a value (B1) that cannot be found in the related table (XP AAV Rel).|DB:NothingInsideFilter ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRwh P1, V.FRwh P1/P1, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRwh B1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRwh_TriggerSetsExisting()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRwh="MISS" /><Row Id="2" FRwh="P1" /></Root>', 1, 'FRwh', 0));
        Observer.Expect('import', 'ok ## 1 FRwh=P2; 2 FRwh=P2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRwh MISS, V.FRwh P2/P2, BI 1::0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FRwh P1, V.FRwh P2/P2, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FRwh_TriggerSetsMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FRwh="P1" /><Row Id="2" FRwh="P2" /></Root>', 11, 'FRwh', 0));
        Observer.Expect('import', 'error The field FRwh of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:NothingInsideFilter ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FRwh P1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_Absent()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypes_FTim_BlankSpace()
    begin
        Initialize();
        Observer.Observe('import', Import(59452, '<Root><Row Id="1" FTim=" " /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FTxt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FTxt="n1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FTxt n1/n1, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FTxt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FTxt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FCod_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FCod="c1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FCod=C1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FCod C1/C1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FCod_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FCod="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FInt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FInt 1/1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FInt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FInt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FDec_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FDec="1.5" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FDec=1.5; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FDec 1.5/1.5, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FDec_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FDec="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FBoo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FBoo="true" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FBoo=true; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FBoo true/true, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FBoo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FBoo="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FDat_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FDat="2024-02-03" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FDat=2024-02-03; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FDat 2024-02-03/2024-02-03, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FDat_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FDat="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FOpt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FOpt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FOpt=1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FOpt 1/1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FOpt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FOpt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FEnu_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FEnu="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FEnu=1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FEnu 1/1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FEnu_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FEnu="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FGui_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FGui="{11111111-2222-3333-4444-555555555555}" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FGui={11111111-2222-3333-4444-555555555555}; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FGui {11111111-2222-3333-4444-555555555555}/{11111111-2222-3333-4444-555555555555}, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FGui_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FGui="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FBig_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FBig="5000000000" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FBig=5000000000; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FBig 5000000000/5000000000, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FBig_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FBig="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FDtm_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FDtm="2024-02-03T04:05:06Z" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FDtm=2024-02-03T04:05:06Z; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FDtm 2024-02-03T04:05:06Z/2024-02-03T04:05:06Z, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FDtm_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FDtm="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FTim="04:05:06" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTim=04:05:06; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FTim 04:05:06/04:05:06, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FTim_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FTim="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FDur_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FDur="PT1M" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FDur=P0DT0H1M0.0S; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FDur P0DT0H1M0.0S/P0DT0H1M0.0S, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FDur_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FDur="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FDfo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FDfo="1D" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FDfo=1D; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FDfo 1D/1D, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FDfo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FDfo="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FSub_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FSub="n1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FSub=n1; 9 FTxt=s FInt=9; ## Init, V.Id 1, S.Before n1/n1/0, S.After n1/n1/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FSub_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FSub="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FBth_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FBth="n1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FBth=n1; 9 FTxt=s FInt=9; ## Init, V.Id 1, S.Before n1/n1/0, V.FBth n1/n1, S.After n1/n1/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FBth_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FBth="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FPln_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FPln="n1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FPln=n1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FPln_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FPln="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FRel_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FRel="P1" /><Row Id="2" FRel="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'error The field FRel of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FRel P1/P1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FRel_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FRel="P1" /><Row Id="2" FRel="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRel=P1; 2; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FRel P1/P1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FRnv_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FRnv="P1" /><Row Id="2" FRnv="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'error The field FRnv of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FRnv_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FRnv="P1" /><Row Id="2" FRnv="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRnv=P1; 2; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FRnc_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FRnc="P1" /><Row Id="2" FRnc="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRnc=P1; 2 FRnc=MISS; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FRnc P1/P1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, V.FRnc MISS/MISS, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FRnc_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FRnc="P1" /><Row Id="2" FRnc="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRnc=P1; 2; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FRnc P1/P1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FRco_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FOpt="1" FRco="P1" /><Row Id="2" FOpt="1" FRco="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'error The field FRco of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FOpt 1/1, V.FRco P1/P1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, V.FOpt 1/1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FRco_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FOpt="1" FRco="P1" /><Row Id="2" FOpt="1" FRco="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FOpt=1 FRco=P1; 2 FOpt=1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FOpt 1/1, V.FRco P1/P1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, V.FOpt 1/1, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FRco_ConditionNotMet()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FRco="P1" /><Row Id="2" FRco="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRco=P1; 2 FRco=MISS; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FRco P1/P1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, V.FRco MISS/MISS, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FRwh_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FRwh="P1" /><Row Id="2" FRwh="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'error The field FRwh of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:NothingInsideFilter ## 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FRwh P1/P1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FRwh_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FRwh="P1" /><Row Id="2" FRwh="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRwh=P1; 2; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FRwh P1/P1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FRwh_FilteredOut()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FRwh="P1" /><Row Id="2" FRwh="B1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'error The field FRwh of table XP AAV Row contains a value (B1) that cannot be found in the related table (XP AAV Rel).|DB:NothingInsideFilter ## 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FRwh P1/P1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_Absent()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlain_FTim_BlankSpace()
    begin
        Initialize();
        Observer.Observe('import', Import(59453, '<Root><Row Id="1" FTim=" " /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FTxt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, BI 1:n1:0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FTxt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FTxt></FTxt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt , BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FTxt_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, BI 1:n2:0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FCod_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FCod>c1</FCod></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FCod C1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FCod_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FCod></FCod></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FCod , BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FCod_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FCod>c1</FCod></Row></Root>', 1, 'FCod', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FCod C1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FInt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FInt 1, BI 1::1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FInt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FInt></FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FInt 0, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FInt_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FInt>1</FInt></Row></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FInt 1, BI 1::2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FDec_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FDec>1.5</FDec></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDec 1.5, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FDec_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FDec></FDec></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDec 0, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FDec_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FDec>1.5</FDec></Row></Root>', 1, 'FDec', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDec 1.5, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FBoo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FBoo>true</FBoo></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FBoo true, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FBoo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FBoo></FBoo></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FBoo false, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FBoo_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FBoo>true</FBoo></Row></Root>', 1, 'FBoo', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FBoo true, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FDat_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FDat>2024-02-03</FDat></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDat 2024-02-03, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FDat_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FDat></FDat></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDat , BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FDat_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FDat>2024-02-03</FDat></Row></Root>', 1, 'FDat', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDat 2024-02-03, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FOpt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FOpt>1</FOpt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FOpt 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FOpt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FOpt></FOpt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FOpt 0, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FOpt_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FOpt>1</FOpt></Row></Root>', 1, 'FOpt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FOpt 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FEnu_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FEnu>1</FEnu></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FEnu 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FEnu_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FEnu></FEnu></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FEnu 0, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FEnu_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FEnu>1</FEnu></Row></Root>', 1, 'FEnu', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FEnu 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FGui_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FGui>{11111111-2222-3333-4444-555555555555}</FGui></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FGui {11111111-2222-3333-4444-555555555555}, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FGui_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FGui></FGui></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FGui {00000000-0000-0000-0000-000000000000}, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FGui_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FGui>{11111111-2222-3333-4444-555555555555}</FGui></Row></Root>', 1, 'FGui', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FGui {11111111-2222-3333-4444-555555555555}, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FBig_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FBig>5000000000</FBig></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FBig 5000000000, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FBig_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FBig></FBig></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FBig 0, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FBig_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FBig>5000000000</FBig></Row></Root>', 1, 'FBig', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FBig 5000000000, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FDtm_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FDtm>2024-02-03T04:05:06Z</FDtm></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDtm 2024-02-03T04:05:06Z, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FDtm_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FDtm></FDtm></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDtm , BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FDtm_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FDtm>2024-02-03T04:05:06Z</FDtm></Row></Root>', 1, 'FDtm', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDtm 2024-02-03T04:05:06Z, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FTim>04:05:06</FTim></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTim 04:05:06, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FTim_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FTim></FTim></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTim 00:00:00, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FTim_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FTim>04:05:06</FTim></Row></Root>', 1, 'FTim', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTim 04:05:06, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FDur_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FDur>PT1M</FDur></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDur P0DT0H1M0.0S, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FDur_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FDur></FDur></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDur P0DT0H0M0.0S, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FDur_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FDur>PT1M</FDur></Row></Root>', 1, 'FDur', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDur P0DT0H1M0.0S, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FDfo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FDfo>1D</FDfo></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDfo 1D, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FDfo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FDfo></FDfo></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDfo , BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FDfo_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FDfo>1D</FDfo></Row></Root>', 1, 'FDfo', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDfo 1D, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FSub_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FSub>n1</FSub></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FSub n1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FSub_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FSub></FSub></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FSub , BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FSub_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FSub>n1</FSub></Row></Root>', 1, 'FSub', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FSub n1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FBth_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FBth>n1</FBth></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FBth n1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FBth_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FBth></FBth></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FBth , BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FBth_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FBth>n1</FBth></Row></Root>', 1, 'FBth', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FBth n1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FPln_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FPln>n1</FPln></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FPln n1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FPln_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FPln></FPln></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FPln , BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FPln_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FPln>n1</FPln></Row></Root>', 1, 'FPln', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FPln n1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRel_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FRel>P1</FRel></Row><Row><Id>2</Id><FRel>MISS</FRel></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRel P1, BI 1::0, AI, Init, A.Id 2, A.FRel MISS, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRel_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FRel>P1</FRel></Row><Row><Id>2</Id><FRel></FRel></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRel P1, BI 1::0, AI, Init, A.Id 2, A.FRel , BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRel_TriggerSetsExisting()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FRel>MISS</FRel></Row><Row><Id>2</Id><FRel>P1</FRel></Row></Root>', 1, 'FRel', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRel MISS, BI 1::0, AI, Init, A.Id 2, A.FRel P1, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRel_TriggerSetsMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FRel>P1</FRel></Row><Row><Id>2</Id><FRel>P2</FRel></Row></Root>', 11, 'FRel', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRel P1, BI 1::0, AI, Init, A.Id 2, A.FRel P2, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRnv_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FRnv>P1</FRnv></Row><Row><Id>2</Id><FRnv>MISS</FRnv></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRnv P1, BI 1::0, AI, Init, A.Id 2, A.FRnv MISS, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRnv_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FRnv>P1</FRnv></Row><Row><Id>2</Id><FRnv></FRnv></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRnv P1, BI 1::0, AI, Init, A.Id 2, A.FRnv , BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRnv_TriggerSetsExisting()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FRnv>MISS</FRnv></Row><Row><Id>2</Id><FRnv>P1</FRnv></Row></Root>', 1, 'FRnv', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRnv MISS, BI 1::0, AI, Init, A.Id 2, A.FRnv P1, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRnv_TriggerSetsMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FRnv>P1</FRnv></Row><Row><Id>2</Id><FRnv>P2</FRnv></Row></Root>', 11, 'FRnv', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRnv P1, BI 1::0, AI, Init, A.Id 2, A.FRnv P2, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRnc_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FRnc>P1</FRnc></Row><Row><Id>2</Id><FRnc>MISS</FRnc></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRnc P1, BI 1::0, AI, Init, A.Id 2, A.FRnc MISS, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRnc_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FRnc>P1</FRnc></Row><Row><Id>2</Id><FRnc></FRnc></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRnc P1, BI 1::0, AI, Init, A.Id 2, A.FRnc , BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRnc_TriggerSetsExisting()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FRnc>MISS</FRnc></Row><Row><Id>2</Id><FRnc>P1</FRnc></Row></Root>', 1, 'FRnc', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRnc MISS, BI 1::0, AI, Init, A.Id 2, A.FRnc P1, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRnc_TriggerSetsMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FRnc>P1</FRnc></Row><Row><Id>2</Id><FRnc>P2</FRnc></Row></Root>', 11, 'FRnc', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRnc P1, BI 1::0, AI, Init, A.Id 2, A.FRnc P2, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRco_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FOpt>1</FOpt><FRco>P1</FRco></Row><Row><Id>2</Id><FOpt>1</FOpt><FRco>MISS</FRco></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FOpt 1, A.FRco P1, BI 1::0, AI, Init, A.Id 2, A.FOpt 1, A.FRco MISS, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRco_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FOpt>1</FOpt><FRco>P1</FRco></Row><Row><Id>2</Id><FOpt>1</FOpt><FRco></FRco></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FOpt 1, A.FRco P1, BI 1::0, AI, Init, A.Id 2, A.FOpt 1, A.FRco , BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRco_ConditionNotMet()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FRco>P1</FRco></Row><Row><Id>2</Id><FRco>MISS</FRco></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRco P1, BI 1::0, AI, Init, A.Id 2, A.FRco MISS, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRco_TriggerSetsExisting()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FOpt>1</FOpt><FRco>MISS</FRco></Row><Row><Id>2</Id><FOpt>1</FOpt><FRco>P1</FRco></Row></Root>', 1, 'FRco', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FOpt 1, A.FRco MISS, BI 1::0, AI, Init, A.Id 2, A.FOpt 1, A.FRco P1, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRco_TriggerSetsMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FOpt>1</FOpt><FRco>P1</FRco></Row><Row><Id>2</Id><FOpt>1</FOpt><FRco>P2</FRco></Row></Root>', 11, 'FRco', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FOpt 1, A.FRco P1, BI 1::0, AI, Init, A.Id 2, A.FOpt 1, A.FRco P2, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRwh_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FRwh>P1</FRwh></Row><Row><Id>2</Id><FRwh>MISS</FRwh></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRwh P1, BI 1::0, AI, Init, A.Id 2, A.FRwh MISS, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRwh_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FRwh>P1</FRwh></Row><Row><Id>2</Id><FRwh></FRwh></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRwh P1, BI 1::0, AI, Init, A.Id 2, A.FRwh , BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRwh_FilteredOut()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FRwh>P1</FRwh></Row><Row><Id>2</Id><FRwh>B1</FRwh></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRwh P1, BI 1::0, AI, Init, A.Id 2, A.FRwh B1, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRwh_TriggerSetsExisting()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FRwh>MISS</FRwh></Row><Row><Id>2</Id><FRwh>P1</FRwh></Row></Root>', 1, 'FRwh', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRwh MISS, BI 1::0, AI, Init, A.Id 2, A.FRwh P1, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FRwh_TriggerSetsMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FRwh>P1</FRwh></Row><Row><Id>2</Id><FRwh>P2</FRwh></Row></Root>', 11, 'FRwh', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRwh P1, BI 1::0, AI, Init, A.Id 2, A.FRwh P2, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_Absent()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FTim_BlankSpace()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FTim> </FTim></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''FTim'' element is invalid - The value '' '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9; ## Init, A.Id 1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesTemp_FTim_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(59454, '<Root><Row><Id>1</Id><FTim /></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTim 00:00:00, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FTxt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FTxt="n1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, BI 1:n1:0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FTxt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FTxt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FTxt_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FTxt="n1" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, BI 1:n2:0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FCod_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FCod="c1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FCod C1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FCod_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FCod="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FCod_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FCod="c1" /></Root>', 1, 'FCod', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FCod C1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FInt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FInt 1, BI 1::1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FInt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FInt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FInt_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FInt="1" /></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FInt 1, BI 1::2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FDec_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FDec="1.5" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDec 1.5, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FDec_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FDec="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FDec_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FDec="1.5" /></Root>', 1, 'FDec', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDec 1.5, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FBoo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FBoo="true" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FBoo true, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FBoo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FBoo="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FBoo_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FBoo="true" /></Root>', 1, 'FBoo', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FBoo true, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FDat_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FDat="2024-02-03" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDat 2024-02-03, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FDat_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FDat="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FDat_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FDat="2024-02-03" /></Root>', 1, 'FDat', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDat 2024-02-03, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FOpt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FOpt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FOpt 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FOpt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FOpt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FOpt_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FOpt="1" /></Root>', 1, 'FOpt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FOpt 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FEnu_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FEnu="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FEnu 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FEnu_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FEnu="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FEnu_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FEnu="1" /></Root>', 1, 'FEnu', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FEnu 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FGui_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FGui="{11111111-2222-3333-4444-555555555555}" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FGui {11111111-2222-3333-4444-555555555555}, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FGui_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FGui="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FGui_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FGui="{11111111-2222-3333-4444-555555555555}" /></Root>', 1, 'FGui', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FGui {11111111-2222-3333-4444-555555555555}, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FBig_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FBig="5000000000" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FBig 5000000000, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FBig_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FBig="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FBig_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FBig="5000000000" /></Root>', 1, 'FBig', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FBig 5000000000, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FDtm_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FDtm="2024-02-03T04:05:06Z" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDtm 2024-02-03T04:05:06Z, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FDtm_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FDtm="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FDtm_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FDtm="2024-02-03T04:05:06Z" /></Root>', 1, 'FDtm', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDtm 2024-02-03T04:05:06Z, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FTim="04:05:06" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTim 04:05:06, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FTim_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FTim="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FTim_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FTim="04:05:06" /></Root>', 1, 'FTim', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTim 04:05:06, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FDur_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FDur="PT1M" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDur P0DT0H1M0.0S, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FDur_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FDur="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FDur_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FDur="PT1M" /></Root>', 1, 'FDur', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDur P0DT0H1M0.0S, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FDfo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FDfo="1D" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDfo 1D, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FDfo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FDfo="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FDfo_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FDfo="1D" /></Root>', 1, 'FDfo', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FDfo 1D, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FSub_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FSub="n1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FSub n1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FSub_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FSub="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FSub_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FSub="n1" /></Root>', 1, 'FSub', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FSub n1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FBth_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FBth="n1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FBth n1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FBth_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FBth="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FBth_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FBth="n1" /></Root>', 1, 'FBth', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FBth n1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FPln_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FPln="n1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FPln n1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FPln_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FPln="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FPln_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FPln="n1" /></Root>', 1, 'FPln', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FPln n1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRel_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FRel="P1" /><Row Id="2" FRel="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRel P1, BI 1::0, AI, Init, A.Id 2, A.FRel MISS, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRel_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FRel="P1" /><Row Id="2" FRel="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRel P1, BI 1::0, AI, Init, A.Id 2, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRel_TriggerSetsExisting()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FRel="MISS" /><Row Id="2" FRel="P1" /></Root>', 1, 'FRel', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRel MISS, BI 1::0, AI, Init, A.Id 2, A.FRel P1, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRel_TriggerSetsMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FRel="P1" /><Row Id="2" FRel="P2" /></Root>', 11, 'FRel', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRel P1, BI 1::0, AI, Init, A.Id 2, A.FRel P2, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRnv_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FRnv="P1" /><Row Id="2" FRnv="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRnv P1, BI 1::0, AI, Init, A.Id 2, A.FRnv MISS, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRnv_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FRnv="P1" /><Row Id="2" FRnv="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRnv P1, BI 1::0, AI, Init, A.Id 2, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRnv_TriggerSetsExisting()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FRnv="MISS" /><Row Id="2" FRnv="P1" /></Root>', 1, 'FRnv', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRnv MISS, BI 1::0, AI, Init, A.Id 2, A.FRnv P1, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRnv_TriggerSetsMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FRnv="P1" /><Row Id="2" FRnv="P2" /></Root>', 11, 'FRnv', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRnv P1, BI 1::0, AI, Init, A.Id 2, A.FRnv P2, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRnc_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FRnc="P1" /><Row Id="2" FRnc="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRnc P1, BI 1::0, AI, Init, A.Id 2, A.FRnc MISS, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRnc_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FRnc="P1" /><Row Id="2" FRnc="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRnc P1, BI 1::0, AI, Init, A.Id 2, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRnc_TriggerSetsExisting()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FRnc="MISS" /><Row Id="2" FRnc="P1" /></Root>', 1, 'FRnc', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRnc MISS, BI 1::0, AI, Init, A.Id 2, A.FRnc P1, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRnc_TriggerSetsMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FRnc="P1" /><Row Id="2" FRnc="P2" /></Root>', 11, 'FRnc', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRnc P1, BI 1::0, AI, Init, A.Id 2, A.FRnc P2, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRco_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FOpt="1" FRco="P1" /><Row Id="2" FOpt="1" FRco="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FOpt 1, A.FRco P1, BI 1::0, AI, Init, A.Id 2, A.FOpt 1, A.FRco MISS, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRco_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FOpt="1" FRco="P1" /><Row Id="2" FOpt="1" FRco="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FOpt 1, A.FRco P1, BI 1::0, AI, Init, A.Id 2, A.FOpt 1, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRco_ConditionNotMet()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FRco="P1" /><Row Id="2" FRco="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRco P1, BI 1::0, AI, Init, A.Id 2, A.FRco MISS, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRco_TriggerSetsExisting()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FOpt="1" FRco="MISS" /><Row Id="2" FOpt="1" FRco="P1" /></Root>', 1, 'FRco', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FOpt 1, A.FRco MISS, BI 1::0, AI, Init, A.Id 2, A.FOpt 1, A.FRco P1, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRco_TriggerSetsMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FOpt="1" FRco="P1" /><Row Id="2" FOpt="1" FRco="P2" /></Root>', 11, 'FRco', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FOpt 1, A.FRco P1, BI 1::0, AI, Init, A.Id 2, A.FOpt 1, A.FRco P2, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRwh_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FRwh="P1" /><Row Id="2" FRwh="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRwh P1, BI 1::0, AI, Init, A.Id 2, A.FRwh MISS, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRwh_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FRwh="P1" /><Row Id="2" FRwh="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRwh P1, BI 1::0, AI, Init, A.Id 2, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRwh_FilteredOut()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FRwh="P1" /><Row Id="2" FRwh="B1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRwh P1, BI 1::0, AI, Init, A.Id 2, A.FRwh B1, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRwh_TriggerSetsExisting()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FRwh="MISS" /><Row Id="2" FRwh="P1" /></Root>', 1, 'FRwh', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRwh MISS, BI 1::0, AI, Init, A.Id 2, A.FRwh P1, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FRwh_TriggerSetsMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FRwh="P1" /><Row Id="2" FRwh="P2" /></Root>', 11, 'FRwh', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FRwh P1, BI 1::0, AI, Init, A.Id 2, A.FRwh P2, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_Absent()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesTemp_FTim_BlankSpace()
    begin
        Initialize();
        Observer.Observe('import', Import(59455, '<Root><Row Id="1" FTim=" " /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FTxt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1:n1:0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FTxt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FTxt></FTxt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FCod_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FCod>c1</FCod></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FCod_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FCod></FCod></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FInt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FInt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FInt></FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FDec_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FDec>1.5</FDec></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FDec_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FDec></FDec></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FBoo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FBoo>true</FBoo></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FBoo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FBoo></FBoo></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FDat_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FDat>2024-02-03</FDat></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FDat_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FDat></FDat></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FOpt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FOpt>1</FOpt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FOpt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FOpt></FOpt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FEnu_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FEnu>1</FEnu></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FEnu_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FEnu></FEnu></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FGui_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FGui>{11111111-2222-3333-4444-555555555555}</FGui></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FGui_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FGui></FGui></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FBig_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FBig>5000000000</FBig></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FBig_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FBig></FBig></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FDtm_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FDtm>2024-02-03T04:05:06Z</FDtm></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FDtm_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FDtm></FDtm></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FTim>04:05:06</FTim></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FTim_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FTim></FTim></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FDur_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FDur>PT1M</FDur></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FDur_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FDur></FDur></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FDfo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FDfo>1D</FDfo></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FDfo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FDfo></FDfo></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FSub_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FSub>n1</FSub></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FSub_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FSub></FSub></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FBth_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FBth>n1</FBth></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FBth_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FBth></FBth></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FPln_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FPln>n1</FPln></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FPln_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FPln></FPln></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FRel_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FRel>P1</FRel></Row><Row><Id>2</Id><FRel>MISS</FRel></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FRel_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FRel>P1</FRel></Row><Row><Id>2</Id><FRel></FRel></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FRnv_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FRnv>P1</FRnv></Row><Row><Id>2</Id><FRnv>MISS</FRnv></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FRnv_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FRnv>P1</FRnv></Row><Row><Id>2</Id><FRnv></FRnv></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FRnc_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FRnc>P1</FRnc></Row><Row><Id>2</Id><FRnc>MISS</FRnc></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FRnc_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FRnc>P1</FRnc></Row><Row><Id>2</Id><FRnc></FRnc></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FRco_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FOpt>1</FOpt><FRco>P1</FRco></Row><Row><Id>2</Id><FOpt>1</FOpt><FRco>MISS</FRco></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FRco_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FOpt>1</FOpt><FRco>P1</FRco></Row><Row><Id>2</Id><FOpt>1</FOpt><FRco></FRco></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FRco_ConditionNotMet()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FRco>P1</FRco></Row><Row><Id>2</Id><FRco>MISS</FRco></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FRwh_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FRwh>P1</FRwh></Row><Row><Id>2</Id><FRwh>MISS</FRwh></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FRwh_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FRwh>P1</FRwh></Row><Row><Id>2</Id><FRwh></FRwh></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FRwh_FilteredOut()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FRwh>P1</FRwh></Row><Row><Id>2</Id><FRwh>B1</FRwh></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_Absent()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FTim_BlankSpace()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FTim> </FTim></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''FTim'' element is invalid - The value '' '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlainTemp_FTim_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(59456, '<Root><Row><Id>1</Id><FTim /></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FTxt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FTxt="n1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1:n1:0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FTxt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FTxt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FCod_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FCod="c1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FCod_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FCod="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FInt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FInt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FInt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FDec_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FDec="1.5" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FDec_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FDec="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FBoo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FBoo="true" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FBoo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FBoo="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FDat_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FDat="2024-02-03" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FDat_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FDat="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FOpt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FOpt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FOpt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FOpt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FEnu_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FEnu="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FEnu_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FEnu="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FGui_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FGui="{11111111-2222-3333-4444-555555555555}" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FGui_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FGui="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FBig_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FBig="5000000000" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FBig_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FBig="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FDtm_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FDtm="2024-02-03T04:05:06Z" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FDtm_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FDtm="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FTim="04:05:06" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FTim_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FTim="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FDur_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FDur="PT1M" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FDur_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FDur="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FDfo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FDfo="1D" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FDfo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FDfo="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FSub_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FSub="n1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FSub_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FSub="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FBth_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FBth="n1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FBth_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FBth="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FPln_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FPln="n1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FPln_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FPln="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FRel_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FRel="P1" /><Row Id="2" FRel="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FRel_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FRel="P1" /><Row Id="2" FRel="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FRnv_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FRnv="P1" /><Row Id="2" FRnv="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FRnv_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FRnv="P1" /><Row Id="2" FRnv="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FRnc_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FRnc="P1" /><Row Id="2" FRnc="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FRnc_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FRnc="P1" /><Row Id="2" FRnc="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FRco_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FOpt="1" FRco="P1" /><Row Id="2" FOpt="1" FRco="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FRco_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FOpt="1" FRco="P1" /><Row Id="2" FOpt="1" FRco="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FRco_ConditionNotMet()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FRco="P1" /><Row Id="2" FRco="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FRwh_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FRwh="P1" /><Row Id="2" FRwh="MISS" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FRwh_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FRwh="P1" /><Row Id="2" FRwh="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FRwh_FilteredOut()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FRwh="P1" /><Row Id="2" FRwh="B1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, Init, BI 2::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_Absent()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATypesPlainTemp_FTim_BlankSpace()
    begin
        Initialize();
        Observer.Observe('import', Import(59457, '<Root><Row Id="1" FTim=" " /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, BI 1::0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FTxt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FTxt n1/n1, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FTxt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FTxt></FTxt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FTxt /, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FCod_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FCod>c1</FCod></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FCod=C1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FCod C1/C1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FCod_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FCod></FCod></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FCod /, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FInt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FInt 1/1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FInt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FInt></FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FInt 0/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FDec_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FDec>1.5</FDec></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FDec=1.5; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FDec 1.5/1.5, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FDec_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FDec></FDec></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FDec 0/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FBoo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FBoo>true</FBoo></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FBoo=true; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FBoo true/true, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FBoo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FBoo></FBoo></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FBoo false/false, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FDat_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FDat>2024-02-03</FDat></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FDat=2024-02-03; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FDat 2024-02-03/2024-02-03, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FDat_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FDat></FDat></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FDat /, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FOpt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FOpt>1</FOpt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FOpt=1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FOpt 1/1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FOpt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FOpt></FOpt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FOpt 0/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FEnu_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FEnu>1</FEnu></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FEnu=1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FEnu 1/1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FEnu_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FEnu></FEnu></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FEnu 0/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FGui_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FGui>{11111111-2222-3333-4444-555555555555}</FGui></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FGui={11111111-2222-3333-4444-555555555555}; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FGui {11111111-2222-3333-4444-555555555555}/{11111111-2222-3333-4444-555555555555}, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FGui_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FGui></FGui></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FGui {00000000-0000-0000-0000-000000000000}/{00000000-0000-0000-0000-000000000000}, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FBig_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FBig>5000000000</FBig></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FBig=5000000000; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FBig 5000000000/5000000000, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FBig_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FBig></FBig></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FBig 0/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FDtm_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FDtm>2024-02-03T04:05:06Z</FDtm></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FDtm=2024-02-03T04:05:06Z; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FDtm 2024-02-03T04:05:06Z/2024-02-03T04:05:06Z, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FDtm_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FDtm></FDtm></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FDtm /, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FTim>04:05:06</FTim></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTim=04:05:06; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FTim 04:05:06/04:05:06, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FTim_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FTim></FTim></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTim=00:00:00; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FTim 00:00:00/00:00:00, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FDur_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FDur>PT1M</FDur></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FDur=P0DT0H1M0.0S; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FDur P0DT0H1M0.0S/P0DT0H1M0.0S, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FDur_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FDur></FDur></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FDur P0DT0H0M0.0S/P0DT0H0M0.0S, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FDfo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FDfo>1D</FDfo></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FDfo=1D; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FDfo 1D/1D, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FDfo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FDfo></FDfo></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FDfo /, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FSub_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FSub>n1</FSub></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FSub=n1; 9 FTxt=s FInt=9; ## Init, V.Id 1, S.Before n1/n1/0, S.After n1/n1/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FSub_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FSub></FSub></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, S.Before //0, S.After //0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FBth_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FBth>n1</FBth></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FBth=n1; 9 FTxt=s FInt=9; ## Init, V.Id 1, S.Before n1/n1/0, V.FBth n1/n1, S.After n1/n1/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FBth_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FBth></FBth></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, S.Before //0, V.FBth /, S.After //0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FPln_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FPln>n1</FPln></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FPln=n1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FPln_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FPln></FPln></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FRel_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FRel>P1</FRel></Row><Row><Id>2</Id><FRel>MISS</FRel></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'error The field FRel of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FRel P1/P1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FRel_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FRel>P1</FRel></Row><Row><Id>2</Id><FRel></FRel></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRel=P1; 2; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FRel P1/P1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, V.FRel /, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FRnv_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FRnv>P1</FRnv></Row><Row><Id>2</Id><FRnv>MISS</FRnv></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'error The field FRnv of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FRnv_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FRnv>P1</FRnv></Row><Row><Id>2</Id><FRnv></FRnv></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRnv=P1; 2; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FRnc_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FRnc>P1</FRnc></Row><Row><Id>2</Id><FRnc>MISS</FRnc></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRnc=P1; 2 FRnc=MISS; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FRnc P1/P1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, V.FRnc MISS/MISS, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FRnc_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FRnc>P1</FRnc></Row><Row><Id>2</Id><FRnc></FRnc></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRnc=P1; 2; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FRnc P1/P1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, V.FRnc /, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FRco_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FOpt>1</FOpt><FRco>P1</FRco></Row><Row><Id>2</Id><FOpt>1</FOpt><FRco>MISS</FRco></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'error The field FRco of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:PrimRecordNotFound ## 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FOpt 1/1, V.FRco P1/P1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, V.FOpt 1/1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FRco_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FOpt>1</FOpt><FRco>P1</FRco></Row><Row><Id>2</Id><FOpt>1</FOpt><FRco></FRco></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FOpt=1 FRco=P1; 2 FOpt=1; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FOpt 1/1, V.FRco P1/P1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, V.FOpt 1/1, V.FRco /, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FRco_ConditionNotMet()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FRco>P1</FRco></Row><Row><Id>2</Id><FRco>MISS</FRco></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRco=P1; 2 FRco=MISS; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FRco P1/P1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, V.FRco MISS/MISS, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FRwh_ExistingMissing()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FRwh>P1</FRwh></Row><Row><Id>2</Id><FRwh>MISS</FRwh></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'error The field FRwh of table XP AAV Row contains a value (MISS) that cannot be found in the related table (XP AAV Rel).|DB:NothingInsideFilter ## 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FRwh P1/P1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FRwh_ExistingBlank()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FRwh>P1</FRwh></Row><Row><Id>2</Id><FRwh></FRwh></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FRwh=P1; 2; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FRwh P1/P1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, V.FRwh /, BI 2::0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FRwh_FilteredOut()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FRwh>P1</FRwh></Row><Row><Id>2</Id><FRwh>B1</FRwh></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'error The field FRwh of table XP AAV Row contains a value (B1) that cannot be found in the related table (XP AAV Rel).|DB:NothingInsideFilter ## 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FRwh P1/P1, BI 1::0, T.Insert 1, AI, Init, V.Id 2, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_Absent()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, V.Id 1, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FTim_BlankSpace()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FTim> </FTim></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''FTim'' element is invalid - The value '' '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9; ## Init, V.Id 1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETypesPlain_FTim_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(59483, '<Root><Row><Id>1</Id><FTim /></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTim=00:00:00; 9 FTxt=s FInt=9; ## Init, V.Id 1, V.FTim 00:00:00/00:00:00, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

}

codeunit 59455 "XP AAV Port Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        FixtureCleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    var
        Row: Record "XP AAV Row";
        Rel: Record "XP AAV Rel";
    begin
        FixtureCleanup.Initialize();
        Rel.DeleteAll();
        Rel.Code := 'P1';
        Rel.Insert();
        Rel.Code := 'P2';
        Rel.Insert();
        Rel.Code := 'B1';
        Rel.Blocked := true;
        Rel.Insert();
        Row.DeleteAll();
        Row.Id := 9;
        Row.FTxt := 's';
        Row.FInt := 9;
        Row.Insert();
        Commit();
    end;

    local procedure Rows() Result: Text
    var
        Row: Record "XP AAV Row";
        RecRef: RecordRef;
        i: Integer;
    begin
        if Row.FindSet() then
            repeat
                RecRef.GetTable(Row);
                Result += Format(Row.Id);
                for i := 2 to 23 do
                    if not (Format(RecRef.Field(i).Value, 0, 9) in ['', '0', 'false', 'P0DT0H0M0.0S', '{00000000-0000-0000-0000-000000000000}']) then
                        Result += ' ' + RecRef.Field(i).Name + '=' + Format(RecRef.Field(i).Value, 0, 9);
                Result += '; ';
            until Row.Next() = 0;
    end;

    // One import: outcome ## committed rows ## trace. Row 9 stands in the table before every import.
    local procedure Import(Port: Integer; Doc: Text; Mode: Integer; FieldName: Text; Route: Integer): Text
    var
        Log: Codeunit "XP AAV Log";
        Outcome: Text;
    begin
        Log.Reset(Port, Doc, Mode, FieldName, Route);
        ClearLastError();
        if Codeunit.Run(Codeunit::"XP AAV Runner") then
            Outcome := 'ok'
        else
            Outcome := 'error ' + GetLastErrorText() + '|' + GetLastErrorCode();
        exit(Outcome + ' ## ' + Rows() + '## ' + Log.Get());
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt></FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt , V.FTxt /, A.FInt 1, V.FInt 1/1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt></FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 0, V.FInt 0/0, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 2/2, BI 1:n1:2, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=seven FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:seven:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TwoRows_TextTriggerError()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 3, 'FTxt', 0));
        Observer.Expect('import', 'error trigger error|Dialog ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TwoRows_IntegerTriggerError()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 3, 'FInt', 0));
        Observer.Expect('import', 'error trigger error|Dialog ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TwoRows_TextSkip()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 4, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TwoRows_IntegerSkip()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 4, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TwoRows_IntegerBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 5, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TwoRows_TextTriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 6, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TwoRows_IntegerTriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 6, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=2; 2 FTxt=m1 FInt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 2/1, V.FInt 2/2, BI 1:n1:2, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 2/5, V.FInt 2/2, BI 2:m1:2, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TwoRows_TextTriggerClears()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 7, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt /, A.FInt 1, V.FInt 1/1, BI 1::1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt /, A.FInt 5, V.FInt 5/5, BI 2::5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TwoRows_IntegerTriggerClears()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 7, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=m1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 0/0, BI 1:n1:0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 0/0, BI 2:m1:0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TwoRows_TextQuit()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 8, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TwoRows_IntegerQuit()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 8, 'FInt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TwoRows_TextBreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 9, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TwoRows_IntegerBreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 9, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TwoRows_TextValidateError()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 20, 'FTxt', 0));
        Observer.Expect('import', 'error validate error|Dialog ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TwoRows_IntegerValidateError()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 20, 'FInt', 0));
        Observer.Expect('import', 'error validate error|Dialog ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TwoRows_TextValidateSetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 21, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=own FInt=1; 2 FTxt=own FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:own:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:own:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TwoRows_IntegerValidateSetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 21, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=55; 2 FTxt=m1 FInt=55; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:55, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:55, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TwoRows_TextValidateSetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 22, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TwoRows_IntegerValidateSetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 22, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=oth FInt=1; 2 FTxt=oth FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:oth:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:oth:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_Existing_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>9</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'error The record in table XP AAV Row already exists. Identification fields and values: Id=''9''|DB:RecordExists ## 9 FTxt=s FInt=9; ## Init, A.Id 9, V.Id 9, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 9:n1:1, T.Insert 9, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_Existing_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>9</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'error The record in table XP AAV Row already exists. Identification fields and values: Id=''9''|DB:RecordExists ## 9 FTxt=s FInt=9; ## Init, A.Id 9, V.Id 9, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 9:n2:1, T.Insert 9, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_Existing_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>9</Id><FTxt></FTxt><FInt></FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'error The record in table XP AAV Row already exists. Identification fields and values: Id=''9''|DB:RecordExists ## 9 FTxt=s FInt=9; ## Init, A.Id 9, V.Id 9, A.FTxt , V.FTxt /, A.FInt 0, V.FInt 0/0, BI 9::0, T.Insert 9, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_Existing_SameValue()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>9</Id><FTxt>s</FTxt><FInt>9</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'error The record in table XP AAV Row already exists. Identification fields and values: Id=''9''|DB:RecordExists ## 9 FTxt=s FInt=9; ## Init, A.Id 9, V.Id 9, A.FTxt s, V.FTxt s/s, A.FInt 9, V.FInt 9/9, BI 9:s:9, T.Insert 9, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_BlankSpace()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt> </FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt , V.FTxt /, A.FInt 1, V.FInt 1/1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TextTooLong()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx</FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'error The length of the string is 51, but it must be less than or equal to 50 characters. Value: xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx|StringLengthExceeded ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_IntegerNotANumber()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>abc</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'error The value "abc" can''t be evaluated into type Integer.|Evaluate ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_Variable_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 0, 'FTxt', 1));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_Variable_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 1, 'FTxt', 1));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_Variable_TextValidateError()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 20, 'FTxt', 1));
        Observer.Expect('import', 'error validate error|Dialog ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_Variable_TextTriggerError()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 3, 'FTxt', 1));
        Observer.Expect('import', 'error trigger error|Dialog ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_ResultUsed_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 0, 'FTxt', 2));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_ResultUsed_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 1, 'FTxt', 2));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_ResultUsed_TextValidateError()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 20, 'FTxt', 2));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, returned false, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_ResultUsed_TextTriggerError()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 3, 'FTxt', 2));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, returned false, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_RecordArgument_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 0, 'FTxt', 3));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_RecordArgument_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 1, 'FTxt', 3));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_RecordArgument_TextValidateError()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 20, 'FTxt', 3));
        Observer.Expect('import', 'error validate error|Dialog ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_RecordArgument_TextTriggerError()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 3, 'FTxt', 3));
        Observer.Expect('import', 'error trigger error|Dialog ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59459, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENo_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59459, '<Root><Row><Id>1</Id><FTxt></FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt , A.FInt 1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENo_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59459, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt></FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, A.FInt 0, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENo_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59459, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, A.FInt 1, BI 1:n2:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENo_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59459, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:2, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENo_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59459, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENo_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59459, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=seven FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, A.FInt 1, BI 1:seven:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENo_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59459, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, A.FInt 1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, A.FInt 5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENo_TwoRows_TextSkip()
    begin
        Initialize();
        Observer.Observe('import', Import(59459, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 4, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, A.FInt 5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENo_TwoRows_TextTriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59459, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 6, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n1, A.FInt 1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/m1, A.FInt 5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENo_TwoRows_TextQuit()
    begin
        Initialize();
        Observer.Observe('import', Import(59459, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 8, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EYes_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59460, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EYes_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59460, '<Root><Row><Id>1</Id><FTxt></FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt , V.FTxt /, A.FInt 1, V.FInt 1/1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EYes_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59460, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt></FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 0, V.FInt 0/0, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EYes_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59460, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EYes_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59460, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 2/2, BI 1:n1:2, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EYes_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59460, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EYes_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59460, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=seven FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:seven:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EYes_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59460, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EYes_TwoRows_TextSkip()
    begin
        Initialize();
        Observer.Observe('import', Import(59460, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 4, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EYes_TwoRows_TextTriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59460, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 6, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EYes_TwoRows_TextQuit()
    begin
        Initialize();
        Observer.Observe('import', Import(59460, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 8, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfv_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59461, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfv_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59461, '<Root><Row><Id>1</Id><FTxt></FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt , A.FInt 1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfv_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59461, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt></FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 0, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfv_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59461, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n2:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfv_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59461, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:2, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfv_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59461, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfv_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59461, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=seven FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:seven:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfv_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59461, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, A.FTxt m1, A.FInt 5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvYes_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59462, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvYes_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59462, '<Root><Row><Id>1</Id><FTxt></FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt , V.FTxt /, A.FInt 1, V.FInt 1/1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvYes_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59462, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt></FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 0, V.FInt 0/0, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvYes_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59462, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvYes_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59462, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 2/2, BI 1:n1:2, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvYes_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59462, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvYes_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59462, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=seven FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:seven:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvYes_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59462, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, A.FTxt m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvYes_TwoRows_TextSkip()
    begin
        Initialize();
        Observer.Observe('import', Import(59462, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 4, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvYes_TwoRows_TextTriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59462, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 6, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n2/n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, A.FTxt m1, V.FTxt n2/m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvYes_TwoRows_TextQuit()
    begin
        Initialize();
        Observer.Observe('import', Import(59462, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 8, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvNo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59463, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvNo_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59463, '<Root><Row><Id>1</Id><FTxt></FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt , A.FInt 1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvNo_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59463, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt></FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 0, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvNo_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59463, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n2:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvNo_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59463, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:2, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvNo_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59463, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvNo_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59463, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=seven FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:seven:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvNo_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59463, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, A.FTxt m1, A.FInt 5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvNo_TwoRows_TextSkip()
    begin
        Initialize();
        Observer.Observe('import', Import(59463, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 4, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, A.FTxt m1, A.FInt 5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvNo_TwoRows_TextTriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59463, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 6, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n2/n1, A.FInt 1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, A.FTxt m1, V.FTxt n2/m1, A.FInt 5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvNo_TwoRows_TextQuit()
    begin
        Initialize();
        Observer.Observe('import', Import(59463, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 8, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETemp_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59464, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETemp_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59464, '<Root><Row><Id>1</Id><FTxt></FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt , A.FInt 1, BI 1::1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETemp_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59464, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt></FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 0, BI 1:n1:0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETemp_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59464, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n2:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETemp_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59464, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETemp_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59464, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETemp_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59464, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:seven:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETemp_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59464, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n2:1, AI, Init, A.Id 2, A.FTxt m1, A.FInt 5, BI 2:n2:5, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETemp_TwoRows_TextSkip()
    begin
        Initialize();
        Observer.Observe('import', Import(59464, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 4, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, AI, Init, A.Id 2, A.FTxt m1, A.FInt 5, BI 2:m1:5, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETemp_TwoRows_TextTriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59464, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 6, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n2/n1, A.FInt 1, BI 1:n2:1, AI, Init, A.Id 2, A.FTxt m1, V.FTxt n2/m1, A.FInt 5, BI 2:n2:5, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETemp_TwoRows_TextQuit()
    begin
        Initialize();
        Observer.Observe('import', Import(59464, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 8, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETempYes_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59465, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETempYes_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59465, '<Root><Row><Id>1</Id><FTxt></FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt , A.FInt 1, BI 1::1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETempYes_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59465, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt></FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 0, BI 1:n1:0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETempYes_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59465, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n2:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETempYes_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59465, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETempYes_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59465, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETempYes_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59465, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:seven:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETempYes_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59465, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n2:1, AI, Init, A.Id 2, A.FTxt m1, A.FInt 5, BI 2:n2:5, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETempYes_TwoRows_TextSkip()
    begin
        Initialize();
        Observer.Observe('import', Import(59465, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 4, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, AI, Init, A.Id 2, A.FTxt m1, A.FInt 5, BI 2:m1:5, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETempYes_TwoRows_TextTriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59465, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 6, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n2/n1, A.FInt 1, BI 1:n2:1, AI, Init, A.Id 2, A.FTxt m1, V.FTxt n2/m1, A.FInt 5, BI 2:n2:5, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETempYes_TwoRows_TextQuit()
    begin
        Initialize();
        Observer.Observe('import', Import(59465, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 8, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EReplace_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59466, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EReplace_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59466, '<Root><Row><Id>1</Id><FTxt></FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt , V.FTxt /, A.FInt 1, V.FInt 1/1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EReplace_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59466, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt></FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 0, V.FInt 0/0, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EReplace_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59466, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EReplace_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59466, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 2/2, BI 1:n1:2, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EReplace_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59466, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EReplace_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59466, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=seven FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:seven:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EReplace_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59466, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EReplace_TwoRows_TextSkip()
    begin
        Initialize();
        Observer.Observe('import', Import(59466, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 4, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EReplace_TwoRows_TextTriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59466, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 6, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EReplace_TwoRows_TextQuit()
    begin
        Initialize();
        Observer.Observe('import', Import(59466, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 8, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EReplace_Existing_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59466, '<Root><Row><Id>9</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1; ## Init, A.Id 9, V.Id 9, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BM 9:n1:1, T.Modify 9, AM, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EReplace_Existing_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59466, '<Root><Row><Id>9</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=n2 FInt=1; ## Init, A.Id 9, V.Id 9, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BM 9:n2:1, T.Modify 9, AM, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EReplace_Existing_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59466, '<Root><Row><Id>9</Id><FTxt></FTxt><FInt></FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9; ## Init, A.Id 9, V.Id 9, A.FTxt , V.FTxt /, A.FInt 0, V.FInt 0/0, BM 9::0, T.Modify 9, AM, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EReplace_Existing_SameValue()
    begin
        Initialize();
        Observer.Observe('import', Import(59466, '<Root><Row><Id>9</Id><FTxt>s</FTxt><FInt>9</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 9, V.Id 9, A.FTxt s, V.FTxt s/s, A.FInt 9, V.FInt 9/9, BM 9:s:9, T.Modify 9, AM, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EUpdate_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59467, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EUpdate_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59467, '<Root><Row><Id>1</Id><FTxt></FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt , V.FTxt /, A.FInt 1, V.FInt 1/1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EUpdate_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59467, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt></FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 0, V.FInt 0/0, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EUpdate_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59467, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EUpdate_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59467, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 2/2, BI 1:n1:2, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EUpdate_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59467, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EUpdate_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59467, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=seven FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:seven:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EUpdate_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59467, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EUpdate_Existing_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59467, '<Root><Row><Id>9</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1; ## Init, A.Id 9, V.Id 9, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BM 9:n1:1, T.Modify 9, AM, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EUpdate_Existing_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59467, '<Root><Row><Id>9</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=n2 FInt=1; ## Init, A.Id 9, V.Id 9, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BM 9:n2:1, T.Modify 9, AM, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EUpdate_Existing_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59467, '<Root><Row><Id>9</Id><FTxt></FTxt><FInt></FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9; ## Init, A.Id 9, V.Id 9, A.FTxt , V.FTxt /, A.FInt 0, V.FInt 0/0, BM 9::0, T.Modify 9, AM, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EUpdate_Existing_SameValue()
    begin
        Initialize();
        Observer.Observe('import', Import(59467, '<Root><Row><Id>9</Id><FTxt>s</FTxt><FInt>9</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 9, V.Id 9, A.FTxt s, V.FTxt s/s, A.FInt 9, V.FInt 9/9, BM 9:s:9, T.Modify 9, AM, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENoSave_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59468, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENoSave_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59468, '<Root><Row><Id>1</Id><FTxt></FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt , V.FTxt /, A.FInt 1, V.FInt 1/1, BI 1::1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENoSave_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59468, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt></FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 0, V.FInt 0/0, BI 1:n1:0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENoSave_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59468, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENoSave_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59468, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 2/2, BI 1:n1:2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENoSave_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59468, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENoSave_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59468, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:seven:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENoSave_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59468, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENoSave_TwoRows_TextSkip()
    begin
        Initialize();
        Observer.Observe('import', Import(59468, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 4, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENoSave_TwoRows_TextTriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59468, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 6, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENoSave_TwoRows_TextQuit()
    begin
        Initialize();
        Observer.Observe('import', Import(59468, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 8, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FInt 1, V.FInt 1/1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 2/2, BI 1:n1:2, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=seven FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:seven:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TwoRows_TextTriggerError()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 3, 'FTxt', 0));
        Observer.Expect('import', 'error trigger error|Dialog ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TwoRows_IntegerTriggerError()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 3, 'FInt', 0));
        Observer.Expect('import', 'error trigger error|Dialog ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TwoRows_TextSkip()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 4, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TwoRows_IntegerSkip()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 4, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TwoRows_IntegerBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 5, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TwoRows_TextTriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 6, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TwoRows_IntegerTriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 6, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=2; 2 FTxt=m1 FInt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 2/1, V.FInt 2/2, BI 1:n1:2, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 2/5, V.FInt 2/2, BI 2:m1:2, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TwoRows_TextTriggerClears()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 7, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt /, A.FInt 1, V.FInt 1/1, BI 1::1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt /, A.FInt 5, V.FInt 5/5, BI 2::5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TwoRows_IntegerTriggerClears()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 7, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=m1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 0/0, BI 1:n1:0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 0/0, BI 2:m1:0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TwoRows_TextQuit()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 8, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TwoRows_IntegerQuit()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 8, 'FInt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TwoRows_TextBreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 9, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TwoRows_IntegerBreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 9, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TwoRows_TextValidateError()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 20, 'FTxt', 0));
        Observer.Expect('import', 'error validate error|Dialog ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TwoRows_IntegerValidateError()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 20, 'FInt', 0));
        Observer.Expect('import', 'error validate error|Dialog ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TwoRows_TextValidateSetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 21, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=own FInt=1; 2 FTxt=own FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:own:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:own:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TwoRows_IntegerValidateSetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 21, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=55; 2 FTxt=m1 FInt=55; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:55, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:55, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TwoRows_TextValidateSetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 22, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TwoRows_IntegerValidateSetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 22, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=oth FInt=1; 2 FTxt=oth FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:oth:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:oth:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_Existing_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="9" FTxt="n1" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'error The record in table XP AAV Row already exists. Identification fields and values: Id=''9''|DB:RecordExists ## 9 FTxt=s FInt=9; ## Init, A.Id 9, V.Id 9, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 9:n1:1, T.Insert 9, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_Existing_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="9" FTxt="n1" FInt="1" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'error The record in table XP AAV Row already exists. Identification fields and values: Id=''9''|DB:RecordExists ## 9 FTxt=s FInt=9; ## Init, A.Id 9, V.Id 9, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 9:n2:1, T.Insert 9, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_Existing_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="9" FTxt="" FInt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'error The record in table XP AAV Row already exists. Identification fields and values: Id=''9''|DB:RecordExists ## 9 FTxt=s FInt=9; ## Init, A.Id 9, V.Id 9, BI 9::0, T.Insert 9, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_Existing_SameValue()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="9" FTxt="s" FInt="9" /></Root>', 0, '', 0));
        Observer.Expect('import', 'error The record in table XP AAV Row already exists. Identification fields and values: Id=''9''|DB:RecordExists ## 9 FTxt=s FInt=9; ## Init, A.Id 9, V.Id 9, A.FTxt s, V.FTxt s/s, A.FInt 9, V.FInt 9/9, BI 9:s:9, T.Insert 9, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_Mixed_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59482, '<Root><Row FTxt="n1"><Id>1</Id><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.FTxt n1, V.FTxt n1/n1, A.Id 1, V.Id 1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_Mixed_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59482, '<Root><Row FTxt=""><Id>1</Id><FInt></FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FInt 0, V.FInt 0/0, BI 1::0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_Mixed_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59482, '<Root><Row FTxt="n1"><Id>1</Id><FInt>1</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 9 FTxt=s FInt=9; ## Init, A.FTxt n1, V.FTxt n2/n2, A.Id 1, V.Id 1, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_Mixed_TextBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59482, '<Root><Row FTxt="n1"><Id>1</Id><FInt>1</FInt></Row></Root>', 5, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.FTxt n1, V.FTxt n1/n1, A.Id 1, V.Id 1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_BlankSpace()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt=" " FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FInt 1, V.FInt 1/1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59470, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANo_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59470, '<Root><Row Id="1" FTxt="" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FInt 1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANo_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59470, '<Root><Row Id="1" FTxt="n1" FInt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANo_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59470, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, A.FInt 1, BI 1:n2:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANo_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59470, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:2, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANo_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59470, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANo_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59470, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=seven FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, A.FInt 1, BI 1:seven:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANo_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59470, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, A.FInt 1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, A.FInt 5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANo_TwoRows_TextSkip()
    begin
        Initialize();
        Observer.Observe('import', Import(59470, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 4, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, A.FInt 5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANo_TwoRows_TextTriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59470, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 6, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n1, A.FInt 1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/m1, A.FInt 5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANo_TwoRows_TextQuit()
    begin
        Initialize();
        Observer.Observe('import', Import(59470, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 8, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AYes_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59471, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AYes_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59471, '<Root><Row Id="1" FTxt="" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FInt 1, V.FInt 1/1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AYes_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59471, '<Root><Row Id="1" FTxt="n1" FInt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AYes_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59471, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AYes_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59471, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 2/2, BI 1:n1:2, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AYes_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59471, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AYes_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59471, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=seven FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:seven:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AYes_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59471, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AYes_TwoRows_TextSkip()
    begin
        Initialize();
        Observer.Observe('import', Import(59471, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 4, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AYes_TwoRows_TextTriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59471, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 6, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AYes_TwoRows_TextQuit()
    begin
        Initialize();
        Observer.Observe('import', Import(59471, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 8, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfv_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59472, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfv_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59472, '<Root><Row Id="1" FTxt="" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FInt 1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfv_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59472, '<Root><Row Id="1" FTxt="n1" FInt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfv_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59472, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n2:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfv_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59472, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:2, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfv_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59472, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfv_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59472, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=seven FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:seven:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfv_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59472, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, A.FTxt m1, A.FInt 5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvYes_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59473, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvYes_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59473, '<Root><Row Id="1" FTxt="" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FInt 1, V.FInt 1/1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvYes_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59473, '<Root><Row Id="1" FTxt="n1" FInt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n1/n1, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvYes_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59473, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvYes_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59473, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 2/2, BI 1:n1:2, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvYes_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59473, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvYes_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59473, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=seven FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:seven:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvYes_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59473, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, A.FTxt m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvYes_TwoRows_TextSkip()
    begin
        Initialize();
        Observer.Observe('import', Import(59473, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 4, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvYes_TwoRows_TextTriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59473, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 6, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n2/n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, A.FTxt m1, V.FTxt n2/m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvYes_TwoRows_TextQuit()
    begin
        Initialize();
        Observer.Observe('import', Import(59473, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 8, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvNo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59474, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvNo_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59474, '<Root><Row Id="1" FTxt="" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FInt 1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvNo_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59474, '<Root><Row Id="1" FTxt="n1" FInt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvNo_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59474, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n2:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvNo_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59474, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:2, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvNo_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59474, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvNo_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59474, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=seven FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:seven:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvNo_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59474, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, A.FTxt m1, A.FInt 5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvNo_TwoRows_TextSkip()
    begin
        Initialize();
        Observer.Observe('import', Import(59474, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 4, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, A.FTxt m1, A.FInt 5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvNo_TwoRows_TextTriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59474, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 6, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n2/n1, A.FInt 1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, A.FTxt m1, V.FTxt n2/m1, A.FInt 5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvNo_TwoRows_TextQuit()
    begin
        Initialize();
        Observer.Observe('import', Import(59474, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 8, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATemp_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59475, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATemp_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59475, '<Root><Row Id="1" FTxt="" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FInt 1, BI 1::1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATemp_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59475, '<Root><Row Id="1" FTxt="n1" FInt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, BI 1:n1:0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATemp_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59475, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n2:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATemp_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59475, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATemp_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59475, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATemp_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59475, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:seven:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATemp_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59475, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n2:1, AI, Init, A.Id 2, A.FTxt m1, A.FInt 5, BI 2:n2:5, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATemp_TwoRows_TextSkip()
    begin
        Initialize();
        Observer.Observe('import', Import(59475, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 4, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, AI, Init, A.Id 2, A.FTxt m1, A.FInt 5, BI 2:m1:5, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATemp_TwoRows_TextTriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59475, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 6, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n2/n1, A.FInt 1, BI 1:n2:1, AI, Init, A.Id 2, A.FTxt m1, V.FTxt n2/m1, A.FInt 5, BI 2:n2:5, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATemp_TwoRows_TextQuit()
    begin
        Initialize();
        Observer.Observe('import', Import(59475, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 8, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATempYes_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59476, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATempYes_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59476, '<Root><Row Id="1" FTxt="" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FInt 1, BI 1::1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATempYes_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59476, '<Root><Row Id="1" FTxt="n1" FInt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, BI 1:n1:0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATempYes_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59476, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n2:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATempYes_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59476, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATempYes_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59476, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATempYes_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59476, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:seven:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATempYes_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59476, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n2:1, AI, Init, A.Id 2, A.FTxt m1, A.FInt 5, BI 2:n2:5, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATempYes_TwoRows_TextSkip()
    begin
        Initialize();
        Observer.Observe('import', Import(59476, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 4, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, A.FInt 1, BI 1:n1:1, AI, Init, A.Id 2, A.FTxt m1, A.FInt 5, BI 2:m1:5, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATempYes_TwoRows_TextTriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59476, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 6, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n2/n1, A.FInt 1, BI 1:n2:1, AI, Init, A.Id 2, A.FTxt m1, V.FTxt n2/m1, A.FInt 5, BI 2:n2:5, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATempYes_TwoRows_TextQuit()
    begin
        Initialize();
        Observer.Observe('import', Import(59476, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 8, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AReplace_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59477, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AReplace_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59477, '<Root><Row Id="1" FTxt="" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FInt 1, V.FInt 1/1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AReplace_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59477, '<Root><Row Id="1" FTxt="n1" FInt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AReplace_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59477, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AReplace_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59477, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 2/2, BI 1:n1:2, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AReplace_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59477, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AReplace_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59477, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=seven FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:seven:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AReplace_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59477, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AReplace_TwoRows_TextSkip()
    begin
        Initialize();
        Observer.Observe('import', Import(59477, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 4, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AReplace_TwoRows_TextTriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59477, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 6, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AReplace_TwoRows_TextQuit()
    begin
        Initialize();
        Observer.Observe('import', Import(59477, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 8, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AReplace_Existing_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59477, '<Root><Row Id="9" FTxt="n1" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1; ## Init, A.Id 9, V.Id 9, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BM 9:n1:1, T.Modify 9, AM, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AReplace_Existing_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59477, '<Root><Row Id="9" FTxt="n1" FInt="1" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=n2 FInt=1; ## Init, A.Id 9, V.Id 9, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BM 9:n2:1, T.Modify 9, AM, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AReplace_Existing_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59477, '<Root><Row Id="9" FTxt="" FInt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9; ## Init, A.Id 9, V.Id 9, BM 9::0, T.Modify 9, AM, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AReplace_Existing_SameValue()
    begin
        Initialize();
        Observer.Observe('import', Import(59477, '<Root><Row Id="9" FTxt="s" FInt="9" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 9, V.Id 9, A.FTxt s, V.FTxt s/s, A.FInt 9, V.FInt 9/9, BM 9:s:9, T.Modify 9, AM, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AUpdate_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59478, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AUpdate_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59478, '<Root><Row Id="1" FTxt="" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FInt 1, V.FInt 1/1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AUpdate_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59478, '<Root><Row Id="1" FTxt="n1" FInt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AUpdate_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59478, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AUpdate_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59478, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 2/2, BI 1:n1:2, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AUpdate_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59478, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AUpdate_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59478, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=seven FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:seven:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AUpdate_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59478, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANoSave_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59479, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANoSave_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59479, '<Root><Row Id="1" FTxt="" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FInt 1, V.FInt 1/1, BI 1::1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANoSave_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59479, '<Root><Row Id="1" FTxt="n1" FInt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, BI 1:n1:0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANoSave_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59479, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANoSave_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59479, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 2/2, BI 1:n1:2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANoSave_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59479, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANoSave_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59479, '<Root><Row Id="1" FTxt="n1" FInt="1" /></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:seven:1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANoSave_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59479, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANoSave_TwoRows_TextSkip()
    begin
        Initialize();
        Observer.Observe('import', Import(59479, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 4, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, BI 2:m1:5, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANoSave_TwoRows_TextTriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59479, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 6, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANoSave_TwoRows_TextQuit()
    begin
        Initialize();
        Observer.Observe('import', Import(59479, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 8, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EImport_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59480, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EImport_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59480, '<Root><Row><Id>1</Id><FTxt></FTxt><FInt>1</FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt , V.FTxt /, A.FInt 1, V.FInt 1/1, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EImport_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59480, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt></FInt></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 0, V.FInt 0/0, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EImport_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59480, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EImport_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59480, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=2; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 2/2, BI 1:n1:2, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EImport_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59480, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EImport_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59480, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=seven FInt=1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BI 1:seven:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EImport_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59480, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EKid_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59481, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt><Kid><Id>51</Id><FTxt>k1</FTxt></Kid></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; 51 FTxt=k1; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, V.Id 51, A.FTxt k1, V.FTxt k1/k1, T.Insert 51, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EKid_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(59481, '<Root><Row><Id>1</Id><FTxt></FTxt><FInt>1</FInt><Kid><Id>51</Id><FTxt>k1</FTxt></Kid></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 9 FTxt=s FInt=9; 51 FTxt=k1; ## Init, A.Id 1, V.Id 1, A.FTxt , V.FTxt /, A.FInt 1, V.FInt 1/1, V.Id 51, A.FTxt k1, V.FTxt k1/k1, T.Insert 51, BI 1::1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EKid_BlankInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59481, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt></FInt><Kid><Id>51</Id><FTxt>k1</FTxt></Kid></Row></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9; 51 FTxt=k1; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 0, V.FInt 0/0, V.Id 51, A.FTxt k1, V.FTxt k1/k1, T.Insert 51, BI 1:n1:0, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EKid_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59481, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt><Kid><Id>51</Id><FTxt>k1</FTxt></Kid></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 9 FTxt=s FInt=9; 51 FTxt=n2; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, V.Id 51, A.FTxt k1, V.FTxt n2/n2, T.Insert 51, BI 1:n2:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EKid_IntegerTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59481, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt><Kid><Id>51</Id><FTxt>k1</FTxt></Kid></Row></Root>', 1, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=2; 9 FTxt=s FInt=9; 51 FTxt=k1; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 2/2, V.Id 51, A.FTxt k1, V.FTxt k1/k1, T.Insert 51, BI 1:n1:2, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EKid_TextTriggerSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(59481, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt><Kid><Id>51</Id><FTxt>k1</FTxt></Kid></Row></Root>', 2, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 9 FTxt=s FInt=9; 51 FTxt=k1 FInt=77; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, V.Id 51, A.FTxt k1, V.FTxt k1/k1, T.Insert 51, BI 1:n1:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EKid_IntegerTriggerSetsText()
    begin
        Initialize();
        Observer.Observe('import', Import(59481, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt><Kid><Id>51</Id><FTxt>k1</FTxt></Kid></Row></Root>', 2, 'FInt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=seven FInt=1; 9 FTxt=s FInt=9; 51 FTxt=k1; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, V.Id 51, A.FTxt k1, V.FTxt k1/k1, T.Insert 51, BI 1:seven:1, T.Insert 1, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EKid_TwoRows_TriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59481, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt><Kid><Id>51</Id><FTxt>k1</FTxt></Kid></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt><Kid><Id>52</Id><FTxt>k2</FTxt></Kid></Row></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; 51 FTxt=n2; 52 FTxt=n2; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, V.Id 51, A.FTxt k1, V.FTxt n2/n2, T.Insert 51, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, V.Id 52, A.FTxt k2, V.FTxt n2/n2, T.Insert 52, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EKid_TwoRows_TextTriggerError()
    begin
        Initialize();
        Observer.Observe('import', Import(59481, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt><Kid><Id>51</Id><FTxt>k1</FTxt></Kid></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt><Kid><Id>52</Id><FTxt>k2</FTxt></Kid></Row></Root>', 3, 'FTxt', 0));
        Observer.Expect('import', 'error trigger error|Dialog ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EKid_TwoRows_TextSkip()
    begin
        Initialize();
        Observer.Observe('import', Import(59481, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt><Kid><Id>51</Id><FTxt>k1</FTxt></Kid></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt><Kid><Id>52</Id><FTxt>k2</FTxt></Kid></Row></Root>', 4, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; 51 FTxt=k1; 52 FTxt=k2; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, V.Id 51, A.FTxt k1, V.FTxt k1/k1, T.Insert 51, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, V.Id 52, A.FTxt k2, V.FTxt k2/k2, T.Insert 52, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EKid_TwoRows_TextTriggerValidates()
    begin
        Initialize();
        Observer.Observe('import', Import(59481, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt><Kid><Id>51</Id><FTxt>k1</FTxt></Kid></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt><Kid><Id>52</Id><FTxt>k2</FTxt></Kid></Row></Root>', 6, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=1; 2 FTxt=n2 FInt=5; 9 FTxt=s FInt=9; 51 FTxt=n2; 52 FTxt=n2; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n2/n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, V.Id 51, A.FTxt k1, V.FTxt n2/k1, V.FTxt n2/n2, T.Insert 51, BI 1:n2:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt n2/m1, V.FTxt n2/n2, A.FInt 5, V.FInt 5/5, V.Id 52, A.FTxt k2, V.FTxt n2/k2, V.FTxt n2/n2, T.Insert 52, BI 2:n2:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EKid_TwoRows_TextTriggerClears()
    begin
        Initialize();
        Observer.Observe('import', Import(59481, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt><Kid><Id>51</Id><FTxt>k1</FTxt></Kid></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt><Kid><Id>52</Id><FTxt>k2</FTxt></Kid></Row></Root>', 7, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FInt=1; 2 FInt=5; 9 FTxt=s FInt=9; 51; 52; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt /, A.FInt 1, V.FInt 1/1, V.Id 51, A.FTxt k1, V.FTxt /, T.Insert 51, BI 1::1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt /, A.FInt 5, V.FInt 5/5, V.Id 52, A.FTxt k2, V.FTxt /, T.Insert 52, BI 2::5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EKid_TwoRows_TextQuit()
    begin
        Initialize();
        Observer.Observe('import', Import(59481, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt><Kid><Id>51</Id><FTxt>k1</FTxt></Kid></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt><Kid><Id>52</Id><FTxt>k2</FTxt></Kid></Row></Root>', 8, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EKid_TwoRows_TextBreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(59481, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt><Kid><Id>51</Id><FTxt>k1</FTxt></Kid></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt><Kid><Id>52</Id><FTxt>k2</FTxt></Kid></Row></Root>', 9, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; 51 FTxt=k1; 52 FTxt=k2; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, V.Id 51, A.FTxt k1, V.FTxt k1/k1, T.Insert 51, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, V.Id 52, A.FTxt k2, V.FTxt k2/k2, T.Insert 52, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EKid_TwoRows_TextValidateError()
    begin
        Initialize();
        Observer.Observe('import', Import(59481, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt><Kid><Id>51</Id><FTxt>k1</FTxt></Kid></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt><Kid><Id>52</Id><FTxt>k2</FTxt></Kid></Row></Root>', 20, 'FTxt', 0));
        Observer.Expect('import', 'error validate error|Dialog ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EKid_TwoRows_TextValidateSetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(59481, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt><Kid><Id>51</Id><FTxt>k1</FTxt></Kid></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt><Kid><Id>52</Id><FTxt>k2</FTxt></Kid></Row></Root>', 21, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=own FInt=1; 2 FTxt=own FInt=5; 9 FTxt=s FInt=9; 51 FTxt=own; 52 FTxt=own; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, V.Id 51, A.FTxt k1, V.FTxt k1/k1, T.Insert 51, BI 1:own:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, V.Id 52, A.FTxt k2, V.FTxt k2/k2, T.Insert 52, BI 2:own:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EKid_TwoRows_TextValidateSetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(59481, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt><Kid><Id>51</Id><FTxt>k1</FTxt></Kid></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt><Kid><Id>52</Id><FTxt>k2</FTxt></Kid></Row></Root>', 22, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=1; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9; 51 FTxt=k1 FInt=88; 52 FTxt=k2 FInt=88; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, V.Id 51, A.FTxt k1, V.FTxt k1/k1, T.Insert 51, BI 1:n1:1, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, A.FInt 5, V.FInt 5/5, V.Id 52, A.FTxt k2, V.FTxt k2/k2, T.Insert 52, BI 2:m1:5, T.Insert 2, AI, ');
        Observer.Verify();
    end;

}

codeunit 59456 "XP AAV Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        FixtureCleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    var
        Row: Record "XP AAV Row";
        Rel: Record "XP AAV Rel";
    begin
        FixtureCleanup.Initialize();
        Rel.DeleteAll();
        Rel.Code := 'P1';
        Rel.Insert();
        Rel.Code := 'P2';
        Rel.Insert();
        Rel.Code := 'B1';
        Rel.Blocked := true;
        Rel.Insert();
        Row.DeleteAll();
        Row.Id := 9;
        Row.FTxt := 's';
        Row.FInt := 9;
        Row.Insert();
        Commit();
    end;

    local procedure Rows() Result: Text
    var
        Row: Record "XP AAV Row";
        RecRef: RecordRef;
        i: Integer;
    begin
        if Row.FindSet() then
            repeat
                RecRef.GetTable(Row);
                Result += Format(Row.Id);
                for i := 2 to 23 do
                    if not (Format(RecRef.Field(i).Value, 0, 9) in ['', '0', 'false', 'P0DT0H0M0.0S', '{00000000-0000-0000-0000-000000000000}']) then
                        Result += ' ' + RecRef.Field(i).Name + '=' + Format(RecRef.Field(i).Value, 0, 9);
                Result += '; ';
            until Row.Next() = 0;
    end;

    // One import: outcome ## committed rows ## trace. Row 9 stands in the table before every import.
    local procedure Import(Port: Integer; Doc: Text; Mode: Integer; FieldName: Text; Route: Integer): Text
    var
        Log: Codeunit "XP AAV Log";
        Outcome: Text;
    begin
        Log.Reset(Port, Doc, Mode, FieldName, Route);
        ClearLastError();
        if Codeunit.Run(Codeunit::"XP AAV Runner") then
            Outcome := 'ok'
        else
            Outcome := 'error ' + GetLastErrorText() + '|' + GetLastErrorCode();
        exit(Outcome + ' ## ' + Rows() + '## ' + Log.Get());
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_E_TwoRows_TextBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59458, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 5, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=m1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, BI 1:n1:0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, BI 2:m1:0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENo_TwoRows_TextBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59459, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 5, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=m1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, BI 1:n1:0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, BI 2:m1:0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EYes_TwoRows_TextBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59460, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 5, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=m1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, BI 1:n1:0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, BI 2:m1:0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvYes_TwoRows_TextBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59462, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 5, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=m1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n1/n1, BI 1:n1:0, T.Insert 1, AI, Init, A.Id 2, A.FTxt m1, V.FTxt m1/m1, BI 2:m1:0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EDfvNo_TwoRows_TextBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59463, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 5, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=m1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, BI 1:n1:0, T.Insert 1, AI, Init, A.Id 2, A.FTxt m1, BI 2:m1:0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETemp_TwoRows_TextBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59464, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 5, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, BI 1:n1:0, AI, Init, A.Id 2, A.FTxt m1, BI 2:m1:0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ETempYes_TwoRows_TextBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59465, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 5, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, BI 1:n1:0, AI, Init, A.Id 2, A.FTxt m1, BI 2:m1:0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EReplace_TwoRows_TextBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59466, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 5, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=m1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, BI 1:n1:0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, BI 2:m1:0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ENoSave_TwoRows_TextBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59468, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 5, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, BI 1:n1:0, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, BI 2:m1:0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_A_TwoRows_TextBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59469, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 5, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=m1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, BI 1:n1:0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, BI 2:m1:0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANo_TwoRows_TextBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59470, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 5, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=m1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, BI 1:n1:0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, BI 2:m1:0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AYes_TwoRows_TextBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59471, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 5, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=m1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, BI 1:n1:0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, BI 2:m1:0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvYes_TwoRows_TextBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59473, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 5, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=m1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, V.FTxt n1/n1, BI 1:n1:0, T.Insert 1, AI, Init, A.Id 2, A.FTxt m1, V.FTxt m1/m1, BI 2:m1:0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ADfvNo_TwoRows_TextBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59474, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 5, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=m1; 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, BI 1:n1:0, T.Insert 1, AI, Init, A.Id 2, A.FTxt m1, BI 2:m1:0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATemp_TwoRows_TextBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59475, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 5, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, BI 1:n1:0, AI, Init, A.Id 2, A.FTxt m1, BI 2:m1:0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ATempYes_TwoRows_TextBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59476, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 5, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, A.FTxt n1, BI 1:n1:0, AI, Init, A.Id 2, A.FTxt m1, BI 2:m1:0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AReplace_TwoRows_TextBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59477, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 5, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=m1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, BI 1:n1:0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, BI 2:m1:0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AUpdate_Existing_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(59478, '<Root><Row Id="9" FTxt="n1" FInt="1" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1; ## Init, A.Id 9, V.Id 9, A.FTxt n1, V.FTxt n1/n1, A.FInt 1, V.FInt 1/1, BM 9:n1:1, T.Modify 9, AM, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AUpdate_Existing_TextTriggerSets()
    begin
        Initialize();
        Observer.Observe('import', Import(59478, '<Root><Row Id="9" FTxt="n1" FInt="1" /></Root>', 1, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=n2 FInt=1; ## Init, A.Id 9, V.Id 9, A.FTxt n1, V.FTxt n2/n2, A.FInt 1, V.FInt 1/1, BM 9:n2:1, T.Modify 9, AM, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AUpdate_Existing_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(59478, '<Root><Row Id="9" FTxt="" FInt="" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 9, V.Id 9, BM 9:s:9, T.Modify 9, AM, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_AUpdate_Existing_SameValue()
    begin
        Initialize();
        Observer.Observe('import', Import(59478, '<Root><Row Id="9" FTxt="s" FInt="9" /></Root>', 0, '', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 9, V.Id 9, A.FTxt s, V.FTxt s/s, A.FInt 9, V.FInt 9/9, BM 9:s:9, T.Modify 9, AM, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_ANoSave_TwoRows_TextBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59479, '<Root><Row Id="1" FTxt="n1" FInt="1" /><Row Id="2" FTxt="m1" FInt="5" /></Root>', 5, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, BI 1:n1:0, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, BI 2:m1:0, AI, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AfterAssignValidated_EKid_TwoRows_TextBreak()
    begin
        Initialize();
        Observer.Observe('import', Import(59481, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><FInt>1</FInt><Kid><Id>51</Id><FTxt>k1</FTxt></Kid></Row><Row><Id>2</Id><FTxt>m1</FTxt><FInt>5</FInt><Kid><Id>52</Id><FTxt>k2</FTxt></Kid></Row></Root>', 5, 'FTxt', 0));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=m1; 9 FTxt=s FInt=9; ## Init, A.Id 1, V.Id 1, A.FTxt n1, V.FTxt n1/n1, BI 1:n1:0, T.Insert 1, AI, Init, A.Id 2, V.Id 2, A.FTxt m1, V.FTxt m1/m1, BI 2:m1:0, T.Insert 2, AI, ');
        Observer.Verify();
    end;

}
