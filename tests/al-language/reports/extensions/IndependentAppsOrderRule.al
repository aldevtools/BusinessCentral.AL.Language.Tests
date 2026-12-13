// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160), W3 Dataset (67703); cross-app fixtures tests/al-language-xapp-a/R7358XaOrderRule.al
//   (report 97996, log 97993) and the extensions R7358X<b,d,e,f>OrderRule.al in apps B, D, E and F
//   (app E is the folder tests/al-language-xapp-m, app name AL Language XApp M; its labels keep the letter E).
// Area: the rule that orders the report extensions of apps with no dependency path between them (al-runner issue 7358). Four
//   apps extend one report; each candidate rule (app id as text, as Guid bytes, as a SQL Server uniqueidentifier, app name,
//   publisher, publish order, extension object id, extension name) predicts another order of the four (see the fixture file
//   of app A). Observed: the columns of the SaveAs Xml dataset in document order, the order of the OnPreReport triggers, the
//   order of the labels in the dataset, and for the request page the OnOpenPage and OnClosePage order and the order of the
//   fields in the parameters text (each app adds one field after the same base field), and the dataset part of
//   Report.WordXmlPart (the elements from Labels on). Report.WordXmlPart lists the labels and the columns of each data item
//   sorted by name, whatever the app order (B, D, E, F here, with the base column HeadNo after FCol).
//   Also the label order of the two-app reports 97994 and 97995 (B and D; their extensions each declare one label).
// Already pinned elsewhere: two apps, B before D, for the dataset, the triggers and the request page
//   (reports/extensions/IndependentAppsReportExtensions.al; it observes Report.WordXmlPart but does not assert it).
// BC versions: 27-29
codeunit 62361 "RPT Order Rule Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // The Column names of a dataset in document order, each followed by a comma.
    local procedure Columns(Xml: Text): Text
    var
        Dataset: Codeunit "W3 Dataset";
        Line: Text;
        Result: Text;
        At: Integer;
    begin
        foreach Line in Xml.Split(Dataset.Lf()) do begin
            Line := Line.Trim();
            if Line.StartsWith('<Column ') then begin
                At := Line.IndexOf('name="');
                if At > 0 then begin
                    Line := Line.Substring(At + StrLen('name="'));
                    Result += Line.Substring(1, Line.IndexOf('"') - 1) + ',';
                end;
            end;
        end;
        exit(Result);
    end;

    [Test]
    procedure OrderRule_DatasetColumns()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "RPT XA Indep Log";
        Dataset: Codeunit "W3 Dataset";
        Xml: Text;
    begin
        Log.Take();
        Observer.Observe('saved', Format(Dataset.Save(Report::"RPT XA Order Rule", '', Xml)));
        Observer.Observe('columns', Columns(Xml));
        Observer.Expect('saved', 'Yes');
        Observer.Expect('columns', 'HeadNo,ECol,BCol,DCol,FCol,');
        Observer.Verify();
    end;

    [Test]
    procedure OrderRule_OnPreReportTriggers()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "RPT XA Indep Log";
        Dataset: Codeunit "W3 Dataset";
        Xml: Text;
    begin
        Log.Take();
        Observer.Observe('saved', Format(Dataset.Save(Report::"RPT XA Order Rule", '', Xml)));
        Observer.Observe('log', Log.Take());
        Observer.Expect('saved', 'Yes');
        Observer.Expect('log', 'A:pre;E:pre;B:pre;D:pre;F:pre;');
        Observer.Verify();
    end;

    // The local names of the elements of a Word XML part in document order (the root first), each followed by a comma.
    local procedure ElementNames(Part: Text): Text
    var
        Doc: XmlDocument;
        Root: XmlElement;
        Node: XmlNode;
        Result: Text;
    begin
        if not XmlDocument.ReadFrom(Part, Doc) then
            exit('not xml');
        if not Doc.GetRoot(Root) then
            exit('no root');
        Result := Root.LocalName() + ',';
        foreach Node in Root.GetDescendantElements() do
            Result += Node.AsXmlElement().LocalName() + ',';
        exit(Result);
    end;

    // Report.WordXmlPart of the four-app report: the issue's own surface (al-runner issue 7358). The elements before Labels are
    // report and company metadata that can change with the BC build. From Labels on, the labels and the columns of each data item
    // are sorted by name, whatever the app order (B, D, E, F here, with the base column HeadNo after FCol).
    [Test]
    procedure OrderRule_WordXmlPart()
    var
        Observer: Codeunit "Probe Observer";
        Names: Text;
    begin
        Names := ElementNames(Report.WordXmlPart(Report::"RPT XA Order Rule"));
        Observer.Observe('elements', Names);
        Observer.Observe('elements from Labels', Names.Substring(Names.IndexOf(',Labels,') + 1));
        Observer.Ignore('elements'); // metadata part: observed, not asserted
        Observer.Expect('elements from Labels', 'Labels,BaseLabel,BLabel,DLabel,ELabel,FLabel,Head,BCol,DCol,ECol,FCol,HeadNo,');
        Observer.Verify();
    end;

    // The Label names of a dataset in document order, each followed by a comma.
    local procedure LabelNames(Xml: Text): Text
    var
        Dataset: Codeunit "W3 Dataset";
        Line: Text;
        Result: Text;
        At: Integer;
    begin
        foreach Line in Xml.Split(Dataset.Lf()) do begin
            Line := Line.Trim();
            if Line.StartsWith('<Label ') then begin
                At := Line.IndexOf('name="');
                if At > 0 then begin
                    Line := Line.Substring(At + StrLen('name="'));
                    Result += Line.Substring(1, Line.IndexOf('"') - 1) + ',';
                end;
            end;
        end;
        exit(Result);
    end;

    local procedure ObserveLabels(ReportId: Integer; Expected: Text)
    var
        Observer: Codeunit "Probe Observer";
        Dataset: Codeunit "W3 Dataset";
        Log: Codeunit "RPT XA Indep Log";
        Xml: Text;
    begin
        Log.Take();
        Observer.Observe('saved', Format(Dataset.Save(ReportId, '', Xml)));
        Observer.Observe('labels', LabelNames(Xml));
        Observer.Expect('saved', 'Yes');
        Observer.Expect('labels', Expected);
        Observer.Verify();
    end;

    [Test]
    procedure OrderRule_Labels()
    begin
        ObserveLabels(Report::"RPT XA Order Rule", 'BaseLabel,ELabel,BLabel,DLabel,FLabel,');
    end;

    [Test]
    procedure TwoApps_ReportOne_Labels()
    begin
        ObserveLabels(Report::"RPT XA Indep One", 'BaseLabel,BLabel,DLabel,');
    end;

    [Test]
    procedure TwoApps_ReportTwo_Labels()
    begin
        ObserveLabels(Report::"RPT XA Indep Two", 'BaseLabel,BLabel,DLabel,');
    end;

    [Test]
    [HandlerFunctions('OrderRuleHandler')]
    procedure OrderRule_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "RPT XA Indep Log";
        Parameters: Text;
        At: Integer;
    begin
        Log.Take();
        Parameters := Report.RunRequestPage(Report::"RPT XA Order Rule");
        Observer.Observe('log', Log.Take());
        At := Parameters.IndexOf('<Options>');
        if At > 0 then begin
            Parameters := Parameters.Substring(At + StrLen('<Options>'));
            At := Parameters.IndexOf('</Options>');
            if At > 0 then
                Parameters := Parameters.Substring(1, At - 1);
        end;
        Observer.Observe('options', Parameters);
        Observer.Expect('log', 'A:rp open;E:rp open;B:rp open;D:rp open;F:rp open;A:rp close;E:rp close;B:rp close;D:rp close;F:rp close;');
        Observer.Expect('options', '<Field name="BaseOptionValue">false</Field><Field name="EFieldValue">false</Field><Field name="BFieldValue">false</Field><Field name="DFieldValue">false</Field><Field name="FFieldValue">false</Field>');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OrderRuleHandler(var RP: TestRequestPage "RPT XA Order Rule")
    begin
        RP.OK().Invoke();
    end;

    // Report.RunModal with the request page: only the Cancel path. Report 97996 has a dataset and is not ProcessingOnly, so its
    // request page has no OK action ("The built-in action = OK is not found on the page"), and Preview fails because
    // the report has no layout ("Report 97996 does not have a valid layout"). The OK order of the request page triggers is pinned
    // through Report.RunRequestPage above.
    [Test]
    [HandlerFunctions('CancelRunHandler')]
    procedure OrderRule_RunModal_RequestPageCancel()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "RPT XA Indep Log";
    begin
        Log.Take();
        Report.RunModal(Report::"RPT XA Order Rule", true);
        Observer.Observe('until handler', HandlerLog);
        Observer.Observe('after handler', Log.Take());
        // Observed on the corpus CI legs 27.5, 28.5 and 29.0 (run 43617767705), the same on each.
        Observer.Expect('until handler', 'A:rp open;E:rp open;B:rp open;D:rp open;F:rp open;');
        Observer.Expect('after handler', 'A:rp close;E:rp close;B:rp close;D:rp close;F:rp close;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure CancelRunHandler(var RP: TestRequestPage "RPT XA Order Rule")
    var
        Log: Codeunit "RPT XA Indep Log";
    begin
        HandlerLog := Log.Take();
        RP.Cancel().Invoke();
    end;

    var
        HandlerLog: Text;
}
