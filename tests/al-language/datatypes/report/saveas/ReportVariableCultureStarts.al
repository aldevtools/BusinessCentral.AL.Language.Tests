// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/reportinstance-language-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/reportinstance-formatregion-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), FixtureLayout_12.rdlc
// Area: the language and format region that a report starts in when the caller, OnInitReport or the report around it gave them.
//   A runtime that runs reports has to know which value wins, which one a trigger reads and which one the dataset names.
// Facts: a report started in a trigger of another report starts in the language and format region of that report. A language of
//   its own does not change the outer report. A value of the caller and a value of OnInitReport for the other property both apply.
//   A region set to the session's region (en-US) reads '' in the triggers and 'en-US' through the variable. After a RunModal that
//   raised an error the variable is new again: OnInitReport runs a second time and the caller's language is gone. A SaveAs that
//   answers false keeps the instance. When the caller set a language, the dataset of a SaveAs names it, also after OnPreReport
//   set another one.
// What follows a start: after a RunModal or a Run that raised an error the next use of the variable (a procedure, RunModal,
//   SaveAs, Execute, a read of Language) runs OnInitReport again, with new globals. After an Execute or a SaveAs that failed the
//   variable keeps its instance. The dataset of a SaveAs names the language that the run started in, also when OnInitReport set
//   it or when it is 1033, and also when OnPreReport sets another one. A language that comes only from the report around it
//   does not do that: the value of the trigger shows. After a Quit in OnInitReport a RunModal or an Execute leaves the language
//   readable.
// local object: the tests need reports with their own triggers, and a log that the triggers write to.
// Measured on BC 28.5 (session language 1033, session region en-US).
// Not measured: a session region other than en-US.
// BC versions: 27, 28, 29

codeunit 67065 "LT RVC Mode"
{
    SingleInstance = true;

    var
        Values: Dictionary of [Text, Text];
        Seen: Text;

    procedure Start()
    begin
        Clear(Values);
        Seen := '';
    end;

    procedure Set(Name: Text; Value: Text)
    begin
        Values.Set(Name, Value);
    end;

    procedure Drop(Name: Text)
    begin
        Values.Remove(Name);
    end;

    procedure Has(Name: Text): Boolean
    begin
        exit(Values.ContainsKey(Name));
    end;

    procedure Get(Name: Text): Text
    begin
        if Values.ContainsKey(Name) then
            exit(Values.Get(Name));
    end;

    procedure Number(Name: Text) Value: Integer
    begin
        Evaluate(Value, Values.Get(Name), 9);
    end;

    procedure Name(Language: Integer): Text
    begin
        case Language of
            1031:
                exit('1031');
            1033:
                exit('1033');
            2067:
                exit('2067');
        end;
        exit('other');
    end;

    procedure Note(Value: Text)
    begin
        Seen += Value + ';';
    end;

    procedure GetSeen(): Text
    begin
        exit(Seen);
    end;
}

