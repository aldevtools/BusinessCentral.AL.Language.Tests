// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionml-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 57010 to 57013, test codeunit 57014
// local object: the CaptionML of the table and its fields is the thing under test, so the tables are own objects (standing rule 2)
// Probe: al-runner issue 10229 (a table and fields that declare CaptionML and no Caption).
// Area: TABLES AND FIELDS WITH ONLY CaptionML, read under GlobalLanguage 1033, 1031 and 1036.
//   Tables: one with ENU and DEU entries, one with an ENU entry only, each with a second table whose field has a TableRelation to it.
//   Readers: TableCaption, RecordRef.Caption, FieldCaption (also of the key field), FieldRef.Caption, FieldError with and without a text,
//   TestField with and without a value, and the TableRelation error of Validate with a value that is not in the related table.
//   The platform texts of the errors come in the session language; the table and field captions inside them come from CaptionML.
// Facts, equal on BC 27.5, 28.5 and 29.0 (all asserted below):
// - TableCaption, RecordRef.Caption, FieldCaption, FieldRef.Caption, FieldError, TestField and the TableRelation error use the CaptionML entry of the
//   session language (1031 gives 'ML Tabelle' and 'ML Feld Kap', 1033 gives 'ML Table' and 'ML Field Cap').
// - A language without an entry (1036) and a table with an ENU entry only (under 1031) use the ENU entry, never the object name.
// - The platform text of the errors is in the session language; the captions inside it follow the rule above.
// BC versions: 27, 28, 29

