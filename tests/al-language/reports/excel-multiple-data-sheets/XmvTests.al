// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-excellayoutmultipledatasheets-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); reports 76405-76408 of objects/report/properties/excellayoutmultipledatasheets
// Probe: al-runner issue 10589 (report properties). Measured in a standalone app on BC 27.5, 28.5 and 29.0.
// Facts:
//   - a report variable of a report with ExcelLayoutMultipleDataSheets = true (no layout, Word layout, Excel layout) saves the same
//     Xml dataset as the report without it, also Report.SaveAs with a RecordRef;
//   - Run and RunModal of the variable raise the same errors as the static calls of LTXMSMultipleDataSheets.Codeunit.al.
// BC versions: 27 - 29

codeunit 61928 "LT XMV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    // Every <Tag>...</Tag> of Xml with its content replaced by x.
    local procedure MaskElement(Xml: Text; Tag: Text): Text
    var
        StartTag: Text;
        EndTag: Text;
        Result: Text;
        Rest: Text;
        StartAt: Integer;
        EndAt: Integer;
    begin
        StartTag := '<' + Tag + '>';
        EndTag := '</' + Tag + '>';
        Rest := Xml;
        while true do begin
            StartAt := Rest.IndexOf(StartTag);
            if StartAt = 0 then
                break;
            Result += Rest.Substring(1, StartAt + StrLen(StartTag) - 1);
            Rest := Rest.Substring(StartAt + StrLen(StartTag));
            EndAt := Rest.IndexOf(EndTag);
            if EndAt = 0 then
                exit(Result + Rest);
            Result += 'x';
            Rest := Rest.Substring(EndAt);
        end;
        exit(Result + Rest);
    end;

    // The header values a SaveAs takes from the clock at the time it runs.
    local procedure MaskClock(Xml: Text): Text
    begin
        Xml := MaskElement(Xml, 'DateAndTime');
        Xml := MaskElement(Xml, 'Year');
        Xml := MaskElement(Xml, 'MonthNumber');
        Xml := MaskElement(Xml, 'DayNumber');
        Xml := MaskElement(Xml, 'Hour');
        Xml := MaskElement(Xml, 'Minute');
        exit(Xml);
    end;

    local procedure Normalize(var TempBlob: Codeunit "Temp Blob"; ReportName: Text; ReportId: Integer): Text
    var
        InS: InStream;
        Xml: Text;
    begin
        if not TempBlob.HasValue() then
            exit('<no bytes>');
        TempBlob.CreateInStream(InS);
        InS.Read(Xml);
        exit(MaskClock(Xml).Replace(ReportName, '<name>').Replace(Format(ReportId, 0, 9), '<id>'));
    end;

    local procedure VarDataset0(): Text
    var
        Rep: Report "LT XMS Plain";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Saved: Boolean;
    begin
        TempBlob.CreateOutStream(OutS);
        Saved := Rep.SaveAs('', ReportFormat::Xml, OutS);
        exit(Format(Saved) + '|' + Normalize(TempBlob, 'LT XMS Plain', 76405));
    end;

    local procedure StaticRefDataset0(): Text
    var
        Num: Record Integer;
        TempBlob: Codeunit "Temp Blob";
        Ref: RecordRef;
        OutS: OutStream;
        Saved: Boolean;
    begin
        Num.SetRange(Number, 2);
        Ref.GetTable(Num);
        TempBlob.CreateOutStream(OutS);
        Saved := Report.SaveAs(76405, '', ReportFormat::Xml, OutS, Ref);
        exit(Format(Saved) + '|' + Normalize(TempBlob, 'LT XMS Plain', 76405));
    end;

    local procedure VarRun0(Modal: Boolean)
    var
        Rep: Report "LT XMS Plain";
    begin
        Rep.UseRequestPage(false);
        if Modal then
            Rep.RunModal()
        else
            Rep.Run();
        Error('no error');
    end;

    local procedure VarDataset1(): Text
    var
        Rep: Report "LT XMS Multi";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Saved: Boolean;
    begin
        TempBlob.CreateOutStream(OutS);
        Saved := Rep.SaveAs('', ReportFormat::Xml, OutS);
        exit(Format(Saved) + '|' + Normalize(TempBlob, 'LT XMS Multi', 76406));
    end;

    local procedure StaticRefDataset1(): Text
    var
        Num: Record Integer;
        TempBlob: Codeunit "Temp Blob";
        Ref: RecordRef;
        OutS: OutStream;
        Saved: Boolean;
    begin
        Num.SetRange(Number, 2);
        Ref.GetTable(Num);
        TempBlob.CreateOutStream(OutS);
        Saved := Report.SaveAs(76406, '', ReportFormat::Xml, OutS, Ref);
        exit(Format(Saved) + '|' + Normalize(TempBlob, 'LT XMS Multi', 76406));
    end;

    local procedure VarRun1(Modal: Boolean)
    var
        Rep: Report "LT XMS Multi";
    begin
        Rep.UseRequestPage(false);
        if Modal then
            Rep.RunModal()
        else
            Rep.Run();
        Error('no error');
    end;

    local procedure VarDataset2(): Text
    var
        Rep: Report "LT XMS Multi Word";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Saved: Boolean;
    begin
        TempBlob.CreateOutStream(OutS);
        Saved := Rep.SaveAs('', ReportFormat::Xml, OutS);
        exit(Format(Saved) + '|' + Normalize(TempBlob, 'LT XMS Multi Word', 76407));
    end;

    local procedure StaticRefDataset2(): Text
    var
        Num: Record Integer;
        TempBlob: Codeunit "Temp Blob";
        Ref: RecordRef;
        OutS: OutStream;
        Saved: Boolean;
    begin
        Num.SetRange(Number, 2);
        Ref.GetTable(Num);
        TempBlob.CreateOutStream(OutS);
        Saved := Report.SaveAs(76407, '', ReportFormat::Xml, OutS, Ref);
        exit(Format(Saved) + '|' + Normalize(TempBlob, 'LT XMS Multi Word', 76407));
    end;

    local procedure VarRun2(Modal: Boolean)
    var
        Rep: Report "LT XMS Multi Word";
    begin
        Rep.UseRequestPage(false);
        if Modal then
            Rep.RunModal()
        else
            Rep.Run();
        Error('no error');
    end;

    local procedure VarDataset3(): Text
    var
        Rep: Report "LT XMS Multi Excel";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Saved: Boolean;
    begin
        TempBlob.CreateOutStream(OutS);
        Saved := Rep.SaveAs('', ReportFormat::Xml, OutS);
        exit(Format(Saved) + '|' + Normalize(TempBlob, 'LT XMS Multi Excel', 76408));
    end;

    local procedure StaticRefDataset3(): Text
    var
        Num: Record Integer;
        TempBlob: Codeunit "Temp Blob";
        Ref: RecordRef;
        OutS: OutStream;
        Saved: Boolean;
    begin
        Num.SetRange(Number, 2);
        Ref.GetTable(Num);
        TempBlob.CreateOutStream(OutS);
        Saved := Report.SaveAs(76408, '', ReportFormat::Xml, OutS, Ref);
        exit(Format(Saved) + '|' + Normalize(TempBlob, 'LT XMS Multi Excel', 76408));
    end;

    local procedure VarRun3(Modal: Boolean)
    var
        Rep: Report "LT XMS Multi Excel";
    begin
        Rep.UseRequestPage(false);
        if Modal then
            Rep.RunModal()
        else
            Rep.Run();
        Error('no error');
    end;

    [Test]
    procedure XMS_Var_SaveAsXml_Twin()
    var
        Plain: Text;
    begin
        Plain := VarDataset0();
        Observer.Observe('plain saved', Format(Plain.StartsWith('Yes|')));
        Observer.Observe('plain has rows', Format(Plain.Contains('SecondNumber')));
        Observer.Observe('var Multi = plain', Format(VarDataset1() = Plain));
        Observer.Observe('var Multi Word = plain', Format(VarDataset2() = Plain));
        Observer.Observe('var Multi Excel = plain', Format(VarDataset3() = Plain));
        Observer.Expect('plain saved', 'Yes');
        Observer.Expect('plain has rows', 'Yes');
        Observer.Expect('var Multi = plain', 'Yes');
        Observer.Expect('var Multi Word = plain', 'Yes');
        Observer.Expect('var Multi Excel = plain', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure XMS_SaveAsXml_RecordRef_Twin()
    var
        Plain: Text;
    begin
        Plain := StaticRefDataset0();
        Observer.Observe('plain saved', Format(Plain.StartsWith('Yes|')));
        Observer.Observe('plain has rows', Format(Plain.Contains('SecondNumber')));
        Observer.Observe('ref Multi = plain', Format(StaticRefDataset1() = Plain));
        Observer.Observe('ref Multi Word = plain', Format(StaticRefDataset2() = Plain));
        Observer.Observe('ref Multi Excel = plain', Format(StaticRefDataset3() = Plain));
        Observer.Expect('plain saved', 'Yes');
        Observer.Expect('plain has rows', 'Yes');
        Observer.Expect('ref Multi = plain', 'Yes');
        Observer.Expect('ref Multi Word = plain', 'Yes');
        Observer.Expect('ref Multi Excel = plain', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure XMS_Var_Run_Plain()
    begin
        asserterror VarRun0(false);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'Report 76405 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('error|code', 'ReportNoLayout');
        Observer.Verify();
    end;

    [Test]
    procedure XMS_Var_Run_Multi()
    begin
        asserterror VarRun1(false);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'Report 76406 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('error|code', 'ReportNoLayout');
        Observer.Verify();
    end;

    [Test]
    procedure XMS_Var_Run_MultiExcel()
    begin
        asserterror VarRun3(false);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'The current report operation is not supported for Excel Layout reports.');
        Observer.Expect('error|code', 'ReportUnsupportedOperation');
        Observer.Verify();
    end;

    [Test]
    procedure XMS_Var_RunModal_Plain()
    begin
        asserterror VarRun0(true);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'Report 76405 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('error|code', 'ReportNoLayout');
        Observer.Verify();
    end;

    [Test]
    procedure XMS_Var_RunModal_Multi()
    begin
        asserterror VarRun1(true);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'Report 76406 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('error|code', 'ReportNoLayout');
        Observer.Verify();
    end;

    [Test]
    procedure XMS_Var_RunModal_MultiExcel()
    begin
        asserterror VarRun3(true);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'The current report operation is not supported for Excel Layout reports.');
        Observer.Expect('error|code', 'ReportUnsupportedOperation');
        Observer.Verify();
    end;
}
