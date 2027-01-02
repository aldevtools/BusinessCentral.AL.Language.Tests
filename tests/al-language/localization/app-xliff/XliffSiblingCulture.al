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
//   - <reader>_Read_OwnFiles*, *NeutralFile*, *AnotherApp*, *EnglishFile*: the app tests/al-language-xapp-xliff-order (objects 65194-65196) with
//     units in up to seven files: the order of the files of one app, and which units count. The texts of the cases are in its XoFixture.al.
//     Languages: 3079, 1031 and 2055 (de-AT and de-DE file), 1043 and 2067 (nl and nl-NL), 1036 (fr-FR, written for another app), 1040
//     (it-IT without `original`), 1033 (en-US) and 1030 (no file).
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
}
