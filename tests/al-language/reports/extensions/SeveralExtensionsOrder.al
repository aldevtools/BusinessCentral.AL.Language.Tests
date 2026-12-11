codeunit 70751 "RPT SV Order Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // The DataItem and Column names of a dataset in document order: ' Head[' for a data item, 'HeadNo,' for a column.
    local procedure Names(Xml: Text): Text
    var
        Dataset: Codeunit "W3 Dataset";
        Line: Text;
        Result: Text;
    begin
        foreach Line in Xml.Split(Dataset.Lf()) do begin
            Line := Line.Trim();
            if Line.StartsWith('<DataItem ') then
                Result += ' ' + Between(Line, 'name="', '"') + '[';
            if Line.StartsWith('<Column ') then
                Result += Between(Line, 'name="', '"') + ',';
            if Line.StartsWith('</DataItem>') then
                Result += ']';
        end;
        exit(Result);
    end;

    // The Label names of a dataset in document order, each followed by a comma.
    local procedure LabelNames(Xml: Text): Text
    var
        Dataset: Codeunit "W3 Dataset";
        Line: Text;
        Result: Text;
    begin
        foreach Line in Xml.Split(Dataset.Lf()) do begin
            Line := Line.Trim();
            if Line.StartsWith('<Label ') then
                Result += Between(Line, 'name="', '"') + ',';
        end;
        exit(Result);
    end;

    local procedure Between(Value: Text; StartTag: Text; EndTag: Text): Text
    var
        At: Integer;
    begin
        At := Value.IndexOf(StartTag);
        if At = 0 then
            exit('');
        Value := Value.Substring(At + StrLen(StartTag));
        At := Value.IndexOf(EndTag);
        if At = 0 then
            exit(Value);
        exit(Value.Substring(1, At - 1));
    end;

    local procedure DatasetAndTriggers(var Observer: Codeunit "Probe Observer"; ReportId: Integer)
    var
        Log: Codeunit "RPT SV Log";
        Dataset: Codeunit "W3 Dataset";
        Xml: Text;
    begin
        Log.Take();
        Observer.Observe('saved', Format(Dataset.Save(ReportId, '', Xml)));
        Observer.Observe('dataset', Names(Xml));
        Observer.Observe('log', Log.Take());
    end;

    local procedure Labels(var Observer: Codeunit "Probe Observer"; ReportId: Integer)
    var
        Log: Codeunit "RPT SV Log";
        Dataset: Codeunit "W3 Dataset";
        Xml: Text;
    begin
        Log.Take();
        Observer.Observe('saved', Format(Dataset.Save(ReportId, '', Xml)));
        Observer.Observe('labels', LabelNames(Xml));
    end;

    local procedure RequestPage(var Observer: Codeunit "Probe Observer"; ReportId: Integer)
    var
        Log: Codeunit "RPT SV Log";
        Parameters: Text;
        At: Integer;
    begin
        Log.Take();
        Parameters := Report.RunRequestPage(ReportId);
        Observer.Observe('log', Log.Take());
        At := Parameters.IndexOf('<Options>');
        if At > 0 then begin
            Parameters := Parameters.Substring(At + StrLen('<Options>'));
            At := Parameters.IndexOf('</Options>');
            if At > 0 then
                Parameters := Parameters.Substring(1, At - 1);
        end;
        Observer.Observe('options', Parameters);
    end;

    // Two independent apps, the first by app id holds 2
    [Test]
    procedure TwoApps_M2B1_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV01 M2B1");
        Observer.Finish();
    end;

    [Test]
    procedure TwoApps_M2B1_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV01 M2B1");
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Rp01')]
    procedure TwoApps_M2B1_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV01 M2B1");
        Observer.Finish();
    end;

    // Two independent apps, the last by app id holds 2
    [Test]
    procedure TwoApps_B1F2_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV02 B1F2");
        Observer.Finish();
    end;

    [Test]
    procedure TwoApps_B1F2_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV02 B1F2");
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Rp02')]
    procedure TwoApps_B1F2_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV02 B1F2");
        Observer.Finish();
    end;

    // Two independent apps, the last holds 3
    [Test]
    procedure TwoApps_M1D3_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV03 M1D3");
        Observer.Finish();
    end;

    [Test]
    procedure TwoApps_M1D3_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV03 M1D3");
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Rp03')]
    procedure TwoApps_M1D3_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV03 M1D3");
        Observer.Finish();
    end;

    // Two independent apps, the first holds 3
    [Test]
    procedure TwoApps_B3F1_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV04 B3F1");
        Observer.Finish();
    end;

    [Test]
    procedure TwoApps_B3F1_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV04 B3F1");
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Rp04')]
    procedure TwoApps_B3F1_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV04 B3F1");
        Observer.Finish();
    end;

    // Two independent apps, both hold several
    [Test]
    procedure TwoApps_M2F3_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV05 M2F3");
        Observer.Finish();
    end;

    [Test]
    procedure TwoApps_M2F3_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV05 M2F3");
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Rp05')]
    procedure TwoApps_M2F3_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV05 M2F3");
        Observer.Finish();
    end;

    // Three independent apps, the first holds 2
    [Test]
    procedure ThreeApps_M2B1D1_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV06 M2B1D1");
        Observer.Finish();
    end;

    [Test]
    procedure ThreeApps_M2B1D1_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV06 M2B1D1");
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Rp06')]
    procedure ThreeApps_M2B1D1_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV06 M2B1D1");
        Observer.Finish();
    end;

    // Three independent apps, the middle holds 2
    [Test]
    procedure ThreeApps_B1D2F1_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV07 B1D2F1");
        Observer.Finish();
    end;

    [Test]
    procedure ThreeApps_B1D2F1_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV07 B1D2F1");
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Rp07')]
    procedure ThreeApps_B1D2F1_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV07 B1D2F1");
        Observer.Finish();
    end;

    // Three independent apps, the last holds 3
    [Test]
    procedure ThreeApps_M1D1F3_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV08 M1D1F3");
        Observer.Finish();
    end;

    [Test]
    procedure ThreeApps_M1D1F3_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV08 M1D1F3");
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Rp08')]
    procedure ThreeApps_M1D1F3_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV08 M1D1F3");
        Observer.Finish();
    end;

    // Three independent apps, the first holds 3
    [Test]
    procedure ThreeApps_M3B1F1_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV09 M3B1F1");
        Observer.Finish();
    end;

    [Test]
    procedure ThreeApps_M3B1F1_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV09 M3B1F1");
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Rp09')]
    procedure ThreeApps_M3B1F1_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV09 M3B1F1");
        Observer.Finish();
    end;

    // Three independent apps, two hold several
    [Test]
    procedure ThreeApps_M2D1F2_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV10 M2D1F2");
        Observer.Finish();
    end;

    [Test]
    procedure ThreeApps_M2D1F2_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV10 M2D1F2");
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Rp10')]
    procedure ThreeApps_M2D1F2_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV10 M2D1F2");
        Observer.Finish();
    end;

    // Four independent apps, three hold several
    [Test]
    procedure FourApps_M2B3D1F2_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV11 M2B3D1F2");
        Observer.Finish();
    end;

    [Test]
    procedure FourApps_M2B3D1F2_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV11 M2B3D1F2");
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Rp11')]
    procedure FourApps_M2B3D1F2_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV11 M2B3D1F2");
        Observer.Finish();
    end;

    // Dependency path: B depends on A, A holds 2 (A also holds the report)
    [Test]
    procedure DependencyPath_A2B1_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV12 A2B1");
        Observer.Finish();
    end;

    [Test]
    procedure DependencyPath_A2B1_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV12 A2B1");
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Rp12')]
    procedure DependencyPath_A2B1_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV12 A2B1");
        Observer.Finish();
    end;

    // A holds the report and 2 extensions; B (2) and D (1) depend on A, not on each other
    [Test]
    procedure DependencyPath_A2B2D1_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV13 A2B2D1");
        Observer.Finish();
    end;

    [Test]
    procedure DependencyPath_A2B2D1_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV13 A2B2D1");
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Rp13')]
    procedure DependencyPath_A2B2D1_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV13 A2B2D1");
        Observer.Finish();
    end;

    [RequestPageHandler]
    procedure Rp01(var RP: TestRequestPage "RPT SV01 M2B1")
    begin
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure Rp02(var RP: TestRequestPage "RPT SV02 B1F2")
    begin
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure Rp03(var RP: TestRequestPage "RPT SV03 M1D3")
    begin
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure Rp04(var RP: TestRequestPage "RPT SV04 B3F1")
    begin
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure Rp05(var RP: TestRequestPage "RPT SV05 M2F3")
    begin
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure Rp06(var RP: TestRequestPage "RPT SV06 M2B1D1")
    begin
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure Rp07(var RP: TestRequestPage "RPT SV07 B1D2F1")
    begin
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure Rp08(var RP: TestRequestPage "RPT SV08 M1D1F3")
    begin
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure Rp09(var RP: TestRequestPage "RPT SV09 M3B1F1")
    begin
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure Rp10(var RP: TestRequestPage "RPT SV10 M2D1F2")
    begin
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure Rp11(var RP: TestRequestPage "RPT SV11 M2B3D1F2")
    begin
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure Rp12(var RP: TestRequestPage "RPT SV12 A2B1")
    begin
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure Rp13(var RP: TestRequestPage "RPT SV13 A2B2D1")
    begin
        RP.OK().Invoke();
    end;

}
