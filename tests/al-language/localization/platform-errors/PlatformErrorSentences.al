// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-globallanguage-method
// Scope: in-scope. The platform error sentences of record functions follow the session language.
// Fixtures used: Assert; tables 68984 and 68991, codeunit 68986 (this file)
// local object: the sentences name the table, its fields and a related table, so the captions have to be known.
// The objects have no translation unit: table and field captions stay the source captions while the sentence around them changes.
// The language of a sentence is the one set in the procedure that raises it or in one of its callers: each test sets it in its own body.
// Not here: dates and decimals in the sentences (they follow the format region), TestField of a field with a CaptionClass or a
// translated OptionCaption (pinned in objects/table/properties/captionclass and localization/app-xliff).
// BC versions: 27, 28, 29

// local object: the expected sentences name its captions.
table 68984 "PERR Row"
{
    Caption = 'PERR Row Cap';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { Caption = 'PERR Code Cap'; }
        field(2; Name; Text[10]) { Caption = 'PERR Name Cap'; }
        field(3; Quantity; Integer) { Caption = 'PERR Quantity Cap'; }
        field(4; Choice; Option)
        {
            Caption = 'PERR Choice Cap';
            OptionMembers = " ",Beta,Gamma;
            OptionCaption = ' ,Beta Cap,Gamma Cap';
        }
        field(5; Parent; Code[10])
        {
            Caption = 'PERR Parent Cap';
            TableRelation = "PERR Parent"."Code";
        }
    }
    keys
    {
        key(PK; "Code", Choice) { Clustered = true; }
    }
}