report 67060 "LT RVC Start Rpt"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = StartLayout;

    dataset
    {
        dataitem(Number; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(Amount; 1234.5) { }
        }
    }

    rendering
    {
        layout(StartLayout)
        {
            Type = RDLC;
            LayoutFile = './_fixtures/layouts/FixtureLayout_12.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Mode.Note(StrSubstNo('init %1 [%2]', CurrReport.Language, CurrReport.FormatRegion));
        if Mode.Has('init language') then
            CurrReport.Language := Mode.Number('init language');
        if Mode.Has('init region') then
            CurrReport.FormatRegion := Mode.Get('init region');
        if Mode.Has('init language after') then
            CurrReport.Language := Mode.Number('init language after');
        if Mode.Has('quit') then
            CurrReport.Quit();
    end;

    procedure SetMark(Value: Text)
    begin
        Mark := Value;
    end;

    procedure GetMark(): Text
    begin
        exit('mark ' + Mark);
    end;

    trigger OnPreReport()
    begin
        Mode.Note('pre ' + Mode.Name(CurrReport.Language) + ' [' + CurrReport.FormatRegion + '] ' + Format(true) + ' ' + Format(1234.5));
        if Mode.Has('pre language') then
            CurrReport.Language := Mode.Number('pre language');
        if Mode.Has('pre region') then
            CurrReport.FormatRegion := Mode.Get('pre region');
        if Mode.Has('fail') then
            Error('failed in OnPreReport');
    end;

    var
        Mark: Text;
        Mode: Codeunit "LT RVC Mode";
}

report 67061 "LT RVC Outer Rpt"
{
    UsageCategory = None;
    UseRequestPage = false;
    ProcessingOnly = true;

    trigger OnPreReport()
    var
        Rpt: Report "LT RVC Start Rpt";
        Cases: Codeunit "LT RVC Cases";
    begin
        if Mode.Has('outer language') then
            CurrReport.Language := Mode.Number('outer language');
        if Mode.Has('outer region') then
            CurrReport.FormatRegion := Mode.Get('outer region');
        case Mode.Get('inner') of
            'runmodal':
                Rpt.RunModal();
            'runmodal region':
                begin
                    Rpt.FormatRegion := 'de-DE';
                    Rpt.RunModal();
                end;
            'run':
                Rpt.Run();
            'execute':
                Rpt.Execute('');
            'saveas':
                Cases.Save(Rpt);
            'saveas region':
                begin
                    Rpt.FormatRegion := 'de-DE';
                    Cases.Save(Rpt);
                end;
            'static runmodal':
                Report.RunModal(Report::"LT RVC Start Rpt", false);
            'static saveas':
                Cases.SaveStatic();
        end;
        Mode.Note(StrSubstNo('outer %1 [%2]', Mode.Name(CurrReport.Language), CurrReport.FormatRegion));
    end;

    var
        Mode: Codeunit "LT RVC Mode";
}

codeunit 67068 "LT RVC Cases"
{
    var
        Mode: Codeunit "LT RVC Mode";

    procedure Read(var Rpt: Report "LT RVC Start Rpt")
    begin
        Mode.Note(StrSubstNo('language %1', Rpt.Language));
        Mode.Note(StrSubstNo('region [%1]', Rpt.FormatRegion));
    end;

    procedure Save(var Rpt: Report "LT RVC Start Rpt")
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        if not Rpt.SaveAs('', ReportFormat::Xml, OutS) then
            Mode.Note('not saved');
        NoteDataset(TempBlob);
    end;

    procedure SaveStatic()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        if not Report.SaveAs(Report::"LT RVC Start Rpt", '', ReportFormat::Xml, OutS) then
            Mode.Note('not saved');
        NoteDataset(TempBlob);
    end;

    local procedure NoteDataset(TempBlob: Codeunit "Temp Blob")
    var
        InS: InStream;
        Line: Text;
        All: Text;
    begin
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS do begin
            InS.ReadText(Line);
            All += Line;
        end;
        Mode.Note(Part(All, 'language="', '"') + ' ' + Part(All, 'formatRegion="', '"') + ' ' + AfterTag(Part(All, '<Column name="Amount"', '<')));
    end;

    local procedure Part(All: Text; From: Text; Ending: Text): Text
    var
        At: Integer;
    begin
        At := StrPos(All, From);
        if At = 0 then
            exit('-');
        All := CopyStr(All, At + StrLen(From));
        exit(CopyStr(All, 1, StrPos(All, Ending) - 1));
    end;

    local procedure AfterTag(Element: Text): Text
    begin
        exit(CopyStr(Element, StrPos(Element, '>') + 1));
    end;
}

codeunit 67070 "LT RVC Tests"
{
    Subtype = Test;

    var
        Mode: Codeunit "LT RVC Mode";

    [Test]
    procedure RunModalError_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        asserterror Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [] Yes 1,234.5;init 1033 [];language -1;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure RunModalError_PreLanguage_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        Mode.Set('pre language', '2067');
        asserterror Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [] Yes 1,234.5;init 1033 [];language -1;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure RunModalError_InitLanguage_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        Mode.Set('init language', '2067');
        asserterror Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [] Ja 1,234.5;init 1033 [];language 2067;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure RunModalError_CallerLanguage_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        Rpt.Language := 2067;
        asserterror Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [] Ja 1,234.5;init 1033 [];language -1;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsError_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        Cases.Save(Rpt);
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [] Yes 1,234.5;not saved;- - -;language -1;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure CallerRegion_InitLanguage_RunModal()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init language', '2067');
        Rpt.FormatRegion := 'de-DE';
        Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [de-DE] Ja 1.234,5;language 2067;region [de-DE];');
        Observer.Verify();
    end;

    [Test]
    procedure CallerRegion_InitLanguage_Execute()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init language', '2067');
        Rpt.FormatRegion := 'de-DE';
        Rpt.Execute('');
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [de-DE] Ja 1.234,5;language 2067;region [de-DE];');
        Observer.Verify();
    end;

    [Test]
    procedure CallerRegion_InitLanguage_SaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init language', '2067');
        Rpt.FormatRegion := 'de-DE';
        Cases.Save(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [de-DE] Ja 1.234,5;nl-BE de-DE 1234,5;');
        Observer.Verify();
    end;

    [Test]
    procedure CallerRegion_InitLanguage_SaveAs_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init language', '2067');
        Rpt.FormatRegion := 'de-DE';
        Cases.Save(Rpt);
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [de-DE] Ja 1.234,5;nl-BE de-DE 1234,5;language 2067;region [de-DE];');
        Observer.Verify();
    end;

    [Test]
    procedure CallerLanguage_InitRegion_RunModal()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init region', 'de-DE');
        Rpt.Language := 2067;
        Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [de-DE] Ja 1.234,5;language 2067;region [de-DE];');
        Observer.Verify();
    end;

    [Test]
    procedure CallerLanguage_InitRegion_SaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init region', 'de-DE');
        Rpt.Language := 2067;
        Cases.Save(Rpt);
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [de-DE] Ja 1.234,5;nl-BE de-DE 1234,5;language 2067;region [de-DE];');
        Observer.Verify();
    end;

    [Test]
    procedure CallerLanguage1031_InitRegionEnUS_SaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init region', 'en-US');
        Rpt.Language := 1031;
        Cases.Save(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1031 [] Ja 1,234.5;de-DE en-US 1234.5;');
        Observer.Verify();
    end;

    [Test]
    procedure CallerBoth_RunModal()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Rpt.Language := 2067;
        Rpt.FormatRegion := 'de-DE';
        Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [de-DE] Ja 1.234,5;language 2067;region [de-DE];');
        Observer.Verify();
    end;

    [Test]
    procedure InitBoth_LanguageFirst_RunModal()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init language', '2067');
        Mode.Set('init region', 'de-DE');
        Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [de-DE] Ja 1.234,5;language 2067;region [de-DE];');
        Observer.Verify();
    end;

    [Test]
    procedure InitBoth_RegionFirst_RunModal()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init region', 'de-DE');
        Mode.Set('init language after', '2067');
        Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [de-DE] Ja 1.234,5;language 2067;region [de-DE];');
        Observer.Verify();
    end;

    [Test]
    procedure InitRegionEnGB_RunModal_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init region', 'en-GB');
        Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [en-GB] Yes 1,234.5;language -1;region [en-GB];');
        Observer.Verify();
    end;

    [Test]
    procedure InitRegionEnGB_SaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init region', 'en-GB');
        Cases.Save(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [en-GB] Yes 1,234.5;en-US en-GB 1234.5;');
        Observer.Verify();
    end;

    [Test]
    procedure InitRegionEnUS_RunModal_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init region', 'en-US');
        Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [] Yes 1,234.5;language -1;region [en-US];');
        Observer.Verify();
    end;

    [Test]
    procedure InitRegionEnUS_Run_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init region', 'en-US');
        Rpt.Run();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [] Yes 1,234.5;init 1033 [];language -1;region [en-US];');
        Observer.Verify();
    end;

    [Test]
    procedure InitRegionEnUS_Execute_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init region', 'en-US');
        Rpt.Execute('');
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [] Yes 1,234.5;language -1;region [en-US];');
        Observer.Verify();
    end;

    [Test]
    procedure InitRegionEnUS_SaveAs_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init region', 'en-US');
        Cases.Save(Rpt);
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [] Yes 1,234.5;en-US en-US 1234.5;language -1;region [en-US];');
        Observer.Verify();
    end;

    [Test]
    procedure InitRegion_StaticRunModal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start();
        Mode.Set('init region', 'de-DE');
        Report.RunModal(Report::"LT RVC Start Rpt", false);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [de-DE] Yes 1.234,5;');
        Observer.Verify();
    end;

    [Test]
    procedure InitRegion_StaticSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
    begin
        Mode.Start();
        Mode.Set('init region', 'de-DE');
        Cases.SaveStatic();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [de-DE] Yes 1.234,5;en-US de-DE 1234,5;');
        Observer.Verify();
    end;

    [Test]
    procedure CallerLanguage_PreLanguage_RunModal()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Rpt.Language := 2067;
        Mode.Set('pre language', '1031');
        Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [] Ja 1,234.5;language 1031;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure CallerLanguage_PreRegion_RunModal()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Rpt.Language := 2067;
        Mode.Set('pre region', 'de-DE');
        Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [] Ja 1,234.5;language 2067;region [de-DE];');
        Observer.Verify();
    end;

    [Test]
    procedure CallerRegion_PreLanguage_RunModal()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Rpt.FormatRegion := 'de-DE';
        Mode.Set('pre language', '1031');
        Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [de-DE] Yes 1.234,5;language 1031;region [de-DE];');
        Observer.Verify();
    end;

    [Test]
    procedure InitRegion_PreLanguage_RunModal()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init region', 'de-DE');
        Mode.Set('pre language', '1031');
        Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [de-DE] Yes 1.234,5;language 1031;region [de-DE];');
        Observer.Verify();
    end;

    [Test]
    procedure InitRegion_PreLanguage_SaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init region', 'de-DE');
        Mode.Set('pre language', '1031');
        Cases.Save(Rpt);
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [de-DE] Yes 1.234,5;de-DE de-DE 1234,5;language 1031;region [de-DE];');
        Observer.Verify();
    end;

    [Test]
    procedure CallerLanguage_PreLanguage_SaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Rpt.Language := 2067;
        Mode.Set('pre language', '1031');
        Cases.Save(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [] Ja 1,234.5;nl-BE en-US 1234.5;');
        Observer.Verify();
    end;

    [Test]
    procedure CallerLanguage1031_PreLanguage_SaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Rpt.Language := 1031;
        Mode.Set('pre language', '2067');
        Cases.Save(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1031 [] Ja 1,234.5;de-DE en-US 1234.5;');
        Observer.Verify();
    end;

    [Test]
    procedure CallerRegion_PreLanguage_SaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Rpt.FormatRegion := 'de-DE';
        Mode.Set('pre language', '2067');
        Cases.Save(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [de-DE] Yes 1.234,5;nl-BE de-DE 1234,5;');
        Observer.Verify();
    end;

    [Test]
    procedure InitLanguage_PreLanguage_RunModal()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init language', '2067');
        Mode.Set('pre language', '1031');
        Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [] Ja 1,234.5;language 1031;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure RunModal_SetLanguage_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Rpt.RunModal();
        Rpt.Language := 2067;
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [] Yes 1,234.5;language 2067;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure RunModal_SetLanguage_RunModal()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Rpt.RunModal();
        Rpt.Language := 2067;
        asserterror Rpt.RunModal();
        Mode.Note(GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [] Yes 1,234.5;The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Run_SetLanguage_RunModal()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Rpt.Run();
        Rpt.Language := 2067;
        Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [] Yes 1,234.5;init 1033 [];pre 2067 [] Ja 1,234.5;language 2067;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure Execute_SetRegion_Run()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Rpt.Execute('');
        Rpt.FormatRegion := 'de-DE';
        asserterror Rpt.Run();
        Mode.Note(GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [] Yes 1,234.5;The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure CallerLanguage_RunModal_SetLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Rpt.Language := 2067;
        Rpt.RunModal();
        Rpt.Language := 1031;
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [] Ja 1,234.5;language 1031;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure Outer_RunModal_CallerRegion()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start();
        Mode.Set('inner', 'runmodal region');
        Mode.Set('outer language', '2067');
        Report.RunModal(Report::"LT RVC Outer Rpt", false);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 2067 [];pre 2067 [de-DE] Ja 1.234,5;outer 2067 [];');
        Observer.Verify();
    end;

    [Test]
    procedure Outer_RunModal_InitRegion()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start();
        Mode.Set('inner', 'runmodal');
        Mode.Set('outer language', '2067');
        Mode.Set('init region', 'de-DE');
        Report.RunModal(Report::"LT RVC Outer Rpt", false);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 2067 [];pre 2067 [de-DE] Ja 1.234,5;outer 2067 [];');
        Observer.Verify();
    end;

    [Test]
    procedure Outer_RunModal_InitLanguage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start();
        Mode.Set('inner', 'runmodal');
        Mode.Set('outer language', '1031');
        Mode.Set('init language', '2067');
        Report.RunModal(Report::"LT RVC Outer Rpt", false);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1031 [];pre 2067 [] Ja 1,234.5;outer 1031 [];');
        Observer.Verify();
    end;

    [Test]
    procedure Outer_StaticRunModal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start();
        Mode.Set('inner', 'static runmodal');
        Mode.Set('outer language', '2067');
        Report.RunModal(Report::"LT RVC Outer Rpt", false);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 2067 [];pre 2067 [] Ja 1,234.5;outer 2067 [];');
        Observer.Verify();
    end;

    [Test]
    procedure Outer_StaticSaveAs()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start();
        Mode.Set('inner', 'static saveas');
        Mode.Set('outer language', '2067');
        Report.RunModal(Report::"LT RVC Outer Rpt", false);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 2067 [];pre 2067 [] Ja 1,234.5;nl-BE en-US 1234.5;outer 2067 [];');
        Observer.Verify();
    end;

    [Test]
    procedure Outer_VariableRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start();
        Mode.Set('inner', 'run');
        Mode.Set('outer language', '2067');
        Report.RunModal(Report::"LT RVC Outer Rpt", false);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 2067 [];pre 2067 [] Ja 1,234.5;outer 2067 [];');
        Observer.Verify();
    end;

    [Test]
    procedure Outer_VariableExecute()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start();
        Mode.Set('inner', 'execute');
        Mode.Set('outer language', '2067');
        Report.RunModal(Report::"LT RVC Outer Rpt", false);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 2067 [];pre 2067 [] Ja 1,234.5;outer 2067 [];');
        Observer.Verify();
    end;

    [Test]
    procedure OuterRegion_RunModal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start();
        Mode.Set('inner', 'runmodal');
        Mode.Set('outer region', 'de-DE');
        Report.RunModal(Report::"LT RVC Outer Rpt", false);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [de-DE];pre 1033 [de-DE] Yes 1.234,5;outer 1033 [de-DE];');
        Observer.Verify();
    end;

    [Test]
    procedure OuterRegion_SaveAs()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start();
        Mode.Set('inner', 'saveas');
        Mode.Set('outer region', 'de-DE');
        Report.RunModal(Report::"LT RVC Outer Rpt", false);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [de-DE];pre 1033 [de-DE] Yes 1.234,5;en-US de-DE 1234,5;outer 1033 [de-DE];');
        Observer.Verify();
    end;

    [Test]
    procedure Outer_SaveAs_CallerRegion()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start();
        Mode.Set('inner', 'saveas region');
        Mode.Set('outer language', '2067');
        Report.RunModal(Report::"LT RVC Outer Rpt", false);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 2067 [];pre 2067 [de-DE] Ja 1.234,5;nl-BE de-DE 1234,5;outer 2067 [];');
        Observer.Verify();
    end;

    [Test]
    procedure RunError_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        asserterror Rpt.Run();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [] Yes 1,234.5;init 1033 [];language -1;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure RunError_CallerLanguage_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        Rpt.Language := 2067;
        asserterror Rpt.Run();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [] Ja 1,234.5;init 1033 [];language -1;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure RunError_InitLanguage_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        Mode.Set('init language', '2067');
        asserterror Rpt.Run();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [] Ja 1,234.5;init 1033 [];language 2067;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure ExecuteError_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        asserterror Rpt.Execute('');
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [] Yes 1,234.5;language -1;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure ExecuteError_CallerLanguage_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        Rpt.Language := 2067;
        asserterror Rpt.Execute('');
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [] Ja 1,234.5;language 2067;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure ExecuteError_InitLanguage_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        Mode.Set('init language', '2067');
        asserterror Rpt.Execute('');
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [] Ja 1,234.5;language 2067;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure ExecuteError_PreLanguage_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        Mode.Set('pre language', '2067');
        asserterror Rpt.Execute('');
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [] Yes 1,234.5;language 2067;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsError_CallerLanguage_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        Rpt.Language := 2067;
        Cases.Save(Rpt);
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [] Ja 1,234.5;not saved;- - -;language 2067;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure RunModalError_CallerLanguage_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        Rpt.Language := 2067;
        asserterror Rpt.RunModal();
        Mode.Drop('fail');
        Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [] Ja 1,234.5;init 1033 [];pre 1033 [] Yes 1,234.5;language -1;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure RunModalError_CallerLanguage_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        Rpt.Language := 2067;
        asserterror Rpt.RunModal();
        Mode.Drop('fail');
        Cases.Save(Rpt);
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [] Ja 1,234.5;init 1033 [];pre 1033 [] Yes 1,234.5;en-US en-US 1234.5;language -1;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure RunModalError_CallerLanguage_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        Rpt.Language := 2067;
        asserterror Rpt.RunModal();
        Mode.Drop('fail');
        Rpt.Execute('');
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [] Ja 1,234.5;init 1033 [];pre 1033 [] Yes 1,234.5;language -1;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure ExecuteError_CallerLanguage_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        Rpt.Language := 2067;
        asserterror Rpt.Execute('');
        Mode.Drop('fail');
        asserterror Rpt.RunModal();
        Mode.Note(GetLastErrorText());
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [] Ja 1,234.5;The object has been run. Use the function CLEAR(Report).;init 1033 [];language -1;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure RunModalError_ThenProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        Rpt.SetMark('m');
        asserterror Rpt.RunModal();
        Mode.Note(Rpt.GetMark());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [] Yes 1,234.5;init 1033 [];mark ;');
        Observer.Verify();
    end;

    [Test]
    procedure RunModalError_InitLanguage_ThenProcedure_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        Mode.Set('init language', '2067');
        Rpt.SetMark('m');
        asserterror Rpt.RunModal();
        Mode.Note(Rpt.GetMark());
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [] Ja 1,234.5;init 1033 [];mark ;language 2067;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure ExecuteError_ThenProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        Rpt.SetMark('m');
        asserterror Rpt.Execute('');
        Mode.Note(Rpt.GetMark());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [] Yes 1,234.5;mark m;');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsError_ThenProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        Rpt.SetMark('m');
        Cases.Save(Rpt);
        Mode.Note(Rpt.GetMark());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [] Yes 1,234.5;not saved;- - -;mark m;');
        Observer.Verify();
    end;

    [Test]
    procedure RunModalError_SetLanguage_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('fail', 'yes');
        asserterror Rpt.RunModal();
        Mode.Drop('fail');
        Rpt.Language := 2067;
        Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [] Yes 1,234.5;init 1033 [];pre 2067 [] Ja 1,234.5;language 2067;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure InitLanguage_PreLanguage_SaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init language', '2067');
        Mode.Set('pre language', '1031');
        Cases.Save(Rpt);
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [] Ja 1,234.5;nl-BE en-US 1234.5;language 1031;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure InitLanguage1031_PreLanguage_SaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init language', '1031');
        Mode.Set('pre language', '2067');
        Cases.Save(Rpt);
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1031 [] Ja 1,234.5;de-DE en-US 1234.5;language 2067;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure InitLanguage_PreLanguage_StaticSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
    begin
        Mode.Start();
        Mode.Set('init language', '2067');
        Mode.Set('pre language', '1031');
        Cases.SaveStatic();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [] Ja 1,234.5;nl-BE en-US 1234.5;');
        Observer.Verify();
    end;

    [Test]
    procedure CallerLanguage_PreLanguage_SaveAs_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Rpt.Language := 2067;
        Mode.Set('pre language', '1031');
        Cases.Save(Rpt);
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 2067 [] Ja 1,234.5;nl-BE en-US 1234.5;language 1031;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure CallerLanguage1033_PreLanguage_SaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Rpt.Language := 1033;
        Mode.Set('pre language', '1031');
        Cases.Save(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];pre 1033 [] Yes 1,234.5;en-US en-US 1234.5;');
        Observer.Verify();
    end;

    [Test]
    procedure Outer_StaticSaveAs_PreLanguage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start();
        Mode.Set('inner', 'static saveas');
        Mode.Set('outer language', '2067');
        Mode.Set('pre language', '1031');
        Report.RunModal(Report::"LT RVC Outer Rpt", false);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 2067 [];pre 2067 [] Ja 1,234.5;de-DE en-US 1234.5;outer 2067 [];');
        Observer.Verify();
    end;

    [Test]
    procedure Outer_SaveAs_PreLanguage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start();
        Mode.Set('inner', 'saveas');
        Mode.Set('outer language', '2067');
        Mode.Set('pre language', '1031');
        Report.RunModal(Report::"LT RVC Outer Rpt", false);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 2067 [];pre 2067 [] Ja 1,234.5;de-DE en-US 1234.5;outer 2067 [];');
        Observer.Verify();
    end;

    [Test]
    procedure QuitInit_RunModal_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init language', '2067');
        Mode.Set('quit', 'yes');
        Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];language 2067;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure QuitInit_Execute_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init language', '2067');
        Mode.Set('quit', 'yes');
        Rpt.Execute('');
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];language 2067;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure QuitInit_Run_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init language', '2067');
        Mode.Set('quit', 'yes');
        Rpt.Run();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];init 1033 [];language 2067;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure QuitInit_Read_RunModal_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('init language', '2067');
        Mode.Set('quit', 'yes');
        Cases.Read(Rpt);
        Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];language 2067;region [];language 2067;region [];');
        Observer.Verify();
    end;

    [Test]
    procedure QuitInit_CallerLanguage_RunModal_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT RVC Cases";
        Rpt: Report "LT RVC Start Rpt";
    begin
        Mode.Start();
        Mode.Set('quit', 'yes');
        Rpt.Language := 2067;
        Rpt.RunModal();
        Cases.Read(Rpt);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init 1033 [];language 2067;region [];');
        Observer.Verify();
    end;
}
