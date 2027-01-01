// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/reportinstance-formatregion-method
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer", codeunit 60019 ALTFixtureCleanup
// local object: the tests need reports that set the culture per document, and an Enum with captions in the languages.
// The readers SaveAsXml, Columns and HeaderFacts are those of codeunit 81071 "BD Region Helper", whose file holds a SingleInstance log of its own tests.
// Probe (al-runner 6924): the standard document reports set CurrReport.Language and then CurrReport.FormatRegion in OnAfterGetRecord of the
//   document, from the language code and the format region of the customer. BDRegionTests.Codeunit.al measures pairs such as 1043 with nl-NL,
//   set once in OnPreReport; ReportLanguageNotRunFormats.al measures 2067 with nl-BE in a SaveAs only. This file measures:
//   Pair_<language>_<region>_<start>_<result>: one pair set in OnPreReport, for the languages and regions of Belgium and Switzerland, a language with
//     the region of another country, and 1033 with nl-BE. Starts: SaveAs to Xml, Run, and RunModal of a variable for the two Belgian pairs.
//   Docs_<sequence>_<start>_<result>: one to three documents in one report, the pair set in OnAfterGetRecord of each document: the same pair, another pair
//     in the next document, a document that sets nothing after one that did, only a language, only a region, the region before the language.
//   Each trigger gives CurrReport.Language, CurrReport.FormatRegion and the Format texts of a Decimal, Date, DateTime, Time, Boolean, Option and
//   Enum; the SaveAs tests also give the header, the DataItem tags and the columns of the dataset. The session language is 1033.
// Result (27.5, 28.5 and 29.0): the pair that was set last holds in every trigger after it, also in the next document, until another one is set.
//   A language and a region are kept apart: a document that sets only one of them keeps the other. The language gives the names of months and
//   days, Yes and the Enum caption; the region gives the separators and the order of a date, also in the date, time and decimal columns of the
//   dataset. SaveAs, Run and RunModal give the same texts. After the report the session has its own language and formats again.
//   Region de-BE is refused (ReportFormatCultureNotFound, "not supported by the current platform"). That is measured on the CI hosts only, which
//   run BC on Linux; whether BC on Windows accepts it is not measured.
//   Between the versions one value differs: the group separator of fr-FR is U+202F on 27.5 and 28.5, and U+00A0 on 29.0. For fr-CH it is U+00A0 on all
//   three, also from the CI hosts; the note in BDRegionTests.Codeunit.al on fr-CH gives older readings, and BC 29 on Windows is not measured.
// BC versions: 27-29

enum 87497 "LT RBR Kind"
{
    Extensible = false;

    value(0; " ") { Caption = ' ', Locked = true; }
    value(1; Invoice) { CaptionML = ENU = 'Invoice en', NLB = 'Invoice nlb', FRB = 'Invoice frb', NLD = 'Invoice nld', FRA = 'Invoice fra', DEU = 'Invoice deu'; }
}

codeunit 87498 "LT RBR Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        PrePair: Text;
        DocPairs: List of [Text];

    // A pair is language|region. An empty language or region is not set; a leading ! sets the region before the language.
    // Pairs: the pair of OnPreReport, then # and the pairs of the documents, joined with ;.
    procedure Configure(Pairs: Text)
    begin
        Entries := '';
        PrePair := Pairs.Split('#').Get(1);
        DocPairs := Pairs.Split('#').Get(2).Split(';');
    end;

    procedure BeforeReport(): Text
    begin
        exit(PrePair);
    end;

    procedure Documents(): Integer
    begin
        exit(DocPairs.Count());
    end;

    procedure Document(Number: Integer): Text
    begin
        exit(DocPairs.Get(Number));
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure Texts(): Text
    var
        D: Date;
        Opt: Option " ",Invoice;
    begin
        D := DMY2Date(5, 3, 2024);
        Opt := Opt::Invoice;
        exit(Format(1234567.891) + '#' + Format(-1234.5, 0, '<Precision,2:2><Standard Format,0>') + '#' + Format(D) + '#' + Format(D, 0, 4) + '#' +
            Format(D, 0, '<Month Text> <Weekday Text>') + '#' + Format(CreateDateTime(D, 143015T)) + '#' + Format(090507T) + '#' + Format(true) + '#' +
            Format(Opt) + '#' + Format(Enum::"LT RBR Kind"::Invoice) + '#' + StrSubstNo('%1 %2', 1234.5, D));
    end;
}

report 87495 "LT RBR Data Rpt"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Doc; Integer)
        {
            DataItemTableView = sorting(Number);
            column(DecC; 1234.5) { }
            column(DateC; DateVar) { }
            column(TimeC; TimeVar) { }
            column(StampC; StampVar) { }
            column(BoolC; true) { }
            column(KindC; KindVar) { }
            column(TextC; TextVar) { }

            dataitem(Line; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(LineDecC; -1234567.891) { }
                column(LineDateC; DateVar) { }
                column(LineTextC; TextVar) { }

                trigger OnAfterGetRecord()
                begin
                    TextVar := Log.Texts();
                    Note('line');
                end;
            }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 1, Log.Documents());
            end;

            trigger OnAfterGetRecord()
            begin
                Note('doc' + Format(Number) + ' before');
                SetCulture(Log.Document(Number));
                DateVar := DMY2Date(5, 3, 2024);
                TimeVar := 143015T;
                StampVar := CreateDateTime(DateVar, TimeVar);
                KindVar := KindVar::Invoice;
                TextVar := Log.Texts();
                Note('doc' + Format(Number) + ' after');
            end;
        }
    }

    var
        Log: Codeunit "LT RBR Log";
        DateVar: Date;
        TimeVar: Time;
        StampVar: DateTime;
        KindVar: Enum "LT RBR Kind";
        TextVar: Text;

    trigger OnPreReport()
    begin
        SetCulture(Log.BeforeReport());
        Note('pre');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    local procedure SetCulture(Pair: Text)
    var
        LanguageId: Integer;
        RegionFirst: Boolean;
    begin
        if Pair = '' then
            exit;
        RegionFirst := Pair.StartsWith('!');
        Pair := Pair.TrimStart('!');
        if Evaluate(LanguageId, Pair.Split('|').Get(1)) then;
        if RegionFirst and (Pair.Split('|').Get(2) <> '') then
            CurrReport.FormatRegion := Pair.Split('|').Get(2);
        if LanguageId <> 0 then
            CurrReport.Language := LanguageId;
        if not RegionFirst and (Pair.Split('|').Get(2) <> '') then
            CurrReport.FormatRegion := Pair.Split('|').Get(2);
    end;

    local procedure Note(Step: Text)
    begin
        Log.Add(Step + ' ' + Format(CurrReport.Language, 0, 9) + ' [' + CurrReport.FormatRegion + '] ' + Log.Texts());
    end;
}