// local object: the related table the TableRelation sentence names.
table 68991 "PERR Parent"
{
    Caption = 'PERR Parent Table Cap';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

codeunit 68986 "PERR Sentence Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize()
    var
        Row: Record "PERR Row";
        Parent: Record "PERR Parent";
    begin
        Row.DeleteAll();
        Parent.DeleteAll();
        Row."Code" := 'A';
        Row.Quantity := 7;
        Row.Choice := Row.Choice::Beta;
        Row.Insert();
        Commit();
    end;

    // A server without a subscriber on the table buffers an Insert whose return value is not used and reports the
    // duplicate key only when the buffer is written. The read writes it, so the error is raised inside this procedure
    // with or without buffering (CI raised nothing for a bare Insert under asserterror; containers with subscribers did).
    local procedure InsertThenRead(var Row: Record "PERR Row")
    var
        Probe: Record "PERR Row";
    begin
        Row.Insert();
        Probe.FindFirst();
    end;

    local procedure Check(ErrorCode: Text; Sentence: Text; SavedLanguage: Integer)
    var
        ActualCode: Text;
        ActualText: Text;
    begin
        ActualCode := GetLastErrorCode();
        ActualText := GetLastErrorText();
        GlobalLanguage(SavedLanguage);
        Assert.AreEqual(ErrorCode, ActualCode, 'error code');
        Assert.AreEqual(Sentence, ActualText, 'error text');
    end;

    [Test]
    procedure Record_Get_MissingRow_Language1031_GermanSentence()
    // CLAIM: under 1031 a failed Get raises the German sentence, with the Option key value as its OptionCaption.
    var
        Row: Record "PERR Row";
        SavedLanguage: Integer;
    begin
        Initialize();
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1031);
        asserterror Row.Get('NOPE', Row.Choice::Gamma);
        Check('DB:RecordNotFound', '''PERR Row Cap'' ist nicht vorhanden. Identifizierende Felder und Werte: PERR Code Cap=''NOPE'',PERR Choice Cap=''Gamma Cap''', SavedLanguage);
    end;

    [Test]
    procedure Record_Get_MissingRow_Language1033_OptionKeyShowsOptionCaption()
    // CLAIM: under 1033 the sentence of a failed Get names an Option key value by its OptionCaption, not by its member name.
    var
        Row: Record "PERR Row";
        SavedLanguage: Integer;
    begin
        Initialize();
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1031);
        GlobalLanguage(1033);
        asserterror Row.Get('NOPE', Row.Choice::Gamma);
        Check('DB:RecordNotFound', 'The PERR Row Cap does not exist. Identification fields and values: PERR Code Cap=''NOPE'',PERR Choice Cap=''Gamma Cap''', SavedLanguage);
    end;

    [Test]
    procedure Record_Insert_DuplicateKey_Language1031_GermanSentence()
    // CLAIM: under 1031 an Insert onto an existing key raises the German sentence (the read after it writes a buffered insert).
    var
        Row: Record "PERR Row";
        SavedLanguage: Integer;
    begin
        Initialize();
        Row."Code" := 'A';
        Row.Choice := Row.Choice::Beta;
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1031);
        asserterror InsertThenRead(Row);
        Check('DB:RecordExists', 'Der Datensatz existiert bereits in der Tabelle PERR Row Cap. Identifizierende Felder und Werte: PERR Code Cap=''A'',PERR Choice Cap=''Beta Cap''', SavedLanguage);
    end;

    [Test]
    procedure Record_Modify_MissingRow_Language1031_GermanSentence()
    // CLAIM: under 1031 a Modify of a missing row raises the German "does not exist" sentence.
    var
        Row: Record "PERR Row";
        SavedLanguage: Integer;
    begin
        Initialize();
        Row."Code" := 'NOPE';
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1031);
        asserterror Row.Modify();
        Check('DB:RecordNotFound', '''PERR Row Cap'' ist nicht vorhanden. Identifizierende Felder und Werte: PERR Code Cap=''NOPE'',PERR Choice Cap='' ''', SavedLanguage);
    end;

    [Test]
    procedure Record_FindFirst_NothingInsideFilter_Language1031_GermanSentence()
    // CLAIM: under 1031 FindFirst on a filter without rows raises the German sentence and lists the filters after the word "Filter".
    var
        Row: Record "PERR Row";
        SavedLanguage: Integer;
    begin
        Initialize();
        Row.SetRange(Quantity, 99);
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1031);
        asserterror Row.FindFirst();
        Check('DB:NothingInsideFilter', 'Im Filter wurde Folgendes nicht gefunden: PERR Row Cap.\\Filter: PERR Quantity Cap: 99', SavedLanguage);
    end;

    [Test]
    procedure Record_FindFirst_EmptyTable_Language1031_GermanSentence()
    // CLAIM: under 1031 FindFirst on an empty table raises the German "table is empty" sentence.
    var
        Parent: Record "PERR Parent";
        SavedLanguage: Integer;
    begin
        Initialize();
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1031);
        asserterror Parent.FindFirst();
        Check('DB:TableIsEmpty', 'Die Tabelle ''PERR Parent Table Cap'' ist leer.', SavedLanguage);
    end;

    [Test]
    procedure Record_TestField_EmptyField_Language1031_GermanSentence()
    // CLAIM: under 1031 TestField of an empty field raises the German sentence with the key fields and values.
    var
        Row: Record "PERR Row";
        SavedLanguage: Integer;
    begin
        Initialize();
        Row.Get('A', Row.Choice::Beta);
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1031);
        asserterror Row.TestField(Name);
        Check('TestField', '''PERR Name Cap'' muss in ''PERR Row Cap'' einen Wert enthalten: ''PERR Code Cap=A, PERR Choice Cap=Beta Cap''. Der Wert darf nicht null oder leer sein.', SavedLanguage);
    end;

    [Test]
    procedure Record_TestField_OtherValue_Language1031_GermanSentence()
    // CLAIM: under 1031 TestField with another value raises the German sentence with the expected and the current value.
    var
        Row: Record "PERR Row";
        SavedLanguage: Integer;
    begin
        Initialize();
        Row.Get('A', Row.Choice::Beta);
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1031);
        asserterror Row.TestField(Quantity, 5);
        Check('TestField', '''PERR Quantity Cap'' muss in ''PERR Row Cap'' gleich ''5'' sein: ''PERR Code Cap=A, PERR Choice Cap=Beta Cap''. Der aktuelle Wert ist ''7''.', SavedLanguage);
    end;

    [Test]
    procedure Record_FieldError_NoMessage_Language1031_GermanSentence()
    // CLAIM: under 1031 FieldError without a message on a filled Option field raises the German sentence with the OptionCaption.
    var
        Row: Record "PERR Row";
        SavedLanguage: Integer;
    begin
        Initialize();
        Row.Get('A', Row.Choice::Beta);
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1031);
        asserterror Row.FieldError(Choice);
        Check('NCLCSRTS:TableErrorStr', '''PERR Choice Cap'' darf in ''PERR Row Cap'' nicht ''Beta Cap'' sein: ''PERR Code Cap=''A'',PERR Choice Cap=''Beta Cap''''', SavedLanguage);
    end;

    [Test]
    procedure Record_Validate_MissingRelation_Language1031_GermanSentence()
    // CLAIM: under 1031 Validate of a value missing in the related table raises the German sentence.
    var
        Row: Record "PERR Row";
        SavedLanguage: Integer;
    begin
        Initialize();
        Row.Get('A', Row.Choice::Beta);
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1031);
        asserterror Row.Validate(Parent, 'NOPE');
        Check('DB:PrimRecordNotFound', 'Das Feld ''PERR Parent Cap'' der Tabelle ''PERR Row Cap'' enthält einen Wert (NOPE), der in der zugehörigen Tabelle (PERR Parent Table Cap) nicht gefunden wurde.', SavedLanguage);
    end;

    [Test]
    procedure Record_Get_MissingRow_Language1030_DanishSentence()
    // CLAIM: under 1030 a failed Get raises the Danish sentence.
    var
        Row: Record "PERR Row";
        SavedLanguage: Integer;
    begin
        Initialize();
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1030);
        asserterror Row.Get('NOPE', Row.Choice::Gamma);
        Check('DB:RecordNotFound', 'PERR Row Cap findes ikke. Id-felter og -værdier: PERR Code Cap=''NOPE'',PERR Choice Cap=''Gamma Cap''', SavedLanguage);
    end;

    [Test]
    procedure Record_Insert_DuplicateKey_Language1030_DanishSentence()
    // CLAIM: under 1030 an Insert onto an existing key raises the Danish sentence (the read after it writes a buffered insert).
    var
        Row: Record "PERR Row";
        SavedLanguage: Integer;
    begin
        Initialize();
        Row."Code" := 'A';
        Row.Choice := Row.Choice::Beta;
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1030);
        asserterror InsertThenRead(Row);
        Check('DB:RecordExists', 'Recorden i tabellen PERR Row Cap findes allerede. Identifikationsfelter og værdier: PERR Code Cap=''A'',PERR Choice Cap=''Beta Cap''', SavedLanguage);
    end;

    [Test]
    procedure Record_TestField_EmptyField_Language1030_DanishSentence()
    // CLAIM: under 1030 TestField of an empty field raises the Danish sentence.
    var
        Row: Record "PERR Row";
        SavedLanguage: Integer;
    begin
        Initialize();
        Row.Get('A', Row.Choice::Beta);
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1030);
        asserterror Row.TestField(Name);
        Check('TestField', 'PERR Name Cap skal have en værdi i PERR Row Cap: PERR Code Cap=A, PERR Choice Cap=Beta Cap. Det kan ikke være  nul eller tomt.', SavedLanguage);
    end;

    local procedure SetLanguage(LanguageId: Integer)
    begin
        GlobalLanguage(LanguageId);
    end;

    local procedure SetAndRead(LanguageId: Integer): Text
    var
        Row: Record "PERR Row";
    begin
        GlobalLanguage(LanguageId);
        asserterror Row.Get('NOPE', Row.Choice::Gamma);
        exit(GetLastErrorText());
    end;

    [Test]
    procedure Record_Get_LanguageSetInACalledProcedure_SentenceOfTheCallerKeepsItsLanguage()
    // CLAIM: after a called procedure set 1030, GlobalLanguage() is 1030 in the caller while an error the caller raises is still English;
    // an error raised in the procedure that sets the language is Danish.
    var
        Row: Record "PERR Row";
        SavedLanguage: Integer;
        ReadBack: Integer;
        InCaller: Text;
        InSetter: Text;
    begin
        Initialize();
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1031);
        GlobalLanguage(1033);

        SetLanguage(1030);
        ReadBack := GlobalLanguage();
        asserterror Row.Get('NOPE', Row.Choice::Gamma);
        InCaller := GetLastErrorText();
        GlobalLanguage(1033);
        InSetter := SetAndRead(1030);
        GlobalLanguage(SavedLanguage);

        Assert.AreEqual(1030, ReadBack, 'GlobalLanguage in the caller');
        Assert.AreEqual('The PERR Row Cap does not exist. Identification fields and values: PERR Code Cap=''NOPE'',PERR Choice Cap=''Gamma Cap''', InCaller, 'raised in the caller');
        Assert.AreEqual('PERR Row Cap findes ikke. Id-felter og -værdier: PERR Code Cap=''NOPE'',PERR Choice Cap=''Gamma Cap''', InSetter, 'raised in the setting procedure');
    end;

    local procedure ReadMissingRow(): Text
    var
        Row: Record "PERR Row";
    begin
        asserterror Row.Get('NOPE', Row.Choice::Gamma);
        exit(GetLastErrorText());
    end;

    [Test]
    procedure Record_Get_LanguageSetByTheCaller_CalledProcedureRaisesDanishSentence()
    // CLAIM: after the caller set 1030, an error raised in a procedure it calls is Danish.
    var
        SavedLanguage: Integer;
        InCallee: Text;
    begin
        Initialize();
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1033);
        GlobalLanguage(1030);
        InCallee := ReadMissingRow();
        GlobalLanguage(SavedLanguage);

        Assert.AreEqual('PERR Row Cap findes ikke. Id-felter og -værdier: PERR Code Cap=''NOPE'',PERR Choice Cap=''Gamma Cap''', InCallee, 'raised in the called procedure');
    end;
}
