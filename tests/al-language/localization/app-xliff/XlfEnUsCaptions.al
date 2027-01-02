// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixtures used: Library Assert; table 68983, page 68987, codeunit 68985 (this file); Translations/AL Language Coverage Tests.en-US.xlf
// local object: the captions need an en-US unit whose target differs from the source text.
// A table, field and page caption that has a unit in the app's en-US file reads as that unit under GlobalLanguage 1033, the
// language of the source text, and under 1036, for which the app ships no file.
// BC versions: 27, 28, 29

// local object: its caption has an en-US unit of its own.
table 68983 "XLEU Row"
{
    Caption = 'XLEU source table';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(2; Note; Text[30]) { Caption = 'XLEU source field'; }
    }
    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

// local object: its caption has an en-US unit of its own.
page 68987 "XLEU Card"
{
    PageType = Card;
    Caption = 'XLEU source page';
}

codeunit 68985 "XLEU Caption Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";

    local procedure Initialize()
    var
        Row: Record "XLEU Row";
    begin
        Row.DeleteAll();
    end;

    [Test]
    procedure TableCaption_EnUsUnit_Language1033_ReadsTheUnit()
    // CLAIM: under 1033 Record.TableCaption and RecordRef.Caption give the target of the en-US unit, not the source caption.
    var
        Row: Record "XLEU Row";
        RecRef: RecordRef;
        Saved: Integer;
        FromRecord: Text;
        FromRecordRef: Text;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        FromRecord := Row.TableCaption();
        RecRef.GetTable(Row);
        FromRecordRef := RecRef.Caption();
        GlobalLanguage(Saved);
        Assert.AreEqual('XLEU US table', FromRecord, 'TableCaption');
        Assert.AreEqual('XLEU US table', FromRecordRef, 'RecordRef.Caption');
    end;

    [Test]
    procedure FieldCaption_EnUsUnit_Language1033_ReadsTheUnit()
    // CLAIM: under 1033 FieldCaption and FieldRef.Caption give the target of the en-US unit, not the source caption.
    var
        Row: Record "XLEU Row";
        RecRef: RecordRef;
        Saved: Integer;
        FromRecord: Text;
        FromFieldRef: Text;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        FromRecord := Row.FieldCaption(Note);
        RecRef.GetTable(Row);
        FromFieldRef := RecRef.Field(2).Caption();
        GlobalLanguage(Saved);
        Assert.AreEqual('XLEU US field', FromRecord, 'FieldCaption');
        Assert.AreEqual('XLEU US field', FromFieldRef, 'FieldRef.Caption');
    end;

    [Test]
    procedure PageCaption_EnUsUnit_Language1033_ReadsTheUnit()
    // CLAIM: under 1033 the caption of an opened TestPage is the target of the en-US unit, not the source caption.
    var
        Card: TestPage "XLEU Card";
        Saved: Integer;
        Shown: Text;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Card.OpenView();
        Shown := Card.Caption();
        Card.Close();
        GlobalLanguage(Saved);
        Assert.AreEqual('XLEU US page', Shown, 'TestPage.Caption');
    end;

    [Test]
    procedure Captions_EnUsUnit_LanguageWithoutAFile_ReadTheUnit()
    // CLAIM: under 1036, without a French file, TableCaption, FieldCaption and the TestPage caption give the en-US targets.
    var
        Row: Record "XLEU Row";
        Card: TestPage "XLEU Card";
        Saved: Integer;
        TableText: Text;
        FieldText: Text;
        PageText: Text;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(1036);
        TableText := Row.TableCaption();
        FieldText := Row.FieldCaption(Note);
        Card.OpenView();
        PageText := Card.Caption();
        Card.Close();
        GlobalLanguage(Saved);
        Assert.AreEqual('XLEU US table', TableText, 'TableCaption');
        Assert.AreEqual('XLEU US field', FieldText, 'FieldCaption');
        Assert.AreEqual('XLEU US page', PageText, 'TestPage.Caption');
    end;
}
