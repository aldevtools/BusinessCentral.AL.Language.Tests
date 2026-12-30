// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/reportinstance-formatregion-method
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer", codeunit 60019 ALTFixtureCleanup
// local object: the tests need reports that set the culture per document, and an Enum with captions in the languages.
// The readers SaveAsXml, Columns and HeaderFacts are those of codeunit 81071 "BD Region Helper", whose file holds a SingleInstance log of its own tests.
// Probe (al-runner 6924): the standard document reports set CurrReport.Language and then CurrReport.FormatRegion in OnAfterGetRecord of the
//   document, from the language code and the format region of the customer. BDRegionTests.Codeunit.al measures pairs such as 1043 with nl-NL,
//   set once in OnPreReport; ReportLanguageNotRunFormats.al measures 2067 with nl-BE in a SaveAs only. This file measures:
//   Pair_<language>_<region>_<start>: one pair set in OnPreReport, for the languages and regions of Belgium and Switzerland, a language with
//     the region of another country, and 1033 with nl-BE. Starts: SaveAs to Xml, Run, and RunModal of a variable for the two Belgian pairs.
//   Docs_<sequence>_<start>: one to three documents in one report, the pair set in OnAfterGetRecord of each document: the same pair, another pair
//     in the next document, a document that sets nothing after one that did, only a language, only a region, the region before the language.
//   Each trigger gives CurrReport.Language, CurrReport.FormatRegion and the Format texts of a Decimal, Date, DateTime, Time, Boolean, Option and
//   Enum; the SaveAs tests also give the header, the DataItem tags and the columns of the dataset. The session language is 1033.
// Result: not measured yet; each test reports what BC does (Observer.Finish) and fails on purpose.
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

    // The DataItem tags of the dataset, in order.
    local procedure DataItems(Xml: Text) Result: Text
    var
        Part: Text;
    begin
        foreach Part in Xml.Split('|') do
            if Part.StartsWith('<DataItem ') then
                Result += Part.Replace('" ', ' ') + '|';
    end;

    [Test]
    procedure Pair_2067_nlBE_SaveAs()
    // CLAIM: OnPreReport sets language 2067, then region nl-BE; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2067|nl-BE#', 'SaveAs');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_2067_nlBE_Run()
    // CLAIM: OnPreReport sets language 2067, then region nl-BE; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2067|nl-BE#', 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_2067_nlBE_RunModal()
    // CLAIM: OnPreReport sets language 2067, then region nl-BE; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2067|nl-BE#', 'RunModal');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_2060_frBE_SaveAs()
    // CLAIM: OnPreReport sets language 2060, then region fr-BE; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2060|fr-BE#', 'SaveAs');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_2060_frBE_Run()
    // CLAIM: OnPreReport sets language 2060, then region fr-BE; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2060|fr-BE#', 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_2060_frBE_RunModal()
    // CLAIM: OnPreReport sets language 2060, then region fr-BE; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2060|fr-BE#', 'RunModal');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_2067_frBE_SaveAs()
    // CLAIM: OnPreReport sets language 2067, then region fr-BE; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2067|fr-BE#', 'SaveAs');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_2067_frBE_Run()
    // CLAIM: OnPreReport sets language 2067, then region fr-BE; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2067|fr-BE#', 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_2060_nlBE_SaveAs()
    // CLAIM: OnPreReport sets language 2060, then region nl-BE; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2060|nl-BE#', 'SaveAs');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_2060_nlBE_Run()
    // CLAIM: OnPreReport sets language 2060, then region nl-BE; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2060|nl-BE#', 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_1043_nlBE_SaveAs()
    // CLAIM: OnPreReport sets language 1043, then region nl-BE; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '1043|nl-BE#', 'SaveAs');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_1043_nlBE_Run()
    // CLAIM: OnPreReport sets language 1043, then region nl-BE; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '1043|nl-BE#', 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_1036_frBE_SaveAs()
    // CLAIM: OnPreReport sets language 1036, then region fr-BE; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '1036|fr-BE#', 'SaveAs');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_1036_frBE_Run()
    // CLAIM: OnPreReport sets language 1036, then region fr-BE; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '1036|fr-BE#', 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_1036_frFR_SaveAs()
    // CLAIM: OnPreReport sets language 1036, then region fr-FR; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '1036|fr-FR#', 'SaveAs');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_1036_frFR_Run()
    // CLAIM: OnPreReport sets language 1036, then region fr-FR; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '1036|fr-FR#', 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_1031_deBE_SaveAs()
    // CLAIM: OnPreReport sets language 1031, then region de-BE; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '1031|de-BE#', 'SaveAs');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_1031_deBE_Run()
    // CLAIM: OnPreReport sets language 1031, then region de-BE; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '1031|de-BE#', 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_2055_deCH_SaveAs()
    // CLAIM: OnPreReport sets language 2055, then region de-CH; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2055|de-CH#', 'SaveAs');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_2055_deCH_Run()
    // CLAIM: OnPreReport sets language 2055, then region de-CH; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '2055|de-CH#', 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_4108_frCH_SaveAs()
    // CLAIM: OnPreReport sets language 4108, then region fr-CH; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '4108|fr-CH#', 'SaveAs');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_4108_frCH_Run()
    // CLAIM: OnPreReport sets language 4108, then region fr-CH; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '4108|fr-CH#', 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_1033_nlBE_SaveAs()
    // CLAIM: OnPreReport sets language 1033, then region nl-BE; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '1033|nl-BE#', 'SaveAs');
        Observer.Finish();
    end;

    [Test]
    procedure Pair_1033_nlBE_Run()
    // CLAIM: OnPreReport sets language 1033, then region nl-BE; one document that sets nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '1033|nl-BE#', 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_One_SaveAs()
    // CLAIM: OnAfterGetRecord of the document: one document sets 2067 and nl-BE.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE', 'SaveAs');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_One_Run()
    // CLAIM: OnAfterGetRecord of the document: one document sets 2067 and nl-BE.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE', 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_One_RunModal()
    // CLAIM: OnAfterGetRecord of the document: one document sets 2067 and nl-BE.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE', 'RunModal');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_SameTwice_SaveAs()
    // CLAIM: OnAfterGetRecord of the document: two documents set 2067 and nl-BE.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;2067|nl-BE', 'SaveAs');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_SameTwice_Run()
    // CLAIM: OnAfterGetRecord of the document: two documents set 2067 and nl-BE.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;2067|nl-BE', 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_SameTwice_RunModal()
    // CLAIM: OnAfterGetRecord of the document: two documents set 2067 and nl-BE.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;2067|nl-BE', 'RunModal');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_NextOther_SaveAs()
    // CLAIM: OnAfterGetRecord of the document: three documents set 2067 with nl-BE, 2060 with fr-BE, 1033 with en-US.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;2060|fr-BE;1033|en-US', 'SaveAs');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_NextOther_Run()
    // CLAIM: OnAfterGetRecord of the document: three documents set 2067 with nl-BE, 2060 with fr-BE, 1033 with en-US.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;2060|fr-BE;1033|en-US', 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_NextOther_RunModal()
    // CLAIM: OnAfterGetRecord of the document: three documents set 2067 with nl-BE, 2060 with fr-BE, 1033 with en-US.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;2060|fr-BE;1033|en-US', 'RunModal');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_NextNothing_SaveAs()
    // CLAIM: OnAfterGetRecord of the document: the first document sets 2067 and nl-BE, the second nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;', 'SaveAs');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_NextNothing_Run()
    // CLAIM: OnAfterGetRecord of the document: the first document sets 2067 and nl-BE, the second nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;', 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_NextNothing_RunModal()
    // CLAIM: OnAfterGetRecord of the document: the first document sets 2067 and nl-BE, the second nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;', 'RunModal');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_NextLanguageOnly_SaveAs()
    // CLAIM: OnAfterGetRecord of the document: the first document sets 2067 and nl-BE, the second only language 2060.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;2060|', 'SaveAs');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_NextLanguageOnly_Run()
    // CLAIM: OnAfterGetRecord of the document: the first document sets 2067 and nl-BE, the second only language 2060.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;2060|', 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_NextLanguageOnly_RunModal()
    // CLAIM: OnAfterGetRecord of the document: the first document sets 2067 and nl-BE, the second only language 2060.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|nl-BE;2060|', 'RunModal');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_LanguageOnly_SaveAs()
    // CLAIM: OnAfterGetRecord of the document: one document sets only language 2067.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|', 'SaveAs');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_LanguageOnly_Run()
    // CLAIM: OnAfterGetRecord of the document: one document sets only language 2067.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|', 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_LanguageOnly_RunModal()
    // CLAIM: OnAfterGetRecord of the document: one document sets only language 2067.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#2067|', 'RunModal');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_RegionOnly_SaveAs()
    // CLAIM: OnAfterGetRecord of the document: one document sets only region nl-BE.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#|nl-BE', 'SaveAs');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_RegionOnly_Run()
    // CLAIM: OnAfterGetRecord of the document: one document sets only region nl-BE.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#|nl-BE', 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_RegionOnly_RunModal()
    // CLAIM: OnAfterGetRecord of the document: one document sets only region nl-BE.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#|nl-BE', 'RunModal');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_RegionFirst_SaveAs()
    // CLAIM: OnAfterGetRecord of the document: one document sets region nl-BE, then language 2067.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#!2067|nl-BE', 'SaveAs');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_RegionFirst_Run()
    // CLAIM: OnAfterGetRecord of the document: one document sets region nl-BE, then language 2067.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#!2067|nl-BE', 'Run');
        Observer.Finish();
    end;

    [Test]
    procedure Docs_RegionFirst_RunModal()
    // CLAIM: OnAfterGetRecord of the document: one document sets region nl-BE, then language 2067.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start(Observer, '#!2067|nl-BE', 'RunModal');
        Observer.Finish();
    end;
}
