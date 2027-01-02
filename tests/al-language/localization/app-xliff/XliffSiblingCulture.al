// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-translations-overview
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app); the apps tests/al-language-xapp-xliff-deat, -dede, -de and -both (objects
//   65178-65193), each with a label, a temporary table with a field caption and an option caption, and a report with a label column and a labels entry.
// Probe (al-runner 7361): what BC reads when the translation files of an app do not include the exact culture of the language, or hold more than
//   one German culture. An app has one set of translation files, so each shape is an app of its own: only de-AT, only de-DE, only plain de, de-DE
//   and de-AT. Every target text names its file (AT, DE, DX for the plain de file), so a read shows which file answered. Cells, under 1031 (de-DE),
//   3079 (de-AT), 2055 (de-CH) and 1033 (en-US, the source language):
//   - Label_*: a Label read by a codeunit of the app, under GlobalLanguage;
//   - Captions_*: FieldCaption of a field with a Caption, Format and RecordRef OptionCaption of an Option field, under GlobalLanguage;
//   - Report_*: a Label that is a report column, and the labels entry of the report, both from the XML of Report.SaveAs: r*/s* with
//     CurrReport.Language set in OnAfterGetRecord (GlobalLanguage 1033), g*/h* with GlobalLanguage set and CurrReport.Language 1033.
//   - <reader>_Read_OwnFiles*, *NeutralFile*, *AnotherApp*, *EnglishFile*, *SameFilesAndUnits and Evaluate_Enum_*: the app tests/al-language-xapp-xliff-order (objects 66980-66985) with
//     units in up to fourteen files: the order of the files of one app, and which units count. The texts of the cases are in its XoFixture.al.
//     Languages: 3079, 1031 and 2055 (de-AT and de-DE file), 1043 and 2067 (nl and nl-NL), 1036 (fr-FR, written for another app), 1040
//     (it-IT without `original`), 1033 (en-US) and 1030 (no file).
//   - *RepeatedAndBlankUnits, *ChineseFiles, *MaxLength*, *ExtendedEnum*, *CaptionML* and the other tests at the end: the same app, units in odd
//     forms (1053 sv-SE, 1045 pl-PL written for another app) and the files for Chinese (2052).
// Related: app-xliff/TaXliff.al (an app's own file under GlobalLanguage, nl-NL and a language without a file), TranslatedCaptionsDa.al (da-DK).
codeunit 69976 "LT XS Sibling Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Between(Xml: Text; StartTag: Text; EndTag: Text): Text
    var
        StartPos: Integer;
        EndPos: Integer;
    begin
        StartPos := StrPos(Xml, StartTag);
        if StartPos = 0 then
            exit('<no ' + StartTag + '>');
        Xml := CopyStr(Xml, StartPos + StrLen(StartTag));
        EndPos := StrPos(Xml, EndTag);
        if EndPos = 0 then
            exit('<no ' + EndTag + '>');
        exit(CopyStr(Xml, 1, EndPos - 1));
    end;

    local procedure ReadXml(var TempBlob: Codeunit "Temp Blob"): Text
    var
        InStr: InStream;
        Line: Text;
        All: Text;
    begin
        TempBlob.CreateInStream(InStr);
        while not InStr.EOS() do begin
            InStr.ReadText(Line);
            All += Line;
        end;
        exit(All);
    end;

    local procedure ColumnOf(Xml: Text): Text
    begin
        exit(Between(Xml, '<Column name="LabelColumn">', '</Column>'));
    end;

    local procedure SectionOf(Xml: Text): Text
    begin
        exit(Between(Xml, '<Label name="SectionLabel">', '</Label>'));
    end;

    local procedure RunReportDeAt(ReportLanguage: Integer; Region: Text[80]; SessionLanguage: Integer): Text
    var
        LabelReport: Report "LT XS De At Report";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        GlobalLanguage(SessionLanguage);
        LabelReport.SetLanguage(ReportLanguage, Region);
        TempBlob.CreateOutStream(OutStr);
        LabelReport.SaveAs('', ReportFormat::Xml, OutStr);
        GlobalLanguage(1033);
        exit(ReadXml(TempBlob));
    end;

    local procedure RunReportDeDe(ReportLanguage: Integer; Region: Text[80]; SessionLanguage: Integer): Text
    var
        LabelReport: Report "LT XS De De Report";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        GlobalLanguage(SessionLanguage);
        LabelReport.SetLanguage(ReportLanguage, Region);
        TempBlob.CreateOutStream(OutStr);
        LabelReport.SaveAs('', ReportFormat::Xml, OutStr);
        GlobalLanguage(1033);
        exit(ReadXml(TempBlob));
    end;

    local procedure RunReportDe(ReportLanguage: Integer; Region: Text[80]; SessionLanguage: Integer): Text
    var
        LabelReport: Report "LT XS De Report";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        GlobalLanguage(SessionLanguage);
        LabelReport.SetLanguage(ReportLanguage, Region);
        TempBlob.CreateOutStream(OutStr);
        LabelReport.SaveAs('', ReportFormat::Xml, OutStr);
        GlobalLanguage(1033);
        exit(ReadXml(TempBlob));
    end;

    local procedure RunReportBoth(ReportLanguage: Integer; Region: Text[80]; SessionLanguage: Integer): Text
    var
        LabelReport: Report "LT XS Both Report";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        GlobalLanguage(SessionLanguage);
        LabelReport.SetLanguage(ReportLanguage, Region);
        TempBlob.CreateOutStream(OutStr);
        LabelReport.SaveAs('', ReportFormat::Xml, OutStr);
        GlobalLanguage(1033);
        exit(ReadXml(TempBlob));
    end;

    [Test]
    procedure Label_Read_OnlyDeAtFile_TranslatedOnlyUnder3079()
    // CLAIM: with only a de-AT file, a Label reads the de-AT text under GlobalLanguage 3079 and the source text under 1031, 2055 and 1033
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XS De At Labels";
    begin
        GlobalLanguage(1031);
        Observer.Observe('l1031', Labels.ReadLabel());
        GlobalLanguage(3079);
        Observer.Observe('l3079', Labels.ReadLabel());
        GlobalLanguage(2055);
        Observer.Observe('l2055', Labels.ReadLabel());
        GlobalLanguage(1033);
        Observer.Observe('l1033', Labels.ReadLabel());
        GlobalLanguage(1033);
        Observer.Expect('l1031', 'Source Label');
        Observer.Expect('l3079', 'AT Label');
        Observer.Expect('l2055', 'Source Label');
        Observer.Expect('l1033', 'Source Label');
        Observer.Verify();
    end;

    [Test]
    procedure Captions_Read_OnlyDeAtFile_TranslatedOnlyUnder3079()
    // CLAIM: with only a de-AT file, FieldCaption, Format of an Option field and RecordRef OptionCaption read the de-AT text under GlobalLanguage 3079 and the source text under 1031, 2055 and 1033
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XS De At Row" temporary;
        RecRef: RecordRef;
    begin
        Row.Kind := Row.Kind::Second;
        RecRef.GetTable(Row);
        GlobalLanguage(1031);
        Observer.Observe('f1031', Row.FieldCaption(Id));
        Observer.Observe('o1031', Format(Row.Kind));
        Observer.Observe('c1031', RecRef.Field(2).OptionCaption());
        GlobalLanguage(3079);
        Observer.Observe('f3079', Row.FieldCaption(Id));
        Observer.Observe('o3079', Format(Row.Kind));
        Observer.Observe('c3079', RecRef.Field(2).OptionCaption());
        GlobalLanguage(2055);
        Observer.Observe('f2055', Row.FieldCaption(Id));
        Observer.Observe('o2055', Format(Row.Kind));
        Observer.Observe('c2055', RecRef.Field(2).OptionCaption());
        GlobalLanguage(1033);
        Observer.Observe('f1033', Row.FieldCaption(Id));
        Observer.Observe('o1033', Format(Row.Kind));
        Observer.Observe('c1033', RecRef.Field(2).OptionCaption());
        GlobalLanguage(1033);
        Observer.Expect('f1031', 'Source Field');
        Observer.Expect('o1031', 'Source Second');
        Observer.Expect('c1031', 'Source First,Source Second');
        Observer.Expect('f3079', 'AT Field');
        Observer.Expect('o3079', 'AT Second');
        Observer.Expect('c3079', 'AT First,AT Second');
        Observer.Expect('f2055', 'Source Field');
        Observer.Expect('o2055', 'Source Second');
        Observer.Expect('c2055', 'Source First,Source Second');
        Observer.Expect('f1033', 'Source Field');
        Observer.Expect('o1033', 'Source Second');
        Observer.Expect('c1033', 'Source First,Source Second');
        Observer.Verify();
    end;

    [Test]
    procedure Report_SaveAsXml_OnlyDeAtFile_ColumnFor3079AndLabelsEntryUnder3079Translated()
    // CLAIM: with only a de-AT file, a Label column reads the de-AT text for CurrReport.Language 3079 and the source text for 1031, 2055 and 1033 (set in OnAfterGetRecord), and stays source at 1033 under GlobalLanguage 1031, 3079 or 2055; the labels entry follows GlobalLanguage, not that report language: de-AT text under 3079, source text under 1031, 2055 and 1033
    var
        Observer: Codeunit "Probe Observer";
        Xml: Text;
    begin
        Xml := RunReportDeAt(1031, 'de-DE', 1033);
        Observer.Observe('r1031', ColumnOf(Xml));
        Observer.Observe('s1031', SectionOf(Xml));
        Xml := RunReportDeAt(3079, 'de-AT', 1033);
        Observer.Observe('r3079', ColumnOf(Xml));
        Observer.Observe('s3079', SectionOf(Xml));
        Xml := RunReportDeAt(2055, 'de-CH', 1033);
        Observer.Observe('r2055', ColumnOf(Xml));
        Observer.Observe('s2055', SectionOf(Xml));
        Xml := RunReportDeAt(1033, 'en-US', 1033);
        Observer.Observe('r1033', ColumnOf(Xml));
        Observer.Observe('s1033', SectionOf(Xml));
        Xml := RunReportDeAt(1033, 'en-US', 1031);
        Observer.Observe('g1031', ColumnOf(Xml));
        Observer.Observe('h1031', SectionOf(Xml));
        Xml := RunReportDeAt(1033, 'en-US', 3079);
        Observer.Observe('g3079', ColumnOf(Xml));
        Observer.Observe('h3079', SectionOf(Xml));
        Xml := RunReportDeAt(1033, 'en-US', 2055);
        Observer.Observe('g2055', ColumnOf(Xml));
        Observer.Observe('h2055', SectionOf(Xml));
        Observer.Expect('r1031', 'Source Report Label');
        Observer.Expect('s1031', 'Source Section Label');
        Observer.Expect('r3079', 'AT Report Label');
        Observer.Expect('s3079', 'Source Section Label');
        Observer.Expect('r2055', 'Source Report Label');
        Observer.Expect('s2055', 'Source Section Label');
        Observer.Expect('r1033', 'Source Report Label');
        Observer.Expect('s1033', 'Source Section Label');
        Observer.Expect('g1031', 'Source Report Label');
        Observer.Expect('h1031', 'Source Section Label');
        Observer.Expect('g3079', 'Source Report Label');
        Observer.Expect('h3079', 'AT Section Label');
        Observer.Expect('g2055', 'Source Report Label');
        Observer.Expect('h2055', 'Source Section Label');
        Observer.Verify();
    end;

    [Test]
    procedure Label_Read_OnlyDeDeFile_TranslatedUnder1031And3079And2055()
    // CLAIM: with only a de-DE file, a Label reads the de-DE text under GlobalLanguage 1031, 3079 and 2055 and the source text under 1033
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XS De De Labels";
    begin
        GlobalLanguage(1031);
        Observer.Observe('l1031', Labels.ReadLabel());
        GlobalLanguage(3079);
        Observer.Observe('l3079', Labels.ReadLabel());
        GlobalLanguage(2055);
        Observer.Observe('l2055', Labels.ReadLabel());
        GlobalLanguage(1033);
        Observer.Observe('l1033', Labels.ReadLabel());
        GlobalLanguage(1033);
        Observer.Expect('l1031', 'DE Label');
        Observer.Expect('l3079', 'DE Label');
        Observer.Expect('l2055', 'DE Label');
        Observer.Expect('l1033', 'Source Label');
        Observer.Verify();
    end;

    [Test]
    procedure Captions_Read_OnlyDeDeFile_TranslatedUnder1031And3079And2055()
    // CLAIM: with only a de-DE file, FieldCaption, Format of an Option field and RecordRef OptionCaption read the de-DE text under GlobalLanguage 1031, 3079 and 2055 and the source text under 1033
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XS De De Row" temporary;
        RecRef: RecordRef;
    begin
        Row.Kind := Row.Kind::Second;
        RecRef.GetTable(Row);
        GlobalLanguage(1031);
        Observer.Observe('f1031', Row.FieldCaption(Id));
        Observer.Observe('o1031', Format(Row.Kind));
        Observer.Observe('c1031', RecRef.Field(2).OptionCaption());
        GlobalLanguage(3079);
        Observer.Observe('f3079', Row.FieldCaption(Id));
        Observer.Observe('o3079', Format(Row.Kind));
        Observer.Observe('c3079', RecRef.Field(2).OptionCaption());
        GlobalLanguage(2055);
        Observer.Observe('f2055', Row.FieldCaption(Id));
        Observer.Observe('o2055', Format(Row.Kind));
        Observer.Observe('c2055', RecRef.Field(2).OptionCaption());
        GlobalLanguage(1033);
        Observer.Observe('f1033', Row.FieldCaption(Id));
        Observer.Observe('o1033', Format(Row.Kind));
        Observer.Observe('c1033', RecRef.Field(2).OptionCaption());
        GlobalLanguage(1033);
        Observer.Expect('f1031', 'DE Field');
        Observer.Expect('o1031', 'DE Second');
        Observer.Expect('c1031', 'DE First,DE Second');
        Observer.Expect('f3079', 'DE Field');
        Observer.Expect('o3079', 'DE Second');
        Observer.Expect('c3079', 'DE First,DE Second');
        Observer.Expect('f2055', 'DE Field');
        Observer.Expect('o2055', 'DE Second');
        Observer.Expect('c2055', 'DE First,DE Second');
        Observer.Expect('f1033', 'Source Field');
        Observer.Expect('o1033', 'Source Second');
        Observer.Expect('c1033', 'Source First,Source Second');
        Observer.Verify();
    end;

    [Test]
    procedure Report_SaveAsXml_OnlyDeDeFile_ColumnAndLabelsEntryTranslatedFor1031And3079And2055()
    // CLAIM: with only a de-DE file, a Label column reads the de-DE text for CurrReport.Language 1031, 3079 and 2055 and the source text for 1033 (set in OnAfterGetRecord), and stays source at 1033 under GlobalLanguage 1031, 3079 or 2055; the labels entry follows GlobalLanguage, not that report language: de-DE text under 1031, 3079 and 2055, source text under 1033
    var
        Observer: Codeunit "Probe Observer";
        Xml: Text;
    begin
        Xml := RunReportDeDe(1031, 'de-DE', 1033);
        Observer.Observe('r1031', ColumnOf(Xml));
        Observer.Observe('s1031', SectionOf(Xml));
        Xml := RunReportDeDe(3079, 'de-AT', 1033);
        Observer.Observe('r3079', ColumnOf(Xml));
        Observer.Observe('s3079', SectionOf(Xml));
        Xml := RunReportDeDe(2055, 'de-CH', 1033);
        Observer.Observe('r2055', ColumnOf(Xml));
        Observer.Observe('s2055', SectionOf(Xml));
        Xml := RunReportDeDe(1033, 'en-US', 1033);
        Observer.Observe('r1033', ColumnOf(Xml));
        Observer.Observe('s1033', SectionOf(Xml));
        Xml := RunReportDeDe(1033, 'en-US', 1031);
        Observer.Observe('g1031', ColumnOf(Xml));
        Observer.Observe('h1031', SectionOf(Xml));
        Xml := RunReportDeDe(1033, 'en-US', 3079);
        Observer.Observe('g3079', ColumnOf(Xml));
        Observer.Observe('h3079', SectionOf(Xml));
        Xml := RunReportDeDe(1033, 'en-US', 2055);
        Observer.Observe('g2055', ColumnOf(Xml));
        Observer.Observe('h2055', SectionOf(Xml));
        Observer.Expect('r1031', 'DE Report Label');
        Observer.Expect('s1031', 'Source Section Label');
        Observer.Expect('r3079', 'DE Report Label');
        Observer.Expect('s3079', 'Source Section Label');
        Observer.Expect('r2055', 'DE Report Label');
        Observer.Expect('s2055', 'Source Section Label');
        Observer.Expect('r1033', 'Source Report Label');
        Observer.Expect('s1033', 'Source Section Label');
        Observer.Expect('g1031', 'Source Report Label');
        Observer.Expect('h1031', 'DE Section Label');
        Observer.Expect('g3079', 'Source Report Label');
        Observer.Expect('h3079', 'DE Section Label');
        Observer.Expect('g2055', 'Source Report Label');
        Observer.Expect('h2055', 'DE Section Label');
        Observer.Verify();
    end;

    [Test]
    procedure Label_Read_OnlyDeFile_StaysSourceText()
    // CLAIM: with only a plain de file, a Label reads the source text under GlobalLanguage 1031, 3079, 2055 and 1033 (that the captions of the same app read the file is asserted by Captions_Read_OnlyDeFile_TranslatedUnder1031And3079And2055)
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XS De Labels";
    begin
        GlobalLanguage(1031);
        Observer.Observe('l1031', Labels.ReadLabel());
        GlobalLanguage(3079);
        Observer.Observe('l3079', Labels.ReadLabel());
        GlobalLanguage(2055);
        Observer.Observe('l2055', Labels.ReadLabel());
        GlobalLanguage(1033);
        Observer.Observe('l1033', Labels.ReadLabel());
        GlobalLanguage(1033);
        Observer.Expect('l1031', 'Source Label');
        Observer.Expect('l3079', 'Source Label');
        Observer.Expect('l2055', 'Source Label');
        Observer.Expect('l1033', 'Source Label');
        Observer.Verify();
    end;

    [Test]
    procedure Captions_Read_OnlyDeFile_TranslatedUnder1031And3079And2055()
    // CLAIM: with only a plain de file, FieldCaption, Format of an Option field and RecordRef OptionCaption read the de text under GlobalLanguage 1031, 3079 and 2055 and the source text under 1033
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XS De Row" temporary;
        RecRef: RecordRef;
    begin
        Row.Kind := Row.Kind::Second;
        RecRef.GetTable(Row);
        GlobalLanguage(1031);
        Observer.Observe('f1031', Row.FieldCaption(Id));
        Observer.Observe('o1031', Format(Row.Kind));
        Observer.Observe('c1031', RecRef.Field(2).OptionCaption());
        GlobalLanguage(3079);
        Observer.Observe('f3079', Row.FieldCaption(Id));
        Observer.Observe('o3079', Format(Row.Kind));
        Observer.Observe('c3079', RecRef.Field(2).OptionCaption());
        GlobalLanguage(2055);
        Observer.Observe('f2055', Row.FieldCaption(Id));
        Observer.Observe('o2055', Format(Row.Kind));
        Observer.Observe('c2055', RecRef.Field(2).OptionCaption());
        GlobalLanguage(1033);
        Observer.Observe('f1033', Row.FieldCaption(Id));
        Observer.Observe('o1033', Format(Row.Kind));
        Observer.Observe('c1033', RecRef.Field(2).OptionCaption());
        GlobalLanguage(1033);
        Observer.Expect('f1031', 'DX Field');
        Observer.Expect('o1031', 'DX Second');
        Observer.Expect('c1031', 'DX First,DX Second');
        Observer.Expect('f3079', 'DX Field');
        Observer.Expect('o3079', 'DX Second');
        Observer.Expect('c3079', 'DX First,DX Second');
        Observer.Expect('f2055', 'DX Field');
        Observer.Expect('o2055', 'DX Second');
        Observer.Expect('c2055', 'DX First,DX Second');
        Observer.Expect('f1033', 'Source Field');
        Observer.Expect('o1033', 'Source Second');
        Observer.Expect('c1033', 'Source First,Source Second');
        Observer.Verify();
    end;

    [Test]
    procedure Report_SaveAsXml_OnlyDeFile_ColumnStaysSourceLabelsEntryTranslated()
    // CLAIM: with only a plain de file, a Label column reads the source text for CurrReport.Language 1031, 3079, 2055 and 1033 (set in OnAfterGetRecord) and at 1033 under GlobalLanguage 1031, 3079 or 2055; the labels entry reads the de text under GlobalLanguage 1031, 3079 and 2055 and the source text under 1033
    var
        Observer: Codeunit "Probe Observer";
        Xml: Text;
    begin
        Xml := RunReportDe(1031, 'de-DE', 1033);
        Observer.Observe('r1031', ColumnOf(Xml));
        Observer.Observe('s1031', SectionOf(Xml));
        Xml := RunReportDe(3079, 'de-AT', 1033);
        Observer.Observe('r3079', ColumnOf(Xml));
        Observer.Observe('s3079', SectionOf(Xml));
        Xml := RunReportDe(2055, 'de-CH', 1033);
        Observer.Observe('r2055', ColumnOf(Xml));
        Observer.Observe('s2055', SectionOf(Xml));
        Xml := RunReportDe(1033, 'en-US', 1033);
        Observer.Observe('r1033', ColumnOf(Xml));
        Observer.Observe('s1033', SectionOf(Xml));
        Xml := RunReportDe(1033, 'en-US', 1031);
        Observer.Observe('g1031', ColumnOf(Xml));
        Observer.Observe('h1031', SectionOf(Xml));
        Xml := RunReportDe(1033, 'en-US', 3079);
        Observer.Observe('g3079', ColumnOf(Xml));
        Observer.Observe('h3079', SectionOf(Xml));
        Xml := RunReportDe(1033, 'en-US', 2055);
        Observer.Observe('g2055', ColumnOf(Xml));
        Observer.Observe('h2055', SectionOf(Xml));
        Observer.Expect('r1031', 'Source Report Label');
        Observer.Expect('s1031', 'Source Section Label');
        Observer.Expect('r3079', 'Source Report Label');
        Observer.Expect('s3079', 'Source Section Label');
        Observer.Expect('r2055', 'Source Report Label');
        Observer.Expect('s2055', 'Source Section Label');
        Observer.Expect('r1033', 'Source Report Label');
        Observer.Expect('s1033', 'Source Section Label');
        Observer.Expect('g1031', 'Source Report Label');
        Observer.Expect('h1031', 'DX Section Label');
        Observer.Expect('g3079', 'Source Report Label');
        Observer.Expect('h3079', 'DX Section Label');
        Observer.Expect('g2055', 'Source Report Label');
        Observer.Expect('h2055', 'DX Section Label');
        Observer.Verify();
    end;

    [Test]
    procedure Label_Read_BothFiles_DeAtTextUnder3079DeDeTextUnder1031And2055()
    // CLAIM: with a de-DE and a de-AT file, a Label reads the de-AT text under GlobalLanguage 3079, the de-DE text under 1031 and 2055 and the source text under 1033
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XS Both Labels";
    begin
        GlobalLanguage(1031);
        Observer.Observe('l1031', Labels.ReadLabel());
        GlobalLanguage(3079);
        Observer.Observe('l3079', Labels.ReadLabel());
        GlobalLanguage(2055);
        Observer.Observe('l2055', Labels.ReadLabel());
        GlobalLanguage(1033);
        Observer.Observe('l1033', Labels.ReadLabel());
        GlobalLanguage(1033);
        Observer.Expect('l1031', 'DE Label');
        Observer.Expect('l3079', 'AT Label');
        Observer.Expect('l2055', 'DE Label');
        Observer.Expect('l1033', 'Source Label');
        Observer.Verify();
    end;

    [Test]
    procedure Captions_Read_BothFiles_DeAtTextUnder3079DeDeTextUnder1031And2055()
    // CLAIM: with a de-DE and a de-AT file, FieldCaption, Format of an Option field and RecordRef OptionCaption read the de-AT text under GlobalLanguage 3079, the de-DE text under 1031 and 2055 and the source text under 1033
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XS Both Row" temporary;
        RecRef: RecordRef;
    begin
        Row.Kind := Row.Kind::Second;
        RecRef.GetTable(Row);
        GlobalLanguage(1031);
        Observer.Observe('f1031', Row.FieldCaption(Id));
        Observer.Observe('o1031', Format(Row.Kind));
        Observer.Observe('c1031', RecRef.Field(2).OptionCaption());
        GlobalLanguage(3079);
        Observer.Observe('f3079', Row.FieldCaption(Id));
        Observer.Observe('o3079', Format(Row.Kind));
        Observer.Observe('c3079', RecRef.Field(2).OptionCaption());
        GlobalLanguage(2055);
        Observer.Observe('f2055', Row.FieldCaption(Id));
        Observer.Observe('o2055', Format(Row.Kind));
        Observer.Observe('c2055', RecRef.Field(2).OptionCaption());
        GlobalLanguage(1033);
        Observer.Observe('f1033', Row.FieldCaption(Id));
        Observer.Observe('o1033', Format(Row.Kind));
        Observer.Observe('c1033', RecRef.Field(2).OptionCaption());
        GlobalLanguage(1033);
        Observer.Expect('f1031', 'DE Field');
        Observer.Expect('o1031', 'DE Second');
        Observer.Expect('c1031', 'DE First,DE Second');
        Observer.Expect('f3079', 'AT Field');
        Observer.Expect('o3079', 'AT Second');
        Observer.Expect('c3079', 'AT First,AT Second');
        Observer.Expect('f2055', 'DE Field');
        Observer.Expect('o2055', 'DE Second');
        Observer.Expect('c2055', 'DE First,DE Second');
        Observer.Expect('f1033', 'Source Field');
        Observer.Expect('o1033', 'Source Second');
        Observer.Expect('c1033', 'Source First,Source Second');
        Observer.Verify();
    end;

    [Test]
    procedure Report_SaveAsXml_BothFiles_DeAtTextFor3079ElseDeDeTextInColumnAndLabelsEntry()
    // CLAIM: with a de-DE and a de-AT file, a Label column reads the de-AT text for CurrReport.Language 3079, the de-DE text for 1031 and 2055 and the source text for 1033 (set in OnAfterGetRecord), and stays source at 1033 under GlobalLanguage 1031, 3079 or 2055; the labels entry follows GlobalLanguage, not that report language: de-AT text under 3079, de-DE text under 1031 and 2055, source text under 1033
    var
        Observer: Codeunit "Probe Observer";
        Xml: Text;
    begin
        Xml := RunReportBoth(1031, 'de-DE', 1033);
        Observer.Observe('r1031', ColumnOf(Xml));
        Observer.Observe('s1031', SectionOf(Xml));
        Xml := RunReportBoth(3079, 'de-AT', 1033);
        Observer.Observe('r3079', ColumnOf(Xml));
        Observer.Observe('s3079', SectionOf(Xml));
        Xml := RunReportBoth(2055, 'de-CH', 1033);
        Observer.Observe('r2055', ColumnOf(Xml));
        Observer.Observe('s2055', SectionOf(Xml));
        Xml := RunReportBoth(1033, 'en-US', 1033);
        Observer.Observe('r1033', ColumnOf(Xml));
        Observer.Observe('s1033', SectionOf(Xml));
        Xml := RunReportBoth(1033, 'en-US', 1031);
        Observer.Observe('g1031', ColumnOf(Xml));
        Observer.Observe('h1031', SectionOf(Xml));
        Xml := RunReportBoth(1033, 'en-US', 3079);
        Observer.Observe('g3079', ColumnOf(Xml));
        Observer.Observe('h3079', SectionOf(Xml));
        Xml := RunReportBoth(1033, 'en-US', 2055);
        Observer.Observe('g2055', ColumnOf(Xml));
        Observer.Observe('h2055', SectionOf(Xml));
        Observer.Expect('r1031', 'DE Report Label');
        Observer.Expect('s1031', 'Source Section Label');
        Observer.Expect('r3079', 'AT Report Label');
        Observer.Expect('s3079', 'Source Section Label');
        Observer.Expect('r2055', 'DE Report Label');
        Observer.Expect('s2055', 'Source Section Label');
        Observer.Expect('r1033', 'Source Report Label');
        Observer.Expect('s1033', 'Source Section Label');
        Observer.Expect('g1031', 'Source Report Label');
        Observer.Expect('h1031', 'DE Section Label');
        Observer.Expect('g3079', 'Source Report Label');
        Observer.Expect('h3079', 'AT Section Label');
        Observer.Expect('g2055', 'Source Report Label');
        Observer.Expect('h2055', 'DE Section Label');
        Observer.Verify();
    end;

    local procedure FieldCaptionsXo(): Text
    var
        Row: Record "LT XO Row";
    begin
        exit('All=' + Row.FieldCaption(All) + '|' +
            'Main=' + Row.FieldCaption(Main) + '|' +
            'English=' + Row.FieldCaption(English) + '|' +
            'None=' + Row.FieldCaption("None") + '|' +
            'Old=' + Row.FieldCaption(Old) + '|' +
            'NoAttr=' + Row.FieldCaption(NoAttr) + '|' +
            'No=' + Row.FieldCaption(No) + '|' +
            'OldOnly=' + Row.FieldCaption(OldOnly) + '|' +
            'OldEnglish=' + Row.FieldCaption(OldEnglish) + '|');
    end;

    local procedure EnumCaptionsXo() Result: Text
    var
        Kind: Enum "LT XO Kind";
        Ordinal: Integer;
    begin
        foreach Ordinal in Enum::"LT XO Kind".Ordinals() do begin
            Kind := Enum::"LT XO Kind".FromInteger(Ordinal);
            Result += Kind.Names().Get(Kind.Ordinals().IndexOf(Ordinal)) + '=' + Format(Kind) + '|';
        end;
    end;

    [Test]
    procedure Label_Read_OwnFiles_CultureThenPrimaryThenEnglish()
    // CLAIM: the text comes from the file of the language, else from that of its primary language (de-DE), else from the en-US file, else it is the source text; a unit with another source, without translate="yes" or with translate="no" is passed over (a Label)
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XO Labels";
    begin
        GlobalLanguage(3079);
        Observer.Observe('3079', Labels.ReadLabels());
        GlobalLanguage(1031);
        Observer.Observe('1031', Labels.ReadLabels());
        GlobalLanguage(2055);
        Observer.Observe('2055', Labels.ReadLabels());
        GlobalLanguage(1033);
        Observer.Expect('3079', 'All=de-AT All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1031', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2055', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure Label_Read_NeutralFile_PassedOver()
    // CLAIM: a Label passes over the file of the neutral language (nl) and reads the nl-NL file, under 1043 and 2067 (a Label)
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XO Labels";
    begin
        GlobalLanguage(1043);
        Observer.Observe('1043', Labels.ReadLabels());
        GlobalLanguage(2067);
        Observer.Observe('2067', Labels.ReadLabels());
        GlobalLanguage(1033);
        Observer.Expect('1043', 'All=nl-NL All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2067', 'All=nl-NL All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure Label_Read_FileOfAnotherApp_EveryUnitCounts()
    // CLAIM: in a file whose `original` names another app, and in one without `original`, every unit counts, also one with another source, without translate="yes" or with translate="no" (a Label)
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XO Labels";
    begin
        GlobalLanguage(1036);
        Observer.Observe('1036', Labels.ReadLabels());
        GlobalLanguage(1040);
        Observer.Observe('1040', Labels.ReadLabels());
        GlobalLanguage(1033);
        Observer.Expect('1036', 'All=fr-FR All|Main=fr-FR Main|English=en-US English|None=Source None|Old=fr-FR Old|NoAttr=fr-FR NoAttr|No=fr-FR No|OldOnly=fr-FR OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1040', 'All=it-IT All|Main=it-IT Main|English=en-US English|None=Source None|Old=it-IT Old|NoAttr=it-IT NoAttr|No=it-IT No|OldOnly=it-IT OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure Label_Read_EnglishFile_InEveryLanguage()
    // CLAIM: the en-US file gives the text in English and in a language without a file of its own; a unit with another source does not count (a Label)
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XO Labels";
    begin
        GlobalLanguage(1033);
        Observer.Observe('1033', Labels.ReadLabels());
        GlobalLanguage(1030);
        Observer.Observe('1030', Labels.ReadLabels());
        GlobalLanguage(1033);
        Observer.Expect('1033', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1030', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_Read_OwnFiles_CultureThenPrimaryThenEnglish()
    // CLAIM: the text comes from the file of the language, else from that of its primary language (de-DE), else from the en-US file, else it is the source text; a unit with another source, without translate="yes" or with translate="no" is passed over (FieldCaption)
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(3079);
        Observer.Observe('3079', FieldCaptionsXo());
        GlobalLanguage(1031);
        Observer.Observe('1031', FieldCaptionsXo());
        GlobalLanguage(2055);
        Observer.Observe('2055', FieldCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('3079', 'All=de-AT All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1031', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2055', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_Read_NeutralFile_BeforeThePrimaryFile()
    // CLAIM: the file of the neutral language (nl) is read before the nl-NL file, under 1043 and 2067 (FieldCaption)
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1043);
        Observer.Observe('1043', FieldCaptionsXo());
        GlobalLanguage(2067);
        Observer.Observe('2067', FieldCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('1043', 'All=nl All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2067', 'All=nl All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_Read_FileOfAnotherApp_EveryUnitCounts()
    // CLAIM: in a file whose `original` names another app, and in one without `original`, every unit counts, also one with another source, without translate="yes" or with translate="no" (FieldCaption)
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1036);
        Observer.Observe('1036', FieldCaptionsXo());
        GlobalLanguage(1040);
        Observer.Observe('1040', FieldCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('1036', 'All=fr-FR All|Main=fr-FR Main|English=en-US English|None=Source None|Old=fr-FR Old|NoAttr=fr-FR NoAttr|No=fr-FR No|OldOnly=fr-FR OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1040', 'All=it-IT All|Main=it-IT Main|English=en-US English|None=Source None|Old=it-IT Old|NoAttr=it-IT NoAttr|No=it-IT No|OldOnly=it-IT OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_Read_EnglishFile_InEveryLanguage()
    // CLAIM: the en-US file gives the text in English and in a language without a file of its own; a unit with another source does not count (FieldCaption)
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1033);
        Observer.Observe('1033', FieldCaptionsXo());
        GlobalLanguage(1030);
        Observer.Observe('1030', FieldCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('1033', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1030', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure EnumFormat_Read_OwnFiles_CultureThenPrimaryThenEnglish()
    // CLAIM: the text comes from the file of the language, else from that of its primary language (de-DE), else from the en-US file, else it is the source text; a unit with another source, without translate="yes" or with translate="no" is passed over (Format of an enum value)
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(3079);
        Observer.Observe('3079', EnumCaptionsXo());
        GlobalLanguage(1031);
        Observer.Observe('1031', EnumCaptionsXo());
        GlobalLanguage(2055);
        Observer.Observe('2055', EnumCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('3079', 'All=de-AT All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1031', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2055', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure EnumFormat_Read_NeutralFile_BeforeThePrimaryFile()
    // CLAIM: the file of the neutral language (nl) is read before the nl-NL file, under 1043 and 2067 (Format of an enum value)
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1043);
        Observer.Observe('1043', EnumCaptionsXo());
        GlobalLanguage(2067);
        Observer.Observe('2067', EnumCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('1043', 'All=nl All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2067', 'All=nl All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure EnumFormat_Read_FileOfAnotherApp_EveryUnitCounts()
    // CLAIM: in a file whose `original` names another app, and in one without `original`, every unit counts, also one with another source, without translate="yes" or with translate="no" (Format of an enum value)
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1036);
        Observer.Observe('1036', EnumCaptionsXo());
        GlobalLanguage(1040);
        Observer.Observe('1040', EnumCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('1036', 'All=fr-FR All|Main=fr-FR Main|English=en-US English|None=Source None|Old=fr-FR Old|NoAttr=fr-FR NoAttr|No=fr-FR No|OldOnly=fr-FR OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1040', 'All=it-IT All|Main=it-IT Main|English=en-US English|None=Source None|Old=it-IT Old|NoAttr=it-IT NoAttr|No=it-IT No|OldOnly=it-IT OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure EnumFormat_Read_EnglishFile_InEveryLanguage()
    // CLAIM: the en-US file gives the text in English and in a language without a file of its own; a unit with another source does not count (Format of an enum value)
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1033);
        Observer.Observe('1033', EnumCaptionsXo());
        GlobalLanguage(1030);
        Observer.Observe('1030', EnumCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('1033', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1030', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    local procedure OptionCaptionsXo() Result: Text
    var
        Row: Record "LT XO Row";
    begin
        Result := 'All=' + SelectStr(1, Format(Row.OptAll)) + '|' +
            'Main=' + SelectStr(1, Format(Row.OptMain)) + '|' +
            'English=' + SelectStr(1, Format(Row.OptEnglish)) + '|' +
            'None=' + SelectStr(1, Format(Row.OptNone)) + '|' +
            'Old=' + SelectStr(1, Format(Row.OptOld)) + '|' +
            'NoAttr=' + SelectStr(1, Format(Row.OptNoAttr)) + '|' +
            'No=' + SelectStr(1, Format(Row.OptNo)) + '|' +
            'OldOnly=' + SelectStr(1, Format(Row.OptOldOnly)) + '|' +
            'OldEnglish=' + SelectStr(1, Format(Row.OptOldEnglish)) + '|';
    end;

    local procedure ControlCaptionsXo() Result: Text
    var
        Card: TestPage "LT XO Card";
    begin
        Card.OpenView();
        Result := 'All=' + Card.All.Caption + '|' +
            'Main=' + Card.Main.Caption + '|' +
            'English=' + Card.English.Caption + '|' +
            'None=' + Card."None".Caption + '|' +
            'Old=' + Card.Old.Caption + '|' +
            'NoAttr=' + Card.NoAttr.Caption + '|' +
            'No=' + Card.No.Caption + '|' +
            'OldOnly=' + Card.OldOnly.Caption + '|' +
            'OldEnglish=' + Card.OldEnglish.Caption + '|';
        Card.Close();
    end;

    local procedure ColumnCaptionsXo() Result: Text
    var
        Columns: Query "LT XO Columns";
    begin
        Result := 'All=' + Columns.ColumnCaption(ColAll) + '|' +
            'Main=' + Columns.ColumnCaption(ColMain) + '|' +
            'English=' + Columns.ColumnCaption(ColEnglish) + '|' +
            'None=' + Columns.ColumnCaption(ColNone) + '|' +
            'Old=' + Columns.ColumnCaption(ColOld) + '|' +
            'NoAttr=' + Columns.ColumnCaption(ColNoAttr) + '|' +
            'No=' + Columns.ColumnCaption(ColNo) + '|' +
            'OldOnly=' + Columns.ColumnCaption(ColOldOnly) + '|' +
            'OldEnglish=' + Columns.ColumnCaption(ColOldEnglish) + '|';
    end;

    local procedure TableCaptionsXo() Result: Text
    var
        MainRow: Record "LT XO Main";
        EnglishRow: Record "LT XO English";
        OldRow: Record "LT XO Old";
    begin
        Result := 'Main=' + MainRow.TableCaption() + '|' +
            'English=' + EnglishRow.TableCaption() + '|' +
            'Old=' + OldRow.TableCaption() + '|';
    end;

    local procedure RecordRefCaptionsXo(): Text
    begin
        exit('Main=' + RecordRefCaptionXo(Database::"LT XO Main") + '|English=' + RecordRefCaptionXo(Database::"LT XO English") + '|Old=' + RecordRefCaptionXo(Database::"LT XO Old") + '|');
    end;

    local procedure RecordRefCaptionXo(TableNo: Integer): Text
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(TableNo);
        exit(RecRef.Caption());
    end;

    local procedure PageCaptionsXo() Result: Text
    var
        MainPage: TestPage "LT XO Main";
        EnglishPage: TestPage "LT XO English";
        OldPage: TestPage "LT XO Old";
    begin
        MainPage.OpenView();
        EnglishPage.OpenView();
        OldPage.OpenView();
        Result := 'Main=' + MainPage.Caption + '|' +
            'English=' + EnglishPage.Caption + '|' +
            'Old=' + OldPage.Caption + '|';
    end;

    [Test]
    procedure OptionFormat_Read_SameFilesAndUnits()
    // CLAIM: Format of an Option field takes its text from the same file and by the same rule for its unit as FieldCaption, in nine languages
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(3079);
        Observer.Observe('3079', OptionCaptionsXo());
        GlobalLanguage(1031);
        Observer.Observe('1031', OptionCaptionsXo());
        GlobalLanguage(2055);
        Observer.Observe('2055', OptionCaptionsXo());
        GlobalLanguage(1043);
        Observer.Observe('1043', OptionCaptionsXo());
        GlobalLanguage(2067);
        Observer.Observe('2067', OptionCaptionsXo());
        GlobalLanguage(1036);
        Observer.Observe('1036', OptionCaptionsXo());
        GlobalLanguage(1040);
        Observer.Observe('1040', OptionCaptionsXo());
        GlobalLanguage(1033);
        Observer.Observe('1033', OptionCaptionsXo());
        GlobalLanguage(1030);
        Observer.Observe('1030', OptionCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('3079', 'All=de-AT All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1031', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2055', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1043', 'All=nl All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2067', 'All=nl All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1036', 'All=fr-FR All|Main=fr-FR Main|English=en-US English|None=Source None|Old=fr-FR Old|NoAttr=fr-FR NoAttr|No=fr-FR No|OldOnly=fr-FR OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1040', 'All=it-IT All|Main=it-IT Main|English=en-US English|None=Source None|Old=it-IT Old|NoAttr=it-IT NoAttr|No=it-IT No|OldOnly=it-IT OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1033', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1030', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure ControlCaption_Read_SameFilesAndUnits()
    // CLAIM: Caption of a TestPage control takes its text from the same file and by the same rule for its unit as FieldCaption, in nine languages
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(3079);
        Observer.Observe('3079', ControlCaptionsXo());
        GlobalLanguage(1031);
        Observer.Observe('1031', ControlCaptionsXo());
        GlobalLanguage(2055);
        Observer.Observe('2055', ControlCaptionsXo());
        GlobalLanguage(1043);
        Observer.Observe('1043', ControlCaptionsXo());
        GlobalLanguage(2067);
        Observer.Observe('2067', ControlCaptionsXo());
        GlobalLanguage(1036);
        Observer.Observe('1036', ControlCaptionsXo());
        GlobalLanguage(1040);
        Observer.Observe('1040', ControlCaptionsXo());
        GlobalLanguage(1033);
        Observer.Observe('1033', ControlCaptionsXo());
        GlobalLanguage(1030);
        Observer.Observe('1030', ControlCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('3079', 'All=de-AT All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1031', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2055', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1043', 'All=nl All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2067', 'All=nl All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1036', 'All=fr-FR All|Main=fr-FR Main|English=en-US English|None=Source None|Old=fr-FR Old|NoAttr=fr-FR NoAttr|No=fr-FR No|OldOnly=fr-FR OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1040', 'All=it-IT All|Main=it-IT Main|English=en-US English|None=Source None|Old=it-IT Old|NoAttr=it-IT NoAttr|No=it-IT No|OldOnly=it-IT OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1033', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1030', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_Read_SameFilesAndUnits()
    // CLAIM: ColumnCaption of a Query column over a field takes its text from the same file and by the same rule for its unit as FieldCaption, in nine languages
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(3079);
        Observer.Observe('3079', ColumnCaptionsXo());
        GlobalLanguage(1031);
        Observer.Observe('1031', ColumnCaptionsXo());
        GlobalLanguage(2055);
        Observer.Observe('2055', ColumnCaptionsXo());
        GlobalLanguage(1043);
        Observer.Observe('1043', ColumnCaptionsXo());
        GlobalLanguage(2067);
        Observer.Observe('2067', ColumnCaptionsXo());
        GlobalLanguage(1036);
        Observer.Observe('1036', ColumnCaptionsXo());
        GlobalLanguage(1040);
        Observer.Observe('1040', ColumnCaptionsXo());
        GlobalLanguage(1033);
        Observer.Observe('1033', ColumnCaptionsXo());
        GlobalLanguage(1030);
        Observer.Observe('1030', ColumnCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('3079', 'All=de-AT All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1031', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2055', 'All=de-DE All|Main=de-DE Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1043', 'All=nl All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('2067', 'All=nl All|Main=nl-NL Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1036', 'All=fr-FR All|Main=fr-FR Main|English=en-US English|None=Source None|Old=fr-FR Old|NoAttr=fr-FR NoAttr|No=fr-FR No|OldOnly=fr-FR OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1040', 'All=it-IT All|Main=it-IT Main|English=en-US English|None=Source None|Old=it-IT Old|NoAttr=it-IT NoAttr|No=it-IT No|OldOnly=it-IT OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1033', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Expect('1030', 'All=en-US All|Main=en-US Main|English=en-US English|None=Source None|Old=en-US Old|NoAttr=en-US NoAttr|No=en-US No|OldOnly=Source OldOnly|OldEnglish=Source OldEnglish|');
        Observer.Verify();
    end;

    [Test]
    procedure TableCaption_Read_SameFilesAndUnits()
    // CLAIM: TableCaption takes its text from the same file and by the same rule for its unit as FieldCaption, in nine languages
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(3079);
        Observer.Observe('3079', TableCaptionsXo());
        GlobalLanguage(1031);
        Observer.Observe('1031', TableCaptionsXo());
        GlobalLanguage(2055);
        Observer.Observe('2055', TableCaptionsXo());
        GlobalLanguage(1043);
        Observer.Observe('1043', TableCaptionsXo());
        GlobalLanguage(2067);
        Observer.Observe('2067', TableCaptionsXo());
        GlobalLanguage(1036);
        Observer.Observe('1036', TableCaptionsXo());
        GlobalLanguage(1040);
        Observer.Observe('1040', TableCaptionsXo());
        GlobalLanguage(1033);
        Observer.Observe('1033', TableCaptionsXo());
        GlobalLanguage(1030);
        Observer.Observe('1030', TableCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('3079', 'Main=de-DE Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1031', 'Main=de-DE Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('2055', 'Main=de-DE Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1043', 'Main=nl-NL Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('2067', 'Main=nl-NL Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1036', 'Main=fr-FR Main|English=en-US English|Old=fr-FR Old|');
        Observer.Expect('1040', 'Main=it-IT Main|English=en-US English|Old=it-IT Old|');
        Observer.Expect('1033', 'Main=en-US Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1030', 'Main=en-US Main|English=en-US English|Old=en-US Old|');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefCaption_Read_SameFilesAndUnits()
    // CLAIM: RecordRef.Caption takes its text from the same file and by the same rule for its unit as FieldCaption, in nine languages
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(3079);
        Observer.Observe('3079', RecordRefCaptionsXo());
        GlobalLanguage(1031);
        Observer.Observe('1031', RecordRefCaptionsXo());
        GlobalLanguage(2055);
        Observer.Observe('2055', RecordRefCaptionsXo());
        GlobalLanguage(1043);
        Observer.Observe('1043', RecordRefCaptionsXo());
        GlobalLanguage(2067);
        Observer.Observe('2067', RecordRefCaptionsXo());
        GlobalLanguage(1036);
        Observer.Observe('1036', RecordRefCaptionsXo());
        GlobalLanguage(1040);
        Observer.Observe('1040', RecordRefCaptionsXo());
        GlobalLanguage(1033);
        Observer.Observe('1033', RecordRefCaptionsXo());
        GlobalLanguage(1030);
        Observer.Observe('1030', RecordRefCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('3079', 'Main=de-DE Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1031', 'Main=de-DE Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('2055', 'Main=de-DE Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1043', 'Main=nl-NL Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('2067', 'Main=nl-NL Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1036', 'Main=fr-FR Main|English=en-US English|Old=fr-FR Old|');
        Observer.Expect('1040', 'Main=it-IT Main|English=en-US English|Old=it-IT Old|');
        Observer.Expect('1033', 'Main=en-US Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1030', 'Main=en-US Main|English=en-US English|Old=en-US Old|');
        Observer.Verify();
    end;

    [Test]
    procedure PageCaption_Read_SameFilesAndUnits()
    // CLAIM: Caption of a TestPage takes its text from the same file and by the same rule for its unit as FieldCaption, in nine languages
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(3079);
        Observer.Observe('3079', PageCaptionsXo());
        GlobalLanguage(1031);
        Observer.Observe('1031', PageCaptionsXo());
        GlobalLanguage(2055);
        Observer.Observe('2055', PageCaptionsXo());
        GlobalLanguage(1043);
        Observer.Observe('1043', PageCaptionsXo());
        GlobalLanguage(2067);
        Observer.Observe('2067', PageCaptionsXo());
        GlobalLanguage(1036);
        Observer.Observe('1036', PageCaptionsXo());
        GlobalLanguage(1040);
        Observer.Observe('1040', PageCaptionsXo());
        GlobalLanguage(1033);
        Observer.Observe('1033', PageCaptionsXo());
        GlobalLanguage(1030);
        Observer.Observe('1030', PageCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('3079', 'Main=de-DE Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1031', 'Main=de-DE Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('2055', 'Main=de-DE Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1043', 'Main=nl-NL Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('2067', 'Main=nl-NL Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1036', 'Main=fr-FR Main|English=en-US English|Old=fr-FR Old|');
        Observer.Expect('1040', 'Main=it-IT Main|English=en-US English|Old=it-IT Old|');
        Observer.Expect('1033', 'Main=en-US Main|English=en-US English|Old=en-US Old|');
        Observer.Expect('1030', 'Main=en-US Main|English=en-US English|Old=en-US Old|');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_Enum_CaptionInForceOnly()
    // CLAIM: Evaluate into an Enum takes the caption of the file that Format reads (nl-NL file of a language without a neutral unit, en-US file in Danish) and not the source caption that it replaces
    var
        Observer: Codeunit "Probe Observer";
        Kind: Enum "LT XO Kind";
    begin
        GlobalLanguage(2067);
        Observer.Observe('nl', Format(Evaluate(Kind, 'nl-NL Main'), 0, 9) + Format(Evaluate(Kind, 'Source Main'), 0, 9));
        GlobalLanguage(1030);
        Observer.Observe('da', Format(Evaluate(Kind, 'en-US English'), 0, 9) + Format(Evaluate(Kind, 'Source English'), 0, 9));
        GlobalLanguage(1033);
        Observer.Observe('en', Format(Evaluate(Kind, 'en-US English'), 0, 9) + Format(Evaluate(Kind, 'Source English'), 0, 9));
        Observer.Expect('nl', 'truefalse');
        Observer.Expect('da', 'truefalse');
        Observer.Expect('en', 'truefalse');
        Observer.Verify();
    end;

    local procedure OddCaptionsXo(): Text
    var
        Row: Record "LT XO Odd";
    begin
        exit('GoodOld=' + Row.FieldCaption(GoodOld) + '|' +
            'OldGood=' + Row.FieldCaption(OldGood) + '|' +
            'BareGood=' + Row.FieldCaption(BareGood) + '|' +
            'BareBare=' + Row.FieldCaption(BareBare) + '|' +
            'GoodEmpty=' + Row.FieldCaption(GoodEmpty) + '|' +
            'NoSource=' + Row.FieldCaption(NoSource) + '|' +
            'Blanks=' + Row.FieldCaption(Blanks) + '|' +
            'Tab=' + Row.FieldCaption(Tab) + '|' +
            'LineEnd=' + Row.FieldCaption(LineEnd) + '|');
    end;

    local procedure ChineseCaptionsXo(): Text
    var
        Row: Record "LT XO Odd";
    begin
        exit('ZAll=' + Row.FieldCaption(ZAll) + '|' +
            'ZRegions=' + Row.FieldCaption(ZRegions) + '|' +
            'ZHans=' + Row.FieldCaption(ZHans) + '|' +
            'ZTaiwan=' + Row.FieldCaption(ZTaiwan) + '|' +
            'ZHant=' + Row.FieldCaption(ZHant) + '|' +
            'ZNone=' + Row.FieldCaption(ZNone) + '|');
    end;

    [Test]
    procedure FieldCaption_Read_RepeatedAndBlankUnits()
    // CLAIM: of units with one id a file of this app gives the first with translate="yes" and a text, and a file whose `original` names another app the last with a text; then the source of that unit decides in a file of this app; a target of white space gives no text
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1053);
        Observer.Observe('own file', OddCaptionsXo());
        GlobalLanguage(1045);
        Observer.Observe('file of another app', OddCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('own file', 'GoodOld=sv-SE GoodOld 1|OldGood=Source OldGood|BareGood=sv-SE BareGood 2|BareBare=Source BareBare|GoodEmpty=sv-SE GoodEmpty 1|NoSource=Source NoSource|Blanks=Source Blanks|Tab=Source Tab|LineEnd=Source LineEnd|');
        Observer.Expect('file of another app', 'GoodOld=pl-PL GoodOld 2|OldGood=pl-PL OldGood 2|BareGood=pl-PL BareGood 2|BareBare=pl-PL BareBare 2|GoodEmpty=pl-PL GoodEmpty 1|NoSource=pl-PL NoSource 1|Blanks=Source Blanks|Tab=Source Tab|LineEnd=Source LineEnd|');
        Observer.Verify();
    end;

    [Test]
    procedure Label_Read_RepeatedAndBlankUnits()
    // CLAIM: of units with one id a file of this app gives the first with translate="yes" and a text, and a file whose `original` names another app the last with a text; then the source of that unit decides in a file of this app; a target of white space gives no text
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XO Odd Labels";
    begin
        GlobalLanguage(1053);
        Observer.Observe('own file', Labels.ReadOdd());
        GlobalLanguage(1045);
        Observer.Observe('file of another app', Labels.ReadOdd());
        GlobalLanguage(1033);
        Observer.Expect('own file', 'GoodOld=sv-SE GoodOld 1|OldGood=Source OldGood|BareGood=sv-SE BareGood 2|BareBare=Source BareBare|GoodEmpty=sv-SE GoodEmpty 1|NoSource=Source NoSource|Blanks=Source Blanks|Tab=Source Tab|LineEnd=Source LineEnd|');
        Observer.Expect('file of another app', 'GoodOld=pl-PL GoodOld 2|OldGood=pl-PL OldGood 2|BareGood=pl-PL BareGood 2|BareBare=pl-PL BareBare 2|GoodEmpty=pl-PL GoodEmpty 1|NoSource=pl-PL NoSource 1|Blanks=Source Blanks|Tab=Source Tab|LineEnd=Source LineEnd|');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_Read_ChineseFiles()
    // CLAIM: under 2052 a caption is read from zh, zh-CN, zh-Hans and zh-TW (the file of the primary language 1028), in this order; the file for zh-Hant gives no text
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(2052);
        Observer.Observe('2052', ChineseCaptionsXo());
        GlobalLanguage(1033);
        Observer.Expect('2052', 'ZAll=zh ZAll|ZRegions=zh-CN ZRegions|ZHans=zh-Hans ZHans|ZTaiwan=zh-TW ZTaiwan|ZHant=Source ZHant|ZNone=Source ZNone|');
        Observer.Verify();
    end;

    [Test]
    procedure Label_Read_ChineseFiles()
    // CLAIM: under 2052 a Label reads zh-CN, then zh-TW (the file of the primary language 1028), and passes over zh, zh-Hans and zh-Hant
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XO Odd Labels";
    begin
        GlobalLanguage(2052);
        Observer.Observe('2052', Labels.ReadChinese());
        GlobalLanguage(1033);
        Observer.Expect('2052', 'ZAll=zh-CN ZAll|ZRegions=zh-CN ZRegions|ZHans=zh-TW ZHans|ZTaiwan=zh-TW ZTaiwan|ZHant=Source ZHant|ZNone=Source ZNone|');
        Observer.Verify();
    end;

    [Test]
    procedure Label_Read_MaxLength_WholeSourceCutTarget()
    // CLAIM: the source of a unit is compared with the whole text of a Label that its MaxLength cuts, and the target is cut to that length
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XO Odd Labels";
    begin
        GlobalLanguage(1053);
        Observer.Observe('own file', Labels.ReadLong());
        GlobalLanguage(1045);
        Observer.Observe('file of another app', Labels.ReadLong());
        GlobalLanguage(1030);
        Observer.Observe('no unit', Labels.ReadLong());
        GlobalLanguage(1033);
        Observer.Expect('own file', 'Full=sv-SE Lo|Cut=Source L|');
        Observer.Expect('file of another app', 'Full=pl-PL Lo|Cut=pl-PL Lo|');
        Observer.Expect('no unit', 'Full=Source L|Cut=Source L|');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_Read_FieldWithoutCaption_AndOfExtension()
    // CLAIM: a field without a Caption takes the unit whatever its source, and a field that a table extension of this app adds takes the unit under the name of the table
    var
        Observer: Codeunit "Probe Observer";
        Bare: Record "LT XO Plain";
        Row: Record "LT XO Odd";
    begin
        GlobalLanguage(1033);
        Observer.Observe('1033', Bare.FieldCaption(Plain) + '|' + Row.FieldCaption(Added));
        GlobalLanguage(1030);
        Observer.Observe('1030', Bare.FieldCaption(Plain) + '|' + Row.FieldCaption(Added));
        GlobalLanguage(1053);
        Observer.Observe('1053', Bare.FieldCaption(Plain) + '|' + Row.FieldCaption(Added));
        GlobalLanguage(1045);
        Observer.Observe('1045', Bare.FieldCaption(Plain) + '|' + Row.FieldCaption(Added));
        GlobalLanguage(1033);
        Observer.Expect('1033', 'en-US Plain|en-US Added');
        Observer.Expect('1030', 'en-US Plain|en-US Added');
        Observer.Expect('1053', 'sv-SE Plain|en-US Added');
        Observer.Expect('1045', 'pl-PL Plain|en-US Added');
        Observer.Verify();
    end;

    [Test]
    procedure Label_Read_LocalLabel_EnglishFile()
    // CLAIM: a Label declared in a procedure takes the unit of the en-US file too, also as an argument of StrSubstNo
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XO Odd Labels";
    begin
        GlobalLanguage(1033);
        Observer.Observe('1033', StrSubstNo('<%1>', Labels.LocalLabel()));
        GlobalLanguage(1030);
        Observer.Observe('1030', StrSubstNo('<%1>', Labels.LocalLabel()));
        GlobalLanguage(1033);
        Observer.Expect('1033', '<en-US Local>');
        Observer.Expect('1030', '<en-US Local>');
        Observer.Verify();
    end;

    [Test]
    procedure EnumReaders_Read_ExtendedEnum_EnglishFile()
    // CLAIM: Format, Evaluate and FieldRef.OptionCaption give the en-US caption of a value of an extended enum, in English and in a language without a file; a value that an extension of this app adds has its unit under the name of the enum, and one under the name of the extension does not count
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XO Odd";
        Kind: Enum "LT XO Open";
        RecRef: RecordRef;
    begin
        RecRef.Open(Database::"LT XO Odd", true);
        GlobalLanguage(1033);
        Observer.Observe('1033 Format', Format(Enum::"LT XO Open"::Base) + '|' + Format(Enum::"LT XO Open"::Added) + '|' + Format(Enum::"LT XO Open"::ByExtension));
        Observer.Observe('1033 Evaluate', Format(Evaluate(Kind, 'en-US Added'), 0, 9) + Format(Evaluate(Kind, 'Source Added'), 0, 9));
        Observer.Observe('1033 OptionCaption', RecRef.Field(Row.FieldNo(Kind)).OptionCaption());
        GlobalLanguage(1030);
        Observer.Observe('1030 Format', Format(Enum::"LT XO Open"::Base) + '|' + Format(Enum::"LT XO Open"::Added) + '|' + Format(Enum::"LT XO Open"::ByExtension));
        Observer.Observe('1030 Evaluate', Format(Evaluate(Kind, 'en-US Added'), 0, 9) + Format(Evaluate(Kind, 'Source Added'), 0, 9));
        Observer.Observe('1030 OptionCaption', RecRef.Field(Row.FieldNo(Kind)).OptionCaption());
        GlobalLanguage(1033);
        Observer.Expect('1033 Format', 'en-US Base|en-US Added|Source ByExtension');
        Observer.Expect('1033 Evaluate', 'truefalse');
        Observer.Expect('1033 OptionCaption', 'en-US Base,en-US Added,Source ByExtension');
        Observer.Expect('1030 Format', 'en-US Base|en-US Added|Source ByExtension');
        Observer.Expect('1030 Evaluate', 'truefalse');
        Observer.Expect('1030 OptionCaption', 'en-US Base,en-US Added,Source ByExtension');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_Read_MaxLength_WholeSourceCutTarget()
    // CLAIM: the source of a unit is compared with the whole text of a Caption that its MaxLength cuts, and the target is cut to that length, in the file of the language, in a file of another app and in the en-US file
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XO Odd";
    begin
        GlobalLanguage(1053);
        Observer.Observe('1053', 'LongFits=' + Row.FieldCaption(LongFits) + '|' + 'LongOver=' + Row.FieldCaption(LongOver) + '|' + 'LongCut=' + Row.FieldCaption(LongCut) + '|' + 'LongOld=' + Row.FieldCaption(LongOld) + '|' + 'ShortOver=' + Row.FieldCaption(ShortOver) + '|');
        GlobalLanguage(1045);
        Observer.Observe('1045', 'LongFits=' + Row.FieldCaption(LongFits) + '|' + 'LongOver=' + Row.FieldCaption(LongOver) + '|' + 'LongCut=' + Row.FieldCaption(LongCut) + '|' + 'LongOld=' + Row.FieldCaption(LongOld) + '|' + 'ShortOver=' + Row.FieldCaption(ShortOver) + '|');
        GlobalLanguage(1033);
        Observer.Observe('1033', 'LongFits=' + Row.FieldCaption(LongFits) + '|' + 'LongOver=' + Row.FieldCaption(LongOver) + '|' + 'LongCut=' + Row.FieldCaption(LongCut) + '|' + 'LongOld=' + Row.FieldCaption(LongOld) + '|' + 'ShortOver=' + Row.FieldCaption(ShortOver) + '|');
        GlobalLanguage(1030);
        Observer.Observe('1030', 'LongFits=' + Row.FieldCaption(LongFits) + '|' + 'LongOver=' + Row.FieldCaption(LongOver) + '|' + 'LongCut=' + Row.FieldCaption(LongCut) + '|' + 'LongOld=' + Row.FieldCaption(LongOld) + '|' + 'ShortOver=' + Row.FieldCaption(ShortOver) + '|');
        GlobalLanguage(1031);
        Observer.Observe('1031', 'LongFits=' + Row.FieldCaption(LongFits) + '|' + 'LongOver=' + Row.FieldCaption(LongOver) + '|' + 'LongCut=' + Row.FieldCaption(LongCut) + '|' + 'LongOld=' + Row.FieldCaption(LongOld) + '|' + 'ShortOver=' + Row.FieldCaption(ShortOver) + '|');
        GlobalLanguage(1033);
        Observer.Expect('1053', 'LongFits=sv-SE|LongOver=sv-SE Lo|LongCut=Source L|LongOld=Source L|ShortOver=sv-SE Sh|');
        Observer.Expect('1045', 'LongFits=pl-PL|LongOver=pl-PL Lo|LongCut=pl-PL|LongOld=pl-PL|ShortOver=pl-PL Sh|');
        Observer.Expect('1033', 'LongFits=en-US|LongOver=en-US Lo|LongCut=Source L|LongOld=Source L|ShortOver=en-US Sh|');
        Observer.Expect('1030', 'LongFits=en-US|LongOver=en-US Lo|LongCut=Source L|LongOld=Source L|ShortOver=en-US Sh|');
        Observer.Expect('1031', 'LongFits=en-US|LongOver=en-US Lo|LongCut=Source L|LongOld=Source L|ShortOver=en-US Sh|');
        Observer.Verify();
    end;

    [Test]
    procedure TableCaption_Read_MaxLength_WholeSourceCutTarget()
    // CLAIM: the source of a unit is compared with the whole text of a table Caption that its MaxLength cuts, and the target is cut
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XO Odd";
    begin
        GlobalLanguage(1053);
        Observer.Observe('1053', Row.TableCaption());
        GlobalLanguage(1045);
        Observer.Observe('1045', Row.TableCaption());
        GlobalLanguage(1033);
        Observer.Observe('1033', Row.TableCaption());
        GlobalLanguage(1030);
        Observer.Observe('1030', Row.TableCaption());
        GlobalLanguage(1031);
        Observer.Observe('1031', Row.TableCaption());
        GlobalLanguage(1033);
        Observer.Expect('1053', 'sv-SE');
        Observer.Expect('1045', 'pl-PL Lo');
        Observer.Expect('1033', 'en-US');
        Observer.Expect('1030', 'en-US');
        Observer.Expect('1031', 'en-US');
        Observer.Verify();
    end;

    [Test]
    procedure EnumReaders_Read_MaxLength_WholeSourceWholeTarget()
    // CLAIM: the source of a unit is compared with the whole text of the Caption of an enum value with a MaxLength, and a target longer than that is not cut; Evaluate takes the text that Format gives
    var
        Observer: Codeunit "Probe Observer";
        Kind: Enum "LT XO Long";
    begin
        GlobalLanguage(1053);
        Observer.Observe('1053', Format(Kind::LongValue) + '|' + Format(Evaluate(Kind, Format(Kind::LongValue)), 0, 9));
        GlobalLanguage(1045);
        Observer.Observe('1045', Format(Kind::LongValue) + '|' + Format(Evaluate(Kind, Format(Kind::LongValue)), 0, 9));
        GlobalLanguage(1033);
        Observer.Observe('1033', Format(Kind::LongValue) + '|' + Format(Evaluate(Kind, Format(Kind::LongValue)), 0, 9));
        GlobalLanguage(1030);
        Observer.Observe('1030', Format(Kind::LongValue) + '|' + Format(Evaluate(Kind, Format(Kind::LongValue)), 0, 9));
        GlobalLanguage(1031);
        Observer.Observe('1031', Format(Kind::LongValue) + '|' + Format(Evaluate(Kind, Format(Kind::LongValue)), 0, 9));
        GlobalLanguage(1033);
        Observer.Expect('1053', 'sv-SE|true');
        Observer.Expect('1045', 'pl-PL LongValue|true');
        Observer.Expect('1033', 'en-US|true');
        Observer.Expect('1030', 'en-US|true');
        Observer.Expect('1031', 'en-US|true');
        Observer.Verify();
    end;

    [Test]
    procedure EnumFormat_Read_MaxLength_NoUnit()
    // CLAIM: the Caption of an enum value longer than its MaxLength, without a unit
    var
        Observer: Codeunit "Probe Observer";
        Kind: Enum "LT XO Long";
    begin
        GlobalLanguage(1053);
        Observer.Observe('1053', Format(Kind::LongBare));
        GlobalLanguage(1033);
        Observer.Observe('1033', Format(Kind::LongBare));
        GlobalLanguage(1033);
        Observer.Expect('1053', 'Source L');
        Observer.Expect('1033', 'Source L');
        Observer.Verify();
    end;

    [Test]
    procedure PageAndControlCaption_Read_MaxLength_WholeSourceCutTarget()
    // CLAIM: the source of a unit is compared with the whole text of a page or control Caption that its MaxLength cuts, and the target is cut
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalLanguage(1053);
        Observer.Observe('1053', LongPageXo());
        GlobalLanguage(1045);
        Observer.Observe('1045', LongPageXo());
        GlobalLanguage(1033);
        Observer.Observe('1033', LongPageXo());
        GlobalLanguage(1030);
        Observer.Observe('1030', LongPageXo());
        GlobalLanguage(1031);
        Observer.Observe('1031', LongPageXo());
        GlobalLanguage(1033);
        Observer.Expect('1053', 'sv-SE|sv-SE');
        Observer.Expect('1045', 'pl-PL Lo|pl-PL Lo');
        Observer.Expect('1033', 'en-US|en-US');
        Observer.Expect('1030', 'en-US|en-US');
        Observer.Expect('1031', 'en-US|en-US');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_Read_MaxLength_WholeSourceCutTarget()
    // CLAIM: the source of a unit is compared with the whole text of the Caption of a field that its MaxLength cuts, and the target is cut, in ColumnCaption of a query column
    var
        Observer: Codeunit "Probe Observer";
        Columns: Query "LT XO Columns";
    begin
        GlobalLanguage(1053);
        Observer.Observe('1053', Columns.ColumnCaption(LongCol));
        GlobalLanguage(1045);
        Observer.Observe('1045', Columns.ColumnCaption(LongCol));
        GlobalLanguage(1033);
        Observer.Observe('1033', Columns.ColumnCaption(LongCol));
        GlobalLanguage(1030);
        Observer.Observe('1030', Columns.ColumnCaption(LongCol));
        GlobalLanguage(1031);
        Observer.Observe('1031', Columns.ColumnCaption(LongCol));
        GlobalLanguage(1033);
        Observer.Expect('1053', 'sv-SE');
        Observer.Expect('1045', 'pl-PL Lo');
        Observer.Expect('1033', 'en-US');
        Observer.Expect('1030', 'en-US');
        Observer.Expect('1031', 'en-US');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_Read_CaptionML_ChineseFallsBackToTheTaiwanEntry()
    // CLAIM: under 2052 a CaptionML without a CHS entry gives the CHT entry, for a query column over a field and over a FlowField of it; with both entries it gives the CHS entry
    var
        Observer: Codeunit "Probe Observer";
        Columns: Query "LT XO Columns";
    begin
        GlobalLanguage(2052);
        Observer.Observe('2052', Columns.ColumnCaption(ChtOnly) + '|' + Columns.ColumnCaption(ChsToo) + '|' + Columns.ColumnCaption(ChtFlow));
        GlobalLanguage(1033);
        Observer.Observe('1033', Columns.ColumnCaption(ChtOnly) + '|' + Columns.ColumnCaption(ChsToo) + '|' + Columns.ColumnCaption(ChtFlow));
        GlobalLanguage(1033);
        Observer.Expect('2052', 'CHT entry|CHS entry|CHT entry');
        Observer.Expect('1033', 'Source ChtOnly|Source ChsToo|Source ChtOnly');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_Read_CaptionML_Taiwan()
    // CLAIM: under 1028 a CaptionML gives the CHT entry, for a query column over a field and over a FlowField of it
    var
        Observer: Codeunit "Probe Observer";
        Columns: Query "LT XO Columns";
    begin
        GlobalLanguage(1028);
        Observer.Observe('1028', Columns.ColumnCaption(ChtOnly) + '|' + Columns.ColumnCaption(ChsToo) + '|' + Columns.ColumnCaption(ChtFlow));
        GlobalLanguage(1033);
        Observer.Expect('1028', 'CHT entry|CHT entry|CHT entry');
        Observer.Verify();
    end;

    local procedure LongPageXo() Result: Text
    var
        Card: TestPage "LT XO Card";
    begin
        Card.OpenView();
        Result := Card.Caption + '|' + Card.LongControl.Caption;
        Card.Close();
    end;
}