table 57010 "CP ML Both"
{
    DataClassification = CustomerContent;
    CaptionML = ENU = 'ML Table', DEU = 'ML Tabelle';

    fields
    {
        field(1; "Code"; Code[20])
        {
            CaptionML = ENU = 'ML Code Cap', DEU = 'ML Code Kap';
        }
        field(2; "ML Field"; Integer)
        {
            CaptionML = ENU = 'ML Field Cap', DEU = 'ML Feld Kap';
        }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 57011 "CP ML Enu"
{
    DataClassification = CustomerContent;
    CaptionML = ENU = 'ML Enu Table';

    fields
    {
        field(1; "Code"; Code[20])
        {
            CaptionML = ENU = 'Enu Code Cap';
        }
        field(2; "ML Field"; Integer)
        {
            CaptionML = ENU = 'Enu Field Cap';
        }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 57012 "CP ML Rel Both"
{
    DataClassification = CustomerContent;
    CaptionML = ENU = 'ML Rel Table', DEU = 'ML Rel Tabelle';

    fields
    {
        field(1; "Code"; Code[20])
        {
            CaptionML = ENU = 'Rel Code Cap', DEU = 'Rel Code Kap';
        }
        field(2; "Rel Field"; Code[20])
        {
            CaptionML = ENU = 'Rel Field Cap', DEU = 'Rel Feld Kap';
            TableRelation = "CP ML Both".Code;
        }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 57013 "CP ML Rel Enu"
{
    DataClassification = CustomerContent;
    CaptionML = ENU = 'ML Rel Enu Table';

    fields
    {
        field(1; "Code"; Code[20])
        {
            CaptionML = ENU = 'Rel Enu Code Cap';
        }
        field(2; "Rel Field"; Code[20])
        {
            CaptionML = ENU = 'Rel Enu Field Cap';
            TableRelation = "CP ML Enu".Code;
        }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

codeunit 57014 "CP ML Caption Tests"
{
    Subtype = Test;

    [Test]
    procedure Ml_Both_1033()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        ObserveBoth(Observer);
        GlobalLanguage(Saved);
        Observer.Expect('language', '1033');
        Observer.Expect('TableCaption', 'ML Table');
        Observer.Expect('RecordRef.Caption', 'ML Table');
        Observer.Expect('FieldCaption', 'ML Field Cap');
        Observer.Expect('FieldCaption key', 'ML Code Cap');
        Observer.Expect('FieldRef.Caption', 'ML Field Cap');
        Observer.Expect('FieldError|text', 'ML Field Cap must not be 0 in ML Table ML Code Cap=''''.');
        Observer.Expect('FieldError|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('FieldError text|text', 'ML Field Cap custom in ML Table ML Code Cap=''''.');
        Observer.Expect('FieldError text|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('TestField value|text', 'ML Field Cap must be equal to ''5''  in ML Table: ML Code Cap=. Current value is ''0''.');
        Observer.Expect('TestField value|code', 'TestField');
        Observer.Expect('TestField|text', 'ML Field Cap must have a value in ML Table: ML Code Cap=. It cannot be zero or empty.');
        Observer.Expect('TestField|code', 'TestField');
        Observer.Expect('TableRelation|text', 'The field Rel Field Cap of table ML Rel Table contains a value (NOPE) that cannot be found in the related table (ML Table).');
        Observer.Expect('TableRelation|code', 'DB:PrimRecordNotFound');
        Observer.Expect('Rel TableCaption', 'ML Rel Table');
        Observer.Expect('Rel FieldCaption', 'Rel Field Cap');
        Observer.Verify();
    end;

    [Test]
    procedure Ml_Both_1031()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        ObserveBoth(Observer);
        GlobalLanguage(Saved);
        Observer.Expect('language', '1031');
        Observer.Expect('TableCaption', 'ML Tabelle');
        Observer.Expect('RecordRef.Caption', 'ML Tabelle');
        Observer.Expect('FieldCaption', 'ML Feld Kap');
        Observer.Expect('FieldCaption key', 'ML Code Kap');
        Observer.Expect('FieldRef.Caption', 'ML Feld Kap');
        Observer.Expect('FieldError|text', '''ML Feld Kap'' darf in ''ML Tabelle'' nicht ''0'' sein: ''ML Code Kap=''''''');
        Observer.Expect('FieldError|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('FieldError text|text', 'ML Feld Kap custom in ML Tabelle ML Code Kap=''''.');
        Observer.Expect('FieldError text|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('TestField value|text', '''ML Feld Kap'' muss in ''ML Tabelle'' gleich ''5'' sein: ''ML Code Kap=''. Der aktuelle Wert ist ''0''.');
        Observer.Expect('TestField value|code', 'TestField');
        Observer.Expect('TestField|text', '''ML Feld Kap'' muss in ''ML Tabelle'' einen Wert enthalten: ''ML Code Kap=''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('TestField|code', 'TestField');
        Observer.Expect('TableRelation|text', 'Das Feld ''Rel Feld Kap'' der Tabelle ''ML Rel Tabelle'' enthält einen Wert (NOPE), der in der zugehörigen Tabelle (ML Tabelle) nicht gefunden wurde.');
        Observer.Expect('TableRelation|code', 'DB:PrimRecordNotFound');
        Observer.Expect('Rel TableCaption', 'ML Rel Tabelle');
        Observer.Expect('Rel FieldCaption', 'Rel Feld Kap');
        Observer.Verify();
    end;

    [Test]
    procedure Ml_Both_1036()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1036);
        ObserveBoth(Observer);
        GlobalLanguage(Saved);
        Observer.Expect('language', '1036');
        Observer.Expect('TableCaption', 'ML Table');
        Observer.Expect('RecordRef.Caption', 'ML Table');
        Observer.Expect('FieldCaption', 'ML Field Cap');
        Observer.Expect('FieldCaption key', 'ML Code Cap');
        Observer.Expect('FieldRef.Caption', 'ML Field Cap');
        Observer.Expect('FieldError|text', 'ML Field Cap ne doit pas être 0 dans ML Table ML Code Cap=''''.');
        Observer.Expect('FieldError|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('FieldError text|text', 'ML Field Cap custom dans ML Table ML Code Cap=''''.');
        Observer.Expect('FieldError text|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('TestField value|text', 'ML Field Cap doit être égal à ''5'' dans ML Table: ML Code Cap=. La valeur actuelle est ''0''.');
        Observer.Expect('TestField value|code', 'TestField');
        Observer.Expect('TestField|text', 'ML Field Cap doit avoir une valeur dans ML Table: ML Code Cap=. Il ne peut pas être vide ou nul.');
        Observer.Expect('TestField|code', 'TestField');
        Observer.Expect('TableRelation|text', 'Le champ Rel Field Cap de la table ML Rel Table contient une valeur (NOPE) qui ne peut pas être trouvée dans la table (ML Table) associée.');
        Observer.Expect('TableRelation|code', 'DB:PrimRecordNotFound');
        Observer.Expect('Rel TableCaption', 'ML Rel Table');
        Observer.Expect('Rel FieldCaption', 'Rel Field Cap');
        Observer.Verify();
    end;

    [Test]
    procedure Ml_EnuOnly_1033()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        ObserveEnu(Observer);
        GlobalLanguage(Saved);
        Observer.Expect('language', '1033');
        Observer.Expect('TableCaption', 'ML Enu Table');
        Observer.Expect('RecordRef.Caption', 'ML Enu Table');
        Observer.Expect('FieldCaption', 'Enu Field Cap');
        Observer.Expect('FieldCaption key', 'Enu Code Cap');
        Observer.Expect('FieldRef.Caption', 'Enu Field Cap');
        Observer.Expect('FieldError|text', 'Enu Field Cap must not be 0 in ML Enu Table Enu Code Cap=''''.');
        Observer.Expect('FieldError|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('FieldError text|text', 'Enu Field Cap custom in ML Enu Table Enu Code Cap=''''.');
        Observer.Expect('FieldError text|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('TestField value|text', 'Enu Field Cap must be equal to ''5''  in ML Enu Table: Enu Code Cap=. Current value is ''0''.');
        Observer.Expect('TestField value|code', 'TestField');
        Observer.Expect('TestField|text', 'Enu Field Cap must have a value in ML Enu Table: Enu Code Cap=. It cannot be zero or empty.');
        Observer.Expect('TestField|code', 'TestField');
        Observer.Expect('TableRelation|text', 'The field Rel Enu Field Cap of table ML Rel Enu Table contains a value (NOPE) that cannot be found in the related table (ML Enu Table).');
        Observer.Expect('TableRelation|code', 'DB:PrimRecordNotFound');
        Observer.Expect('Rel TableCaption', 'ML Rel Enu Table');
        Observer.Expect('Rel FieldCaption', 'Rel Enu Field Cap');
        Observer.Verify();
    end;

    [Test]
    procedure Ml_EnuOnly_1031()
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        ObserveEnu(Observer);
        GlobalLanguage(Saved);
        Observer.Expect('language', '1031');
        Observer.Expect('TableCaption', 'ML Enu Table');
        Observer.Expect('RecordRef.Caption', 'ML Enu Table');
        Observer.Expect('FieldCaption', 'Enu Field Cap');
        Observer.Expect('FieldCaption key', 'Enu Code Cap');
        Observer.Expect('FieldRef.Caption', 'Enu Field Cap');
        Observer.Expect('FieldError|text', '''Enu Field Cap'' darf in ''ML Enu Table'' nicht ''0'' sein: ''Enu Code Cap=''''''');
        Observer.Expect('FieldError|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('FieldError text|text', 'Enu Field Cap custom in ML Enu Table Enu Code Cap=''''.');
        Observer.Expect('FieldError text|code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('TestField value|text', '''Enu Field Cap'' muss in ''ML Enu Table'' gleich ''5'' sein: ''Enu Code Cap=''. Der aktuelle Wert ist ''0''.');
        Observer.Expect('TestField value|code', 'TestField');
        Observer.Expect('TestField|text', '''Enu Field Cap'' muss in ''ML Enu Table'' einen Wert enthalten: ''Enu Code Cap=''. Der Wert darf nicht null oder leer sein.');
        Observer.Expect('TestField|code', 'TestField');
        Observer.Expect('TableRelation|text', 'Das Feld ''Rel Enu Field Cap'' der Tabelle ''ML Rel Enu Table'' enthält einen Wert (NOPE), der in der zugehörigen Tabelle (ML Enu Table) nicht gefunden wurde.');
        Observer.Expect('TableRelation|code', 'DB:PrimRecordNotFound');
        Observer.Expect('Rel TableCaption', 'ML Rel Enu Table');
        Observer.Expect('Rel FieldCaption', 'Rel Enu Field Cap');
        Observer.Verify();
    end;

    local procedure ObserveBoth(var Observer: Codeunit "Probe Observer")
    var
        Rec: Record "CP ML Both";
        Rel: Record "CP ML Rel Both";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        Observer.Observe('language', Format(GlobalLanguage()));
        Observer.Observe('TableCaption', Rec.TableCaption());
        RecRef.GetTable(Rec);
        Observer.Observe('RecordRef.Caption', RecRef.Caption);
        Observer.Observe('FieldCaption', Rec.FieldCaption("ML Field"));
        Observer.Observe('FieldCaption key', Rec.FieldCaption(Code));
        FldRef := RecRef.Field(2);
        Observer.Observe('FieldRef.Caption', FldRef.Caption);
        Rec.Init();
        Rec."ML Field" := 0;
        asserterror Rec.FieldError("ML Field");
        Observer.ObserveError('FieldError');
        asserterror Rec.FieldError("ML Field", 'custom');
        Observer.ObserveError('FieldError text');
        asserterror Rec.TestField("ML Field", 5);
        Observer.ObserveError('TestField value');
        asserterror Rec.TestField("ML Field");
        Observer.ObserveError('TestField');
        Rel.Init();
        Rel.Code := 'R1';
        asserterror Rel.Validate("Rel Field", 'NOPE');
        Observer.ObserveError('TableRelation');
        Observer.Observe('Rel TableCaption', Rel.TableCaption());
        Observer.Observe('Rel FieldCaption', Rel.FieldCaption("Rel Field"));
    end;

    local procedure ObserveEnu(var Observer: Codeunit "Probe Observer")
    var
        Rec: Record "CP ML Enu";
        Rel: Record "CP ML Rel Enu";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        Observer.Observe('language', Format(GlobalLanguage()));
        Observer.Observe('TableCaption', Rec.TableCaption());
        RecRef.GetTable(Rec);
        Observer.Observe('RecordRef.Caption', RecRef.Caption);
        Observer.Observe('FieldCaption', Rec.FieldCaption("ML Field"));
        Observer.Observe('FieldCaption key', Rec.FieldCaption(Code));
        FldRef := RecRef.Field(2);
        Observer.Observe('FieldRef.Caption', FldRef.Caption);
        Rec.Init();
        Rec."ML Field" := 0;
        asserterror Rec.FieldError("ML Field");
        Observer.ObserveError('FieldError');
        asserterror Rec.FieldError("ML Field", 'custom');
        Observer.ObserveError('FieldError text');
        asserterror Rec.TestField("ML Field", 5);
        Observer.ObserveError('TestField value');
        asserterror Rec.TestField("ML Field");
        Observer.ObserveError('TestField');
        Rel.Init();
        Rel.Code := 'R1';
        asserterror Rel.Validate("Rel Field", 'NOPE');
        Observer.ObserveError('TableRelation');
        Observer.Observe('Rel TableCaption', Rel.TableCaption());
        Observer.Observe('Rel FieldCaption', Rel.FieldCaption("Rel Field"));
    end;
}