report 87496 "LT RBR Proc Rpt"
{
    UsageCategory = None;
    UseRequestPage = false;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Doc; Integer)
        {
            DataItemTableView = sorting(Number);

            dataitem(Line; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));

                trigger OnAfterGetRecord()
                begin
                    TextVar := Log.Texts();
                    Note('line');
                end;
            }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 1, Log.Documents());
            end;

            trigger OnAfterGetRecord()
            begin
                Note('doc' + Format(Number) + ' before');
                SetCulture(Log.Document(Number));
                DateVar := DMY2Date(5, 3, 2024);
                TimeVar := 143015T;
                StampVar := CreateDateTime(DateVar, TimeVar);
                KindVar := KindVar::Invoice;
                TextVar := Log.Texts();
                Note('doc' + Format(Number) + ' after');
            end;
        }
    }

    var
        Log: Codeunit "LT RBR Log";
        DateVar: Date;
        TimeVar: Time;
        StampVar: DateTime;
        KindVar: Enum "LT RBR Kind";
        TextVar: Text;

    trigger OnPreReport()
    begin
        SetCulture(Log.BeforeReport());
        Note('pre');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    local procedure SetCulture(Pair: Text)
    var
        LanguageId: Integer;
        RegionFirst: Boolean;
    begin
        if Pair = '' then
            exit;
        RegionFirst := Pair.StartsWith('!');
        Pair := Pair.TrimStart('!');
        if Evaluate(LanguageId, Pair.Split('|').Get(1)) then;
        if RegionFirst and (Pair.Split('|').Get(2) <> '') then
            CurrReport.FormatRegion := Pair.Split('|').Get(2);
        if LanguageId <> 0 then
            CurrReport.Language := LanguageId;
        if not RegionFirst and (Pair.Split('|').Get(2) <> '') then
            CurrReport.FormatRegion := Pair.Split('|').Get(2);
    end;

    local procedure Note(Step: Text)
    begin
        Log.Add(Step + ' ' + Format(CurrReport.Language, 0, 9) + ' [' + CurrReport.FormatRegion + '] ' + Log.Texts());
    end;
}

codeunit 87494 "LT RBR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
        Log: Codeunit "LT RBR Log";

    local procedure Initialize()
    begin
        FixtureCleanup.Initialize();
        Log.Take();
    end;

    [TryFunction]
    local procedure TrySaveAs(var Xml: Text)
    begin
        Xml := SaveAsXml(Report::"LT RBR Data Rpt");
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Report.Run(Report::"LT RBR Proc Rpt", false);
    end;

    [TryFunction]
    local procedure TryRunModal(var Rpt: Report "LT RBR Proc Rpt")
    begin
        Rpt.RunModal();
    end;

    local procedure Start(var Observer: Codeunit "Probe Observer"; Pairs: Text; Way: Text)
    var
        Rpt: Report "LT RBR Proc Rpt";
        Before: Integer;
        Xml: Text;
        Ok: Boolean;
    begin
        Initialize();
        Before := GlobalLanguage();
        GlobalLanguage(1033);
        Log.Configure(Pairs);
        ClearLastError();
        case Way of
            'SaveAs':
                Ok := TrySaveAs(Xml);
            'Run':
                Ok := TryRun();
            'RunModal':
                Ok := TryRunModal(Rpt);
        end;
        Observer.Observe('ok', Format(Ok, 0, 9));
        if not Ok then
            Observer.ObserveError('start');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', Format(GlobalLanguage(), 0, 9) + ' ' + Log.Texts());
        if Way = 'SaveAs' then begin
            Observer.Observe('header', HeaderFacts(Xml));
            Observer.Observe('items', DataItems(Xml));
            Observer.Observe('columns', Columns(Xml));
        end;
        GlobalLanguage(Before);
    end;

    // The SaveAs Xml text read as UTF-8, lines joined with |.
    local procedure SaveAsXml(ReportId: Integer): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
        Result: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        Report.SaveAs(ReportId, '', ReportFormat::Xml, OutS);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Result += Line.Trim() + '|';
        end;
        exit(Result);
    end;

    // The columns of the dataset as name[attributes]=value; (the text between <Column name=" and </Column>).
    local procedure Columns(Xml: Text): Text
    var
        At: Integer;
        Piece: Text;
        Result: Text;
        Close: Integer;
    begin
        At := StrPos(Xml, '<Column name="');
        while At > 0 do begin
            Xml := CopyStr(Xml, At + StrLen('<Column name="'));
            Close := StrPos(Xml, '</Column>');
            if Close = 0 then
                exit(Result + '<unclosed>');
            Piece := CopyStr(Xml, 1, Close - 1);
            Result += Piece.Replace('">', '=').Replace('" ', '[').Replace('="', ':') + ';';
            Xml := CopyStr(Xml, Close);
            At := StrPos(Xml, '<Column name="');
        end;
        exit(Result);
    end;

    // The lines of the header (before <DataItems>) that name a region, a language or a culture, and the ReportDataSet start tag.
    local procedure HeaderFacts(Xml: Text): Text
    var
        Parts: List of [Text];
        Part: Text;
        Result: Text;
        At: Integer;
    begin
        At := StrPos(Xml, '<DataItems>');
        if At > 0 then
            Xml := CopyStr(Xml, 1, At - 1);
        Parts := Xml.Split('|');
        foreach Part in Parts do
            if Part.StartsWith('<ReportDataSet') or Part.Contains('egion') or Part.Contains('anguage') or Part.Contains('ulture') then
                Result += Part.Replace(' id="', ' id:').Replace('" ', ' ') + '|';
        exit(Result);
    end;

    // The DataItem tags of the dataset, in order, without tableId (written from BC 28 on, pinned by TestReportSaveAsDatasetContracts.al).
    local procedure DataItems(Xml: Text) Result: Text
    var
        Part: Text;
    begin
        foreach Part in Xml.Split('|') do
            if Part.StartsWith('<DataItem ') then
                Result += Part.Replace(' tableId="2000000026"', '').Replace('" ', ' ') + '|';
    end;

    [Test]
    procedure Pair_2067_nlBE_SaveAs_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 2067, then region nl-BE; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2067|nl-BE#', 'SaveAs');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc1 before 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc1 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;post 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Expect('header', '<ReportDataSet name="LT RBR Data Rpt id:87495 language="nl-BE formatRegion="nl-BE">|<ExtensionName>AL Language Coverage Tests by AL Language</ExtensionName>|<ExtensionPublisher>AL Language</ExtensionPublisher>|<Language>nl-BE</Language>|<FormatRegion>nl-BE</FormatRegion>|');
        Observer.Expect('items', '<DataItem language="nl-BE formatRegion="nl-BE name="Doc">|<DataItem name="Line">|');
        Observer.Expect('columns', 'DecC[decimalformatter:#,##0.00=1234,5;DateC=5/03/2024;TimeC=14:30:15;StampC=5/03/2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;LineDecC[decimalformatter:#,##0.00=-1234567,891;LineDateC=5/03/2024;LineTextC=1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_2067_nlBE_Run_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 2067, then region nl-BE; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2067|nl-BE#', 'Run');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc1 before 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc1 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;post 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_2067_nlBE_RunModal_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 2067, then region nl-BE; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2067|nl-BE#', 'RunModal');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc1 before 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc1 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;post 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_2060_frBE_SaveAs_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 2060, then region fr-BE; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2060|fr-BE#', 'SaveAs');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;doc1 before 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;doc1 after 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;line 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;post 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Expect('header', '<ReportDataSet name="LT RBR Data Rpt id:87495 language="fr-BE formatRegion="fr-BE">|<ExtensionName>AL Language Coverage Tests by AL Language</ExtensionName>|<ExtensionPublisher>AL Language</ExtensionPublisher>|<Language>fr-BE</Language>|<FormatRegion>fr-BE</FormatRegion>|');
        Observer.Expect('items', '<DataItem language="fr-BE formatRegion="fr-BE name="Doc">|<DataItem name="Line">|');
        Observer.Expect('columns', 'DecC[decimalformatter:#,##0.00=1234,5;DateC=5/03/2024;TimeC=14:30:15;StampC=5/03/2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;LineDecC[decimalformatter:#,##0.00=-1234567,891;LineDateC=5/03/2024;LineTextC=1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_2060_frBE_Run_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 2060, then region fr-BE; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2060|fr-BE#', 'Run');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;doc1 before 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;doc1 after 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;line 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;post 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_2060_frBE_RunModal_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 2060, then region fr-BE; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2060|fr-BE#', 'RunModal');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;doc1 before 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;doc1 after 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;line 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;post 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_2067_frBE_SaveAs_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 2067, then region fr-BE; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2067|fr-BE#', 'SaveAs');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 2067 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1 234,5 05/03/24;doc1 before 2067 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1 234,5 05/03/24;doc1 after 2067 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1 234,5 05/03/24;line 2067 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1 234,5 05/03/24;post 2067 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1 234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Expect('header', '<ReportDataSet name="LT RBR Data Rpt id:87495 language="nl-BE formatRegion="fr-BE">|<ExtensionName>AL Language Coverage Tests by AL Language</ExtensionName>|<ExtensionPublisher>AL Language</ExtensionPublisher>|<Language>nl-BE</Language>|<FormatRegion>fr-BE</FormatRegion>|');
        Observer.Expect('items', '<DataItem language="nl-BE formatRegion="fr-BE name="Doc">|<DataItem name="Line">|');
        Observer.Expect('columns', 'DecC[decimalformatter:#,##0.00=1234,5;DateC=5/03/2024;TimeC=14:30:15;StampC=5/03/2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1 234 567,891#-1 234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1 234,5 05/03/24;LineDecC[decimalformatter:#,##0.00=-1234567,891;LineDateC=5/03/2024;LineTextC=1 234 567,891#-1 234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1 234,5 05/03/24;');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_2067_frBE_Run_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 2067, then region fr-BE; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2067|fr-BE#', 'Run');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 2067 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1 234,5 05/03/24;doc1 before 2067 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1 234,5 05/03/24;doc1 after 2067 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1 234,5 05/03/24;line 2067 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1 234,5 05/03/24;post 2067 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1 234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_2060_nlBE_SaveAs_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 2060, then region nl-BE; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2060|nl-BE#', 'SaveAs');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 2060 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;doc1 before 2060 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;doc1 after 2060 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;line 2060 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;post 2060 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Expect('header', '<ReportDataSet name="LT RBR Data Rpt id:87495 language="fr-BE formatRegion="nl-BE">|<ExtensionName>AL Language Coverage Tests by AL Language</ExtensionName>|<ExtensionPublisher>AL Language</ExtensionPublisher>|<Language>fr-BE</Language>|<FormatRegion>nl-BE</FormatRegion>|');
        Observer.Expect('items', '<DataItem language="fr-BE formatRegion="nl-BE name="Doc">|<DataItem name="Line">|');
        Observer.Expect('columns', 'DecC[decimalformatter:#,##0.00=1234,5;DateC=5/03/2024;TimeC=14:30:15;StampC=5/03/2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;LineDecC[decimalformatter:#,##0.00=-1234567,891;LineDateC=5/03/2024;LineTextC=1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_2060_nlBE_Run_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 2060, then region nl-BE; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2060|nl-BE#', 'Run');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 2060 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;doc1 before 2060 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;doc1 after 2060 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;line 2060 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;post 2060 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_1043_nlBE_SaveAs_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 1043, then region nl-BE; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '1043|nl-BE#', 'SaveAs');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1043 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nld#1.234,5 05/03/24;doc1 before 1043 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nld#1.234,5 05/03/24;doc1 after 1043 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nld#1.234,5 05/03/24;line 1043 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nld#1.234,5 05/03/24;post 1043 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nld#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Expect('header', '<ReportDataSet name="LT RBR Data Rpt id:87495 language="nl-NL formatRegion="nl-BE">|<ExtensionName>AL Language Coverage Tests by AL Language</ExtensionName>|<ExtensionPublisher>AL Language</ExtensionPublisher>|<Language>nl-NL</Language>|<FormatRegion>nl-BE</FormatRegion>|');
        Observer.Expect('items', '<DataItem language="nl-NL formatRegion="nl-BE name="Doc">|<DataItem name="Line">|');
        Observer.Expect('columns', 'DecC[decimalformatter:#,##0.00=1234,5;DateC=5/03/2024;TimeC=14:30:15;StampC=5/03/2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nld#1.234,5 05/03/24;LineDecC[decimalformatter:#,##0.00=-1234567,891;LineDateC=5/03/2024;LineTextC=1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nld#1.234,5 05/03/24;');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_1043_nlBE_Run_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 1043, then region nl-BE; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '1043|nl-BE#', 'Run');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1043 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nld#1.234,5 05/03/24;doc1 before 1043 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nld#1.234,5 05/03/24;doc1 after 1043 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nld#1.234,5 05/03/24;line 1043 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nld#1.234,5 05/03/24;post 1043 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nld#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_1036_frBE_SaveAs_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 1036, then region fr-BE; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '1036|fr-BE#', 'SaveAs');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1036 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;doc1 before 1036 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;doc1 after 1036 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;line 1036 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;post 1036 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Expect('header', '<ReportDataSet name="LT RBR Data Rpt id:87495 language="fr-FR formatRegion="fr-BE">|<ExtensionName>AL Language Coverage Tests by AL Language</ExtensionName>|<ExtensionPublisher>AL Language</ExtensionPublisher>|<Language>fr-FR</Language>|<FormatRegion>fr-BE</FormatRegion>|');
        Observer.Expect('items', '<DataItem language="fr-FR formatRegion="fr-BE name="Doc">|<DataItem name="Line">|');
        Observer.Expect('columns', 'DecC[decimalformatter:#,##0.00=1234,5;DateC=5/03/2024;TimeC=14:30:15;StampC=5/03/2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;LineDecC[decimalformatter:#,##0.00=-1234567,891;LineDateC=5/03/2024;LineTextC=1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_1036_frBE_Run_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 1036, then region fr-BE; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '1036|fr-BE#', 'Run');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1036 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;doc1 before 1036 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;doc1 after 1036 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;line 1036 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;post 1036 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_1036_frFR_SaveAs_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 1036, then region fr-FR; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '1036|fr-FR#', 'SaveAs');
        Observer.Expect('ok', 'true');
#if BC29PLUS
        // The group separator of fr-FR is U+00A0 from BC 29 on, and U+202F before.
        Observer.Expect('log', 'pre 1036 [fr-FR] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;doc1 before 1036 [fr-FR] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;doc1 after 1036 [fr-FR] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;line 1036 [fr-FR] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;post 1036 [fr-FR] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;');
#else
        Observer.Expect('log', 'pre 1036 [fr-FR] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;doc1 before 1036 [fr-FR] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;doc1 after 1036 [fr-FR] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;line 1036 [fr-FR] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;post 1036 [fr-FR] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;');
#endif
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Expect('header', '<ReportDataSet name="LT RBR Data Rpt id:87495 language="fr-FR formatRegion="fr-FR">|<ExtensionName>AL Language Coverage Tests by AL Language</ExtensionName>|<ExtensionPublisher>AL Language</ExtensionPublisher>|<Language>fr-FR</Language>|<FormatRegion>fr-FR</FormatRegion>|');
        Observer.Expect('items', '<DataItem language="fr-FR formatRegion="fr-FR name="Doc">|<DataItem name="Line">|');
#if BC29PLUS
        // The group separator of fr-FR is U+00A0 from BC 29 on, and U+202F before.
        Observer.Expect('columns', 'DecC[decimalformatter:#,##0.00=1234,5;DateC=05/03/2024;TimeC=14:30:15;StampC=05/03/2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;LineDecC[decimalformatter:#,##0.00=-1234567,891;LineDateC=05/03/2024;LineTextC=1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;');
#else
        Observer.Expect('columns', 'DecC[decimalformatter:#,##0.00=1234,5;DateC=05/03/2024;TimeC=14:30:15;StampC=05/03/2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;LineDecC[decimalformatter:#,##0.00=-1234567,891;LineDateC=05/03/2024;LineTextC=1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Pair_1036_frFR_Run_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 1036, then region fr-FR; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '1036|fr-FR#', 'Run');
        Observer.Expect('ok', 'true');
#if BC29PLUS
        // The group separator of fr-FR is U+00A0 from BC 29 on, and U+202F before.
        Observer.Expect('log', 'pre 1036 [fr-FR] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;doc1 before 1036 [fr-FR] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;doc1 after 1036 [fr-FR] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;line 1036 [fr-FR] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;post 1036 [fr-FR] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;');
#else
        Observer.Expect('log', 'pre 1036 [fr-FR] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;doc1 before 1036 [fr-FR] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;doc1 after 1036 [fr-FR] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;line 1036 [fr-FR] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;post 1036 [fr-FR] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05/03/24;');
#endif
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_1031_deBE_SaveAs_CultureNotFound()
    // CLAIM: OnPreReport sets language 1031, then region de-BE; one document that sets nothing. Result: the start fails on the CI hosts (BC on Linux), because the platform does not know the culture de-BE; not measured on Windows.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '1031|de-BE#', 'SaveAs');
        Observer.Expect('ok', 'false');
        Observer.Expect('start|text', 'An unsupported language was selected (''de-BE'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('start|code', 'ReportFormatCultureNotFound');
        Observer.Expect('log', '');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Expect('header', '');
        Observer.Expect('items', '');
        Observer.Expect('columns', '');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_1031_deBE_Run_CultureNotFound()
    // CLAIM: OnPreReport sets language 1031, then region de-BE; one document that sets nothing. Result: the start fails on the CI hosts (BC on Linux), because the platform does not know the culture de-BE; not measured on Windows.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '1031|de-BE#', 'Run');
        Observer.Expect('ok', 'false');
        Observer.Expect('start|text', 'An unsupported language was selected (''de-BE'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('start|code', 'ReportFormatCultureNotFound');
        Observer.Expect('log', '');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_2055_deCH_SaveAs_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 2055, then region de-CH; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2055|de-CH#', 'SaveAs');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 2055 [de-CH] 1’234’567.891#-1’234.50#05.03.24#5. März 2024#März Dienstag#05.03.24 14:30#09:05:07#Ja#Invoice#Invoice deu#1’234.5 05.03.24;doc1 before 2055 [de-CH] 1’234’567.891#-1’234.50#05.03.24#5. März 2024#März Dienstag#05.03.24 14:30#09:05:07#Ja#Invoice#Invoice deu#1’234.5 05.03.24;doc1 after 2055 [de-CH] 1’234’567.891#-1’234.50#05.03.24#5. März 2024#März Dienstag#05.03.24 14:30#09:05:07#Ja#Invoice#Invoice deu#1’234.5 05.03.24;line 2055 [de-CH] 1’234’567.891#-1’234.50#05.03.24#5. März 2024#März Dienstag#05.03.24 14:30#09:05:07#Ja#Invoice#Invoice deu#1’234.5 05.03.24;post 2055 [de-CH] 1’234’567.891#-1’234.50#05.03.24#5. März 2024#März Dienstag#05.03.24 14:30#09:05:07#Ja#Invoice#Invoice deu#1’234.5 05.03.24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Expect('header', '<ReportDataSet name="LT RBR Data Rpt id:87495 language="de-CH formatRegion="de-CH">|<ExtensionName>AL Language Coverage Tests by AL Language</ExtensionName>|<ExtensionPublisher>AL Language</ExtensionPublisher>|<Language>de-CH</Language>|<FormatRegion>de-CH</FormatRegion>|');
        Observer.Expect('items', '<DataItem language="de-CH formatRegion="de-CH name="Doc">|<DataItem name="Line">|');
        Observer.Expect('columns', 'DecC[decimalformatter:#,##0.00=1234.5;DateC=05.03.2024;TimeC=14:30:15;StampC=05.03.2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1’234’567.891#-1’234.50#05.03.24#5. März 2024#März Dienstag#05.03.24 14:30#09:05:07#Ja#Invoice#Invoice deu#1’234.5 05.03.24;LineDecC[decimalformatter:#,##0.00=-1234567.891;LineDateC=05.03.2024;LineTextC=1’234’567.891#-1’234.50#05.03.24#5. März 2024#März Dienstag#05.03.24 14:30#09:05:07#Ja#Invoice#Invoice deu#1’234.5 05.03.24;');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_2055_deCH_Run_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 2055, then region de-CH; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2055|de-CH#', 'Run');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 2055 [de-CH] 1’234’567.891#-1’234.50#05.03.24#5. März 2024#März Dienstag#05.03.24 14:30#09:05:07#Ja#Invoice#Invoice deu#1’234.5 05.03.24;doc1 before 2055 [de-CH] 1’234’567.891#-1’234.50#05.03.24#5. März 2024#März Dienstag#05.03.24 14:30#09:05:07#Ja#Invoice#Invoice deu#1’234.5 05.03.24;doc1 after 2055 [de-CH] 1’234’567.891#-1’234.50#05.03.24#5. März 2024#März Dienstag#05.03.24 14:30#09:05:07#Ja#Invoice#Invoice deu#1’234.5 05.03.24;line 2055 [de-CH] 1’234’567.891#-1’234.50#05.03.24#5. März 2024#März Dienstag#05.03.24 14:30#09:05:07#Ja#Invoice#Invoice deu#1’234.5 05.03.24;post 2055 [de-CH] 1’234’567.891#-1’234.50#05.03.24#5. März 2024#März Dienstag#05.03.24 14:30#09:05:07#Ja#Invoice#Invoice deu#1’234.5 05.03.24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_4108_frCH_SaveAs_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 4108, then region fr-CH; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '4108|fr-CH#', 'SaveAs');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 4108 [fr-CH] 1 234 567,891#-1 234,50#05.03.24#5 mars 2024#mars mardi#05.03.24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05.03.24;doc1 before 4108 [fr-CH] 1 234 567,891#-1 234,50#05.03.24#5 mars 2024#mars mardi#05.03.24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05.03.24;doc1 after 4108 [fr-CH] 1 234 567,891#-1 234,50#05.03.24#5 mars 2024#mars mardi#05.03.24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05.03.24;line 4108 [fr-CH] 1 234 567,891#-1 234,50#05.03.24#5 mars 2024#mars mardi#05.03.24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05.03.24;post 4108 [fr-CH] 1 234 567,891#-1 234,50#05.03.24#5 mars 2024#mars mardi#05.03.24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05.03.24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Expect('header', '<ReportDataSet name="LT RBR Data Rpt id:87495 language="fr-CH formatRegion="fr-CH">|<ExtensionName>AL Language Coverage Tests by AL Language</ExtensionName>|<ExtensionPublisher>AL Language</ExtensionPublisher>|<Language>fr-CH</Language>|<FormatRegion>fr-CH</FormatRegion>|');
        Observer.Expect('items', '<DataItem language="fr-CH formatRegion="fr-CH name="Doc">|<DataItem name="Line">|');
        Observer.Expect('columns', 'DecC[decimalformatter:#,##0.00=1234,5;DateC=05.03.2024;TimeC=14:30:15;StampC=05.03.2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1 234 567,891#-1 234,50#05.03.24#5 mars 2024#mars mardi#05.03.24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05.03.24;LineDecC[decimalformatter:#,##0.00=-1234567,891;LineDateC=05.03.2024;LineTextC=1 234 567,891#-1 234,50#05.03.24#5 mars 2024#mars mardi#05.03.24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05.03.24;');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_4108_frCH_Run_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 4108, then region fr-CH; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '4108|fr-CH#', 'Run');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 4108 [fr-CH] 1 234 567,891#-1 234,50#05.03.24#5 mars 2024#mars mardi#05.03.24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05.03.24;doc1 before 4108 [fr-CH] 1 234 567,891#-1 234,50#05.03.24#5 mars 2024#mars mardi#05.03.24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05.03.24;doc1 after 4108 [fr-CH] 1 234 567,891#-1 234,50#05.03.24#5 mars 2024#mars mardi#05.03.24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05.03.24;line 4108 [fr-CH] 1 234 567,891#-1 234,50#05.03.24#5 mars 2024#mars mardi#05.03.24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05.03.24;post 4108 [fr-CH] 1 234 567,891#-1 234,50#05.03.24#5 mars 2024#mars mardi#05.03.24 14:30#09:05:07#Oui#Invoice#Invoice fra#1 234,5 05.03.24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_1033_nlBE_SaveAs_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 1033, then region nl-BE; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '1033|nl-BE#', 'SaveAs');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;doc1 before 1033 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;doc1 after 1033 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;line 1033 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;post 1033 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Expect('header', '<ReportDataSet name="LT RBR Data Rpt id:87495 language="en-US formatRegion="nl-BE">|<ExtensionName>AL Language Coverage Tests by AL Language</ExtensionName>|<ExtensionPublisher>AL Language</ExtensionPublisher>|<Language>en-US</Language>|<FormatRegion>nl-BE</FormatRegion>|');
        Observer.Expect('items', '<DataItem language="en-US formatRegion="nl-BE name="Doc">|<DataItem name="Line">|');
        Observer.Expect('columns', 'DecC[decimalformatter:#,##0.00=1234,5;DateC=5/03/2024;TimeC=14:30:15;StampC=5/03/2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;LineDecC[decimalformatter:#,##0.00=-1234567,891;LineDateC=5/03/2024;LineTextC=1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_1033_nlBE_Run_LanguageTextsRegionFormats()
    // CLAIM: OnPreReport sets language 1033, then region nl-BE; one document that sets nothing. Result: the names of months and days, Yes and the Enum caption follow the language, the separators and the order of a date follow the region, in every trigger.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '1033|nl-BE#', 'Run');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;doc1 before 1033 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;doc1 after 1033 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;line 1033 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;post 1033 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_One_SaveAs_FromThatDocument()
    // CLAIM: OnAfterGetRecord of the document: one document sets 2067 and nl-BE. Result: the pair holds from there to OnPostReport.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE', 'SaveAs');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;post 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Expect('header', '<ReportDataSet name="LT RBR Data Rpt id:87495 language="en-US formatRegion="en-US">|<ExtensionName>AL Language Coverage Tests by AL Language</ExtensionName>|<ExtensionPublisher>AL Language</ExtensionPublisher>|<Language>en-US</Language>|<FormatRegion>en-US</FormatRegion>|');
        Observer.Expect('items', '<DataItem language="nl-BE formatRegion="nl-BE name="Doc">|<DataItem name="Line">|');
        Observer.Expect('columns', 'DecC[decimalformatter:#,##0.00=1234,5;DateC=5/03/2024;TimeC=14:30:15;StampC=5/03/2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;LineDecC[decimalformatter:#,##0.00=-1234567,891;LineDateC=5/03/2024;LineTextC=1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_One_Run_FromThatDocument()
    // CLAIM: OnAfterGetRecord of the document: one document sets 2067 and nl-BE. Result: the pair holds from there to OnPostReport.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE', 'Run');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;post 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_One_RunModal_FromThatDocument()
    // CLAIM: OnAfterGetRecord of the document: one document sets 2067 and nl-BE. Result: the pair holds from there to OnPostReport.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE', 'RunModal');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;post 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_SameTwice_SaveAs_SamePair()
    // CLAIM: OnAfterGetRecord of the document: two documents set 2067 and nl-BE. Result: both documents use the pair.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;2067|nl-BE', 'SaveAs');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 before 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;post 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Expect('header', '<ReportDataSet name="LT RBR Data Rpt id:87495 language="en-US formatRegion="en-US">|<ExtensionName>AL Language Coverage Tests by AL Language</ExtensionName>|<ExtensionPublisher>AL Language</ExtensionPublisher>|<Language>en-US</Language>|<FormatRegion>en-US</FormatRegion>|');
        Observer.Expect('items', '<DataItem language="nl-BE formatRegion="nl-BE name="Doc">|<DataItem name="Line">|<DataItem language="nl-BE formatRegion="nl-BE name="Doc">|<DataItem name="Line">|');
        Observer.Expect('columns', 'DecC[decimalformatter:#,##0.00=1234,5;DateC=5/03/2024;TimeC=14:30:15;StampC=5/03/2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;LineDecC[decimalformatter:#,##0.00=-1234567,891;LineDateC=5/03/2024;LineTextC=1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;DecC[decimalformatter:#,##0.00=1234,5;DateC=5/03/2024;TimeC=14:30:15;StampC=5/03/2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;LineDecC[decimalformatter:#,##0.00=-1234567,891;LineDateC=5/03/2024;LineTextC=1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_SameTwice_Run_SamePair()
    // CLAIM: OnAfterGetRecord of the document: two documents set 2067 and nl-BE. Result: both documents use the pair.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;2067|nl-BE', 'Run');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 before 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;post 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_SameTwice_RunModal_SamePair()
    // CLAIM: OnAfterGetRecord of the document: two documents set 2067 and nl-BE. Result: both documents use the pair.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;2067|nl-BE', 'RunModal');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 before 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;post 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_NextOther_SaveAs_EachItsOwn()
    // CLAIM: OnAfterGetRecord of the document: three documents set 2067 with nl-BE, 2060 with fr-BE, 1033 with en-US. Result: each document uses its own pair from the moment it sets it, and OnPostReport the last one.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;2060|fr-BE;1033|en-US', 'SaveAs');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 before 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 after 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;line 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;doc3 before 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;doc3 after 1033 [en-US] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;line 1033 [en-US] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;post 1033 [en-US] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Expect('header', '<ReportDataSet name="LT RBR Data Rpt id:87495 language="en-US formatRegion="en-US">|<ExtensionName>AL Language Coverage Tests by AL Language</ExtensionName>|<ExtensionPublisher>AL Language</ExtensionPublisher>|<Language>en-US</Language>|<FormatRegion>en-US</FormatRegion>|');
        Observer.Expect('items', '<DataItem language="nl-BE formatRegion="nl-BE name="Doc">|<DataItem name="Line">|<DataItem language="fr-BE formatRegion="fr-BE name="Doc">|<DataItem name="Line">|<DataItem language="en-US formatRegion="en-US name="Doc">|<DataItem name="Line">|');
        Observer.Expect('columns', 'DecC[decimalformatter:#,##0.00=1234,5;DateC=5/03/2024;TimeC=14:30:15;StampC=5/03/2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;LineDecC[decimalformatter:#,##0.00=-1234567,891;LineDateC=5/03/2024;LineTextC=1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;DecC[decimalformatter:#,##0.00=1234,5;DateC=5/03/2024;TimeC=14:30:15;StampC=5/03/2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;LineDecC[decimalformatter:#,##0.00=-1234567,891;LineDateC=5/03/2024;LineTextC=1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;DecC[decimalformatter:#,##0.00=1234.5;DateC=3/5/2024;TimeC=2:30:15 PM;StampC=3/5/2024 2:30:15 PM;BoolC=True;KindC=Invoice;TextC=1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;LineDecC[decimalformatter:#,##0.00=-1234567.891;LineDateC=3/5/2024;LineTextC=1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_NextOther_Run_EachItsOwn()
    // CLAIM: OnAfterGetRecord of the document: three documents set 2067 with nl-BE, 2060 with fr-BE, 1033 with en-US. Result: each document uses its own pair from the moment it sets it, and OnPostReport the last one.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;2060|fr-BE;1033|en-US', 'Run');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 before 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 after 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;line 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;doc3 before 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;doc3 after 1033 [en-US] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;line 1033 [en-US] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;post 1033 [en-US] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_NextOther_RunModal_EachItsOwn()
    // CLAIM: OnAfterGetRecord of the document: three documents set 2067 with nl-BE, 2060 with fr-BE, 1033 with en-US. Result: each document uses its own pair from the moment it sets it, and OnPostReport the last one.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;2060|fr-BE;1033|en-US', 'RunModal');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 before 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 after 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;line 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;doc3 before 2060 [fr-BE] 1 234 567,891#-1 234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1 234,5 05/03/24;doc3 after 1033 [en-US] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;line 1033 [en-US] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;post 1033 [en-US] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_NextNothing_SaveAs_KeepsPair()
    // CLAIM: OnAfterGetRecord of the document: the first document sets 2067 and nl-BE, the second nothing. Result: the second document keeps the pair of the first.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;', 'SaveAs');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 before 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;post 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Expect('header', '<ReportDataSet name="LT RBR Data Rpt id:87495 language="en-US formatRegion="en-US">|<ExtensionName>AL Language Coverage Tests by AL Language</ExtensionName>|<ExtensionPublisher>AL Language</ExtensionPublisher>|<Language>en-US</Language>|<FormatRegion>en-US</FormatRegion>|');
        Observer.Expect('items', '<DataItem language="nl-BE formatRegion="nl-BE name="Doc">|<DataItem name="Line">|<DataItem language="nl-BE formatRegion="nl-BE name="Doc">|<DataItem name="Line">|');
        Observer.Expect('columns', 'DecC[decimalformatter:#,##0.00=1234,5;DateC=5/03/2024;TimeC=14:30:15;StampC=5/03/2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;LineDecC[decimalformatter:#,##0.00=-1234567,891;LineDateC=5/03/2024;LineTextC=1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;DecC[decimalformatter:#,##0.00=1234,5;DateC=5/03/2024;TimeC=14:30:15;StampC=5/03/2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;LineDecC[decimalformatter:#,##0.00=-1234567,891;LineDateC=5/03/2024;LineTextC=1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_NextNothing_Run_KeepsPair()
    // CLAIM: OnAfterGetRecord of the document: the first document sets 2067 and nl-BE, the second nothing. Result: the second document keeps the pair of the first.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;', 'Run');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 before 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;post 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_NextNothing_RunModal_KeepsPair()
    // CLAIM: OnAfterGetRecord of the document: the first document sets 2067 and nl-BE, the second nothing. Result: the second document keeps the pair of the first.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;', 'RunModal');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 before 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;post 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_NextLanguageOnly_SaveAs_KeepsRegion()
    // CLAIM: OnAfterGetRecord of the document: the first document sets 2067 and nl-BE, the second only language 2060. Result: the second document has language 2060 and keeps region nl-BE.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;2060|', 'SaveAs');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 before 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 after 2060 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;line 2060 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;post 2060 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Expect('header', '<ReportDataSet name="LT RBR Data Rpt id:87495 language="en-US formatRegion="en-US">|<ExtensionName>AL Language Coverage Tests by AL Language</ExtensionName>|<ExtensionPublisher>AL Language</ExtensionPublisher>|<Language>en-US</Language>|<FormatRegion>en-US</FormatRegion>|');
        Observer.Expect('items', '<DataItem language="nl-BE formatRegion="nl-BE name="Doc">|<DataItem name="Line">|<DataItem language="fr-BE formatRegion="nl-BE name="Doc">|<DataItem name="Line">|');
        Observer.Expect('columns', 'DecC[decimalformatter:#,##0.00=1234,5;DateC=5/03/2024;TimeC=14:30:15;StampC=5/03/2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;LineDecC[decimalformatter:#,##0.00=-1234567,891;LineDateC=5/03/2024;LineTextC=1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;DecC[decimalformatter:#,##0.00=1234,5;DateC=5/03/2024;TimeC=14:30:15;StampC=5/03/2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;LineDecC[decimalformatter:#,##0.00=-1234567,891;LineDateC=5/03/2024;LineTextC=1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_NextLanguageOnly_Run_KeepsRegion()
    // CLAIM: OnAfterGetRecord of the document: the first document sets 2067 and nl-BE, the second only language 2060. Result: the second document has language 2060 and keeps region nl-BE.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;2060|', 'Run');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 before 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 after 2060 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;line 2060 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;post 2060 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_NextLanguageOnly_RunModal_KeepsRegion()
    // CLAIM: OnAfterGetRecord of the document: the first document sets 2067 and nl-BE, the second only language 2060. Result: the second document has language 2060 and keeps region nl-BE.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;2060|', 'RunModal');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 before 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;doc2 after 2060 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;line 2060 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;post 2060 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 mars 2024#mars mardi#05/03/24 14:30#09:05:07#Oui#Invoice#Invoice frb#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_LanguageOnly_SaveAs_SessionFormats()
    // CLAIM: OnAfterGetRecord of the document: one document sets only language 2067. Result: the texts follow the language, the region stays empty and the formats those of the session.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|', 'SaveAs');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 2067 [] 1,234,567.891#-1,234.50#03/05/24#maart 5, 2024#maart dinsdag#03/05/24 02:30 PM# 9:05:07 AM#Ja#Invoice#Invoice nlb#1,234.5 03/05/24;line 2067 [] 1,234,567.891#-1,234.50#03/05/24#maart 5, 2024#maart dinsdag#03/05/24 02:30 PM# 9:05:07 AM#Ja#Invoice#Invoice nlb#1,234.5 03/05/24;post 2067 [] 1,234,567.891#-1,234.50#03/05/24#maart 5, 2024#maart dinsdag#03/05/24 02:30 PM# 9:05:07 AM#Ja#Invoice#Invoice nlb#1,234.5 03/05/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Expect('header', '<ReportDataSet name="LT RBR Data Rpt id:87495 language="en-US formatRegion="en-US">|<ExtensionName>AL Language Coverage Tests by AL Language</ExtensionName>|<ExtensionPublisher>AL Language</ExtensionPublisher>|<Language>en-US</Language>|<FormatRegion>en-US</FormatRegion>|');
        Observer.Expect('items', '<DataItem language="nl-BE formatRegion="en-US name="Doc">|<DataItem name="Line">|');
        Observer.Expect('columns', 'DecC[decimalformatter:#,##0.00=1234.5;DateC=3/5/2024;TimeC=2:30:15 PM;StampC=3/5/2024 2:30:15 PM;BoolC=True;KindC=Invoice;TextC=1,234,567.891#-1,234.50#03/05/24#maart 5, 2024#maart dinsdag#03/05/24 02:30 PM# 9:05:07 AM#Ja#Invoice#Invoice nlb#1,234.5 03/05/24;LineDecC[decimalformatter:#,##0.00=-1234567.891;LineDateC=3/5/2024;LineTextC=1,234,567.891#-1,234.50#03/05/24#maart 5, 2024#maart dinsdag#03/05/24 02:30 PM# 9:05:07 AM#Ja#Invoice#Invoice nlb#1,234.5 03/05/24;');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_LanguageOnly_Run_SessionFormats()
    // CLAIM: OnAfterGetRecord of the document: one document sets only language 2067. Result: the texts follow the language, the region stays empty and the formats those of the session.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|', 'Run');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 2067 [] 1,234,567.891#-1,234.50#03/05/24#maart 5, 2024#maart dinsdag#03/05/24 02:30 PM# 9:05:07 AM#Ja#Invoice#Invoice nlb#1,234.5 03/05/24;line 2067 [] 1,234,567.891#-1,234.50#03/05/24#maart 5, 2024#maart dinsdag#03/05/24 02:30 PM# 9:05:07 AM#Ja#Invoice#Invoice nlb#1,234.5 03/05/24;post 2067 [] 1,234,567.891#-1,234.50#03/05/24#maart 5, 2024#maart dinsdag#03/05/24 02:30 PM# 9:05:07 AM#Ja#Invoice#Invoice nlb#1,234.5 03/05/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_LanguageOnly_RunModal_SessionFormats()
    // CLAIM: OnAfterGetRecord of the document: one document sets only language 2067. Result: the texts follow the language, the region stays empty and the formats those of the session.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|', 'RunModal');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 2067 [] 1,234,567.891#-1,234.50#03/05/24#maart 5, 2024#maart dinsdag#03/05/24 02:30 PM# 9:05:07 AM#Ja#Invoice#Invoice nlb#1,234.5 03/05/24;line 2067 [] 1,234,567.891#-1,234.50#03/05/24#maart 5, 2024#maart dinsdag#03/05/24 02:30 PM# 9:05:07 AM#Ja#Invoice#Invoice nlb#1,234.5 03/05/24;post 2067 [] 1,234,567.891#-1,234.50#03/05/24#maart 5, 2024#maart dinsdag#03/05/24 02:30 PM# 9:05:07 AM#Ja#Invoice#Invoice nlb#1,234.5 03/05/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_RegionOnly_SaveAs_SessionLanguage()
    // CLAIM: OnAfterGetRecord of the document: one document sets only region nl-BE. Result: the formats follow the region, the language stays that of the session.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#|nl-BE', 'SaveAs');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 1033 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;line 1033 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;post 1033 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Expect('header', '<ReportDataSet name="LT RBR Data Rpt id:87495 language="en-US formatRegion="en-US">|<ExtensionName>AL Language Coverage Tests by AL Language</ExtensionName>|<ExtensionPublisher>AL Language</ExtensionPublisher>|<Language>en-US</Language>|<FormatRegion>en-US</FormatRegion>|');
        Observer.Expect('items', '<DataItem language="en-US formatRegion="nl-BE name="Doc">|<DataItem name="Line">|');
        Observer.Expect('columns', 'DecC[decimalformatter:#,##0.00=1234,5;DateC=5/03/2024;TimeC=14:30:15;StampC=5/03/2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;LineDecC[decimalformatter:#,##0.00=-1234567,891;LineDateC=5/03/2024;LineTextC=1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_RegionOnly_Run_SessionLanguage()
    // CLAIM: OnAfterGetRecord of the document: one document sets only region nl-BE. Result: the formats follow the region, the language stays that of the session.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#|nl-BE', 'Run');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 1033 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;line 1033 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;post 1033 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_RegionOnly_RunModal_SessionLanguage()
    // CLAIM: OnAfterGetRecord of the document: one document sets only region nl-BE. Result: the formats follow the region, the language stays that of the session.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#|nl-BE', 'RunModal');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 1033 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;line 1033 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;post 1033 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 March 2024#March Tuesday#05/03/24 14:30#09:05:07#Yes#Invoice#Invoice en#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_RegionFirst_SaveAs_AsLanguageFirst()
    // CLAIM: OnAfterGetRecord of the document: one document sets region nl-BE, then language 2067. Result: the same as with the language first.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#!2067|nl-BE', 'SaveAs');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;post 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Expect('header', '<ReportDataSet name="LT RBR Data Rpt id:87495 language="en-US formatRegion="en-US">|<ExtensionName>AL Language Coverage Tests by AL Language</ExtensionName>|<ExtensionPublisher>AL Language</ExtensionPublisher>|<Language>en-US</Language>|<FormatRegion>en-US</FormatRegion>|');
        Observer.Expect('items', '<DataItem language="nl-BE formatRegion="nl-BE name="Doc">|<DataItem name="Line">|');
        Observer.Expect('columns', 'DecC[decimalformatter:#,##0.00=1234,5;DateC=5/03/2024;TimeC=14:30:15;StampC=5/03/2024 14:30:15;BoolC=True;KindC=Invoice;TextC=1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;LineDecC[decimalformatter:#,##0.00=-1234567,891;LineDateC=5/03/2024;LineTextC=1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_RegionFirst_Run_AsLanguageFirst()
    // CLAIM: OnAfterGetRecord of the document: one document sets region nl-BE, then language 2067. Result: the same as with the language first.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#!2067|nl-BE', 'Run');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;post 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;

    [Test]
    procedure Docs_RegionFirst_RunModal_AsLanguageFirst()
    // CLAIM: OnAfterGetRecord of the document: one document sets region nl-BE, then language 2067. Result: the same as with the language first.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#!2067|nl-BE', 'RunModal');
        Observer.Expect('ok', 'true');
        Observer.Expect('log', 'pre 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 before 1033 [] 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24;doc1 after 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;line 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;post 2067 [nl-BE] 1.234.567,891#-1.234,50#05/03/24#5 maart 2024#maart dinsdag#05/03/24 14:30#09:05:07#Ja#Invoice#Invoice nlb#1.234,5 05/03/24;');
        Observer.Expect('after', '1033 1,234,567.891#-1,234.50#03/05/24#March 5, 2024#March Tuesday#03/05/24 02:30 PM# 9:05:07 AM#Yes#Invoice#Invoice en#1,234.5 03/05/24');
        Observer.Verify();
    end;
}
