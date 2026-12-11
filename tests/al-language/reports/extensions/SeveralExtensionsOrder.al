// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160), W3 Dataset (67703); cross-app fixtures tests/al-language-xapp-a/R10582XaSeveralReports.al
//   (reports 70720 to 70732, log 70750; reports 70731 and 70732 also have extensions in this app A), extensions in
//   xapp-a/R10582ASv*.al, xapp-b/R10582BSv*.al, xapp-d/R10582DSv*.al, xapp-f/R10582FSv*.al, xapp-m/R10582MSv*.al (ids 74200 to 74324).
// Area: several report extensions of one report: one app with 2 or 3 extensions, 2, 3 and 4 independent apps with 1, 2 or 3 extensions
//   each, and an app that holds the report and extensions of its own (al-runner issue 10582). The apps B, D, F and M depend on app A
//   and not on each other. Their object names, publishers, app ids and the order of publishing are chosen so that only the app id
//   orders them as observed (publishers sort M, D, F, B; app names B, D, F, M; app ids M, B, D, F).
// Probe: written against BC 27.5, 28.5 and 29.0 (local observation); the corpus CI run on the pull request confirms.
// Facts (every cell on every version): the extensions apply in the order of the app ids of their apps, and within one app in the
//   order of their object ids (not their names). Each extension adds its column, its data item (addlast), its before and after triggers
//   of the first data item, its OnPreReport and OnPostReport, its request page field, its OnOpenPage and OnClosePage and its label in that
//   one order, so the dataset columns and data items, the label list, the trigger log and the request page fields (and their
//   OnOpenPage and OnClosePage log lines) all follow it. Each trigger kind runs through all extensions in that order before the next.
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
        Observer.Expect('saved', 'Yes');
        Observer.Expect('dataset', ' Head[HeadNo,M1Col,M2Col,B1Col, M1Item[M1ItemNo,] M2Item[M2ItemNo,] B1Item[B1ItemNo,]]');
        Observer.Expect('log', 'base:pre;M1:pre;M2:pre;B1:pre;M1:bpre;M2:bpre;B1:bpre;base:pre data item;M1:apre;M2:apre;B1:apre;M1:bagr;M2:bagr;B1:bagr;base:row;M1:aagr;M2:aagr;B1:aagr;M1:item row;M2:item row;B1:item row;M1:bpost;M2:bpost;B1:bpost;base:post data item;M1:apost;M2:apost;B1:apost;base:post;M1:post;M2:post;B1:post;');
        Observer.Verify();
    end;

    [Test]
    procedure TwoApps_M2B1_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV01 M2B1");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('labels', 'BaseLabel,M1Label,M2Label,B1Label,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Rp01')]
    procedure TwoApps_M2B1_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV01 M2B1");
        Observer.Expect('log', 'base:rp open;M1:rp open;M2:rp open;B1:rp open;base:rp close;M1:rp close;M2:rp close;B1:rp close;');
        Observer.Expect('options', '<Field name="BaseOptionValue">false</Field><Field name="M1FieldValue">false</Field><Field name="M2FieldValue">false</Field><Field name="B1FieldValue">false</Field>');
        Observer.Verify();
    end;

    // Two independent apps, the last by app id holds 2
    [Test]
    procedure TwoApps_B1F2_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV02 B1F2");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('dataset', ' Head[HeadNo,B1Col,F1Col,F2Col, B1Item[B1ItemNo,] F1Item[F1ItemNo,] F2Item[F2ItemNo,]]');
        Observer.Expect('log', 'base:pre;B1:pre;F1:pre;F2:pre;B1:bpre;F1:bpre;F2:bpre;base:pre data item;B1:apre;F1:apre;F2:apre;B1:bagr;F1:bagr;F2:bagr;base:row;B1:aagr;F1:aagr;F2:aagr;B1:item row;F1:item row;F2:item row;B1:bpost;F1:bpost;F2:bpost;base:post data item;B1:apost;F1:apost;F2:apost;base:post;B1:post;F1:post;F2:post;');
        Observer.Verify();
    end;

    [Test]
    procedure TwoApps_B1F2_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV02 B1F2");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('labels', 'BaseLabel,B1Label,F1Label,F2Label,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Rp02')]
    procedure TwoApps_B1F2_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV02 B1F2");
        Observer.Expect('log', 'base:rp open;B1:rp open;F1:rp open;F2:rp open;base:rp close;B1:rp close;F1:rp close;F2:rp close;');
        Observer.Expect('options', '<Field name="BaseOptionValue">false</Field><Field name="B1FieldValue">false</Field><Field name="F1FieldValue">false</Field><Field name="F2FieldValue">false</Field>');
        Observer.Verify();
    end;

    // Two independent apps, the last holds 3
    [Test]
    procedure TwoApps_M1D3_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV03 M1D3");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('dataset', ' Head[HeadNo,M1Col,D1Col,D2Col,D3Col, M1Item[M1ItemNo,] D1Item[D1ItemNo,] D2Item[D2ItemNo,] D3Item[D3ItemNo,]]');
        Observer.Expect('log', 'base:pre;M1:pre;D1:pre;D2:pre;D3:pre;M1:bpre;D1:bpre;D2:bpre;D3:bpre;base:pre data item;M1:apre;D1:apre;D2:apre;D3:apre;M1:bagr;D1:bagr;D2:bagr;D3:bagr;base:row;M1:aagr;D1:aagr;D2:aagr;D3:aagr;M1:item row;D1:item row;D2:item row;D3:item row;M1:bpost;D1:bpost;D2:bpost;D3:bpost;base:post data item;M1:apost;D1:apost;D2:apost;D3:apost;base:post;M1:post;D1:post;D2:post;D3:post;');
        Observer.Verify();
    end;

    [Test]
    procedure TwoApps_M1D3_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV03 M1D3");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('labels', 'BaseLabel,M1Label,D1Label,D2Label,D3Label,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Rp03')]
    procedure TwoApps_M1D3_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV03 M1D3");
        Observer.Expect('log', 'base:rp open;M1:rp open;D1:rp open;D2:rp open;D3:rp open;base:rp close;M1:rp close;D1:rp close;D2:rp close;D3:rp close;');
        Observer.Expect('options', '<Field name="BaseOptionValue">false</Field><Field name="M1FieldValue">false</Field><Field name="D1FieldValue">false</Field><Field name="D2FieldValue">false</Field><Field name="D3FieldValue">false</Field>');
        Observer.Verify();
    end;

    // Two independent apps, the first holds 3
    [Test]
    procedure TwoApps_B3F1_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV04 B3F1");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('dataset', ' Head[HeadNo,B1Col,B2Col,B3Col,F1Col, B1Item[B1ItemNo,] B2Item[B2ItemNo,] B3Item[B3ItemNo,] F1Item[F1ItemNo,]]');
        Observer.Expect('log', 'base:pre;B1:pre;B2:pre;B3:pre;F1:pre;B1:bpre;B2:bpre;B3:bpre;F1:bpre;base:pre data item;B1:apre;B2:apre;B3:apre;F1:apre;B1:bagr;B2:bagr;B3:bagr;F1:bagr;base:row;B1:aagr;B2:aagr;B3:aagr;F1:aagr;B1:item row;B2:item row;B3:item row;F1:item row;B1:bpost;B2:bpost;B3:bpost;F1:bpost;base:post data item;B1:apost;B2:apost;B3:apost;F1:apost;base:post;B1:post;B2:post;B3:post;F1:post;');
        Observer.Verify();
    end;

    [Test]
    procedure TwoApps_B3F1_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV04 B3F1");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('labels', 'BaseLabel,B1Label,B2Label,B3Label,F1Label,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Rp04')]
    procedure TwoApps_B3F1_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV04 B3F1");
        Observer.Expect('log', 'base:rp open;B1:rp open;B2:rp open;B3:rp open;F1:rp open;base:rp close;B1:rp close;B2:rp close;B3:rp close;F1:rp close;');
        Observer.Expect('options', '<Field name="BaseOptionValue">false</Field><Field name="B1FieldValue">false</Field><Field name="B2FieldValue">false</Field><Field name="B3FieldValue">false</Field><Field name="F1FieldValue">false</Field>');
        Observer.Verify();
    end;

    // Two independent apps, both hold several
    [Test]
    procedure TwoApps_M2F3_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV05 M2F3");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('dataset', ' Head[HeadNo,M1Col,M2Col,F1Col,F2Col,F3Col, M1Item[M1ItemNo,] M2Item[M2ItemNo,] F1Item[F1ItemNo,] F2Item[F2ItemNo,] F3Item[F3ItemNo,]]');
        Observer.Expect('log', 'base:pre;M1:pre;M2:pre;F1:pre;F2:pre;F3:pre;M1:bpre;M2:bpre;F1:bpre;F2:bpre;F3:bpre;base:pre data item;M1:apre;M2:apre;F1:apre;F2:apre;F3:apre;M1:bagr;M2:bagr;F1:bagr;F2:bagr;F3:bagr;base:row;M1:aagr;M2:aagr;F1:aagr;F2:aagr;F3:aagr;M1:item row;M2:item row;F1:item row;F2:item row;F3:item row;M1:bpost;M2:bpost;F1:bpost;F2:bpost;F3:bpost;base:post data item;M1:apost;M2:apost;F1:apost;F2:apost;F3:apost;base:post;M1:post;M2:post;F1:post;F2:post;F3:post;');
        Observer.Verify();
    end;

    [Test]
    procedure TwoApps_M2F3_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV05 M2F3");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('labels', 'BaseLabel,M1Label,M2Label,F1Label,F2Label,F3Label,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Rp05')]
    procedure TwoApps_M2F3_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV05 M2F3");
        Observer.Expect('log', 'base:rp open;M1:rp open;M2:rp open;F1:rp open;F2:rp open;F3:rp open;base:rp close;M1:rp close;M2:rp close;F1:rp close;F2:rp close;F3:rp close;');
        Observer.Expect('options', '<Field name="BaseOptionValue">false</Field><Field name="M1FieldValue">false</Field><Field name="M2FieldValue">false</Field><Field name="F1FieldValue">false</Field><Field name="F2FieldValue">false</Field><Field name="F3FieldValue">false</Field>');
        Observer.Verify();
    end;

    // Three independent apps, the first holds 2
    [Test]
    procedure ThreeApps_M2B1D1_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV06 M2B1D1");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('dataset', ' Head[HeadNo,M1Col,M2Col,B1Col,D1Col, M1Item[M1ItemNo,] M2Item[M2ItemNo,] B1Item[B1ItemNo,] D1Item[D1ItemNo,]]');
        Observer.Expect('log', 'base:pre;M1:pre;M2:pre;B1:pre;D1:pre;M1:bpre;M2:bpre;B1:bpre;D1:bpre;base:pre data item;M1:apre;M2:apre;B1:apre;D1:apre;M1:bagr;M2:bagr;B1:bagr;D1:bagr;base:row;M1:aagr;M2:aagr;B1:aagr;D1:aagr;M1:item row;M2:item row;B1:item row;D1:item row;M1:bpost;M2:bpost;B1:bpost;D1:bpost;base:post data item;M1:apost;M2:apost;B1:apost;D1:apost;base:post;M1:post;M2:post;B1:post;D1:post;');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeApps_M2B1D1_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV06 M2B1D1");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('labels', 'BaseLabel,M1Label,M2Label,B1Label,D1Label,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Rp06')]
    procedure ThreeApps_M2B1D1_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV06 M2B1D1");
        Observer.Expect('log', 'base:rp open;M1:rp open;M2:rp open;B1:rp open;D1:rp open;base:rp close;M1:rp close;M2:rp close;B1:rp close;D1:rp close;');
        Observer.Expect('options', '<Field name="BaseOptionValue">false</Field><Field name="M1FieldValue">false</Field><Field name="M2FieldValue">false</Field><Field name="B1FieldValue">false</Field><Field name="D1FieldValue">false</Field>');
        Observer.Verify();
    end;

    // Three independent apps, the middle holds 2
    [Test]
    procedure ThreeApps_B1D2F1_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV07 B1D2F1");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('dataset', ' Head[HeadNo,B1Col,D1Col,D2Col,F1Col, B1Item[B1ItemNo,] D1Item[D1ItemNo,] D2Item[D2ItemNo,] F1Item[F1ItemNo,]]');
        Observer.Expect('log', 'base:pre;B1:pre;D1:pre;D2:pre;F1:pre;B1:bpre;D1:bpre;D2:bpre;F1:bpre;base:pre data item;B1:apre;D1:apre;D2:apre;F1:apre;B1:bagr;D1:bagr;D2:bagr;F1:bagr;base:row;B1:aagr;D1:aagr;D2:aagr;F1:aagr;B1:item row;D1:item row;D2:item row;F1:item row;B1:bpost;D1:bpost;D2:bpost;F1:bpost;base:post data item;B1:apost;D1:apost;D2:apost;F1:apost;base:post;B1:post;D1:post;D2:post;F1:post;');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeApps_B1D2F1_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV07 B1D2F1");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('labels', 'BaseLabel,B1Label,D1Label,D2Label,F1Label,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Rp07')]
    procedure ThreeApps_B1D2F1_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV07 B1D2F1");
        Observer.Expect('log', 'base:rp open;B1:rp open;D1:rp open;D2:rp open;F1:rp open;base:rp close;B1:rp close;D1:rp close;D2:rp close;F1:rp close;');
        Observer.Expect('options', '<Field name="BaseOptionValue">false</Field><Field name="B1FieldValue">false</Field><Field name="D1FieldValue">false</Field><Field name="D2FieldValue">false</Field><Field name="F1FieldValue">false</Field>');
        Observer.Verify();
    end;

    // Three independent apps, the last holds 3
    [Test]
    procedure ThreeApps_M1D1F3_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV08 M1D1F3");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('dataset', ' Head[HeadNo,M1Col,D1Col,F1Col,F2Col,F3Col, M1Item[M1ItemNo,] D1Item[D1ItemNo,] F1Item[F1ItemNo,] F2Item[F2ItemNo,] F3Item[F3ItemNo,]]');
        Observer.Expect('log', 'base:pre;M1:pre;D1:pre;F1:pre;F2:pre;F3:pre;M1:bpre;D1:bpre;F1:bpre;F2:bpre;F3:bpre;base:pre data item;M1:apre;D1:apre;F1:apre;F2:apre;F3:apre;M1:bagr;D1:bagr;F1:bagr;F2:bagr;F3:bagr;base:row;M1:aagr;D1:aagr;F1:aagr;F2:aagr;F3:aagr;M1:item row;D1:item row;F1:item row;F2:item row;F3:item row;M1:bpost;D1:bpost;F1:bpost;F2:bpost;F3:bpost;base:post data item;M1:apost;D1:apost;F1:apost;F2:apost;F3:apost;base:post;M1:post;D1:post;F1:post;F2:post;F3:post;');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeApps_M1D1F3_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV08 M1D1F3");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('labels', 'BaseLabel,M1Label,D1Label,F1Label,F2Label,F3Label,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Rp08')]
    procedure ThreeApps_M1D1F3_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV08 M1D1F3");
        Observer.Expect('log', 'base:rp open;M1:rp open;D1:rp open;F1:rp open;F2:rp open;F3:rp open;base:rp close;M1:rp close;D1:rp close;F1:rp close;F2:rp close;F3:rp close;');
        Observer.Expect('options', '<Field name="BaseOptionValue">false</Field><Field name="M1FieldValue">false</Field><Field name="D1FieldValue">false</Field><Field name="F1FieldValue">false</Field><Field name="F2FieldValue">false</Field><Field name="F3FieldValue">false</Field>');
        Observer.Verify();
    end;

    // Three independent apps, the first holds 3
    [Test]
    procedure ThreeApps_M3B1F1_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV09 M3B1F1");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('dataset', ' Head[HeadNo,M1Col,M2Col,M3Col,B1Col,F1Col, M1Item[M1ItemNo,] M2Item[M2ItemNo,] M3Item[M3ItemNo,] B1Item[B1ItemNo,] F1Item[F1ItemNo,]]');
        Observer.Expect('log', 'base:pre;M1:pre;M2:pre;M3:pre;B1:pre;F1:pre;M1:bpre;M2:bpre;M3:bpre;B1:bpre;F1:bpre;base:pre data item;M1:apre;M2:apre;M3:apre;B1:apre;F1:apre;M1:bagr;M2:bagr;M3:bagr;B1:bagr;F1:bagr;base:row;M1:aagr;M2:aagr;M3:aagr;B1:aagr;F1:aagr;M1:item row;M2:item row;M3:item row;B1:item row;F1:item row;M1:bpost;M2:bpost;M3:bpost;B1:bpost;F1:bpost;base:post data item;M1:apost;M2:apost;M3:apost;B1:apost;F1:apost;base:post;M1:post;M2:post;M3:post;B1:post;F1:post;');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeApps_M3B1F1_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV09 M3B1F1");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('labels', 'BaseLabel,M1Label,M2Label,M3Label,B1Label,F1Label,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Rp09')]
    procedure ThreeApps_M3B1F1_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV09 M3B1F1");
        Observer.Expect('log', 'base:rp open;M1:rp open;M2:rp open;M3:rp open;B1:rp open;F1:rp open;base:rp close;M1:rp close;M2:rp close;M3:rp close;B1:rp close;F1:rp close;');
        Observer.Expect('options', '<Field name="BaseOptionValue">false</Field><Field name="M1FieldValue">false</Field><Field name="M2FieldValue">false</Field><Field name="M3FieldValue">false</Field><Field name="B1FieldValue">false</Field><Field name="F1FieldValue">false</Field>');
        Observer.Verify();
    end;

    // Three independent apps, two hold several
    [Test]
    procedure ThreeApps_M2D1F2_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV10 M2D1F2");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('dataset', ' Head[HeadNo,M1Col,M2Col,D1Col,F1Col,F2Col, M1Item[M1ItemNo,] M2Item[M2ItemNo,] D1Item[D1ItemNo,] F1Item[F1ItemNo,] F2Item[F2ItemNo,]]');
        Observer.Expect('log', 'base:pre;M1:pre;M2:pre;D1:pre;F1:pre;F2:pre;M1:bpre;M2:bpre;D1:bpre;F1:bpre;F2:bpre;base:pre data item;M1:apre;M2:apre;D1:apre;F1:apre;F2:apre;M1:bagr;M2:bagr;D1:bagr;F1:bagr;F2:bagr;base:row;M1:aagr;M2:aagr;D1:aagr;F1:aagr;F2:aagr;M1:item row;M2:item row;D1:item row;F1:item row;F2:item row;M1:bpost;M2:bpost;D1:bpost;F1:bpost;F2:bpost;base:post data item;M1:apost;M2:apost;D1:apost;F1:apost;F2:apost;base:post;M1:post;M2:post;D1:post;F1:post;F2:post;');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeApps_M2D1F2_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV10 M2D1F2");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('labels', 'BaseLabel,M1Label,M2Label,D1Label,F1Label,F2Label,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Rp10')]
    procedure ThreeApps_M2D1F2_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV10 M2D1F2");
        Observer.Expect('log', 'base:rp open;M1:rp open;M2:rp open;D1:rp open;F1:rp open;F2:rp open;base:rp close;M1:rp close;M2:rp close;D1:rp close;F1:rp close;F2:rp close;');
        Observer.Expect('options', '<Field name="BaseOptionValue">false</Field><Field name="M1FieldValue">false</Field><Field name="M2FieldValue">false</Field><Field name="D1FieldValue">false</Field><Field name="F1FieldValue">false</Field><Field name="F2FieldValue">false</Field>');
        Observer.Verify();
    end;

    // Four independent apps, three hold several
    [Test]
    procedure FourApps_M2B3D1F2_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV11 M2B3D1F2");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('dataset', ' Head[HeadNo,M1Col,M2Col,B1Col,B2Col,B3Col,D1Col,F1Col,F2Col, M1Item[M1ItemNo,] M2Item[M2ItemNo,] B1Item[B1ItemNo,] B2Item[B2ItemNo,] B3Item[B3ItemNo,] D1Item[D1ItemNo,] F1Item[F1ItemNo,] F2Item[F2ItemNo,]]');
        Observer.Expect('log', 'base:pre;M1:pre;M2:pre;B1:pre;B2:pre;B3:pre;D1:pre;F1:pre;F2:pre;M1:bpre;M2:bpre;B1:bpre;B2:bpre;B3:bpre;D1:bpre;F1:bpre;F2:bpre;base:pre data item;M1:apre;M2:apre;B1:apre;B2:apre;B3:apre;D1:apre;F1:apre;F2:apre;M1:bagr;M2:bagr;B1:bagr;B2:bagr;B3:bagr;D1:bagr;F1:bagr;F2:bagr;base:row;M1:aagr;M2:aagr;B1:aagr;B2:aagr;B3:aagr;D1:aagr;F1:aagr;F2:aagr;M1:item row;M2:item row;B1:item row;B2:item row;B3:item row;D1:item row;F1:item row;F2:item row;M1:bpost;M2:bpost;B1:bpost;B2:bpost;B3:bpost;D1:bpost;F1:bpost;F2:bpost;base:post data item;M1:apost;M2:apost;B1:apost;B2:apost;B3:apost;D1:apost;F1:apost;F2:apost;base:post;M1:post;M2:post;B1:post;B2:post;B3:post;D1:post;F1:post;F2:post;');
        Observer.Verify();
    end;

    [Test]
    procedure FourApps_M2B3D1F2_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV11 M2B3D1F2");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('labels', 'BaseLabel,M1Label,M2Label,B1Label,B2Label,B3Label,D1Label,F1Label,F2Label,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Rp11')]
    procedure FourApps_M2B3D1F2_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV11 M2B3D1F2");
        Observer.Expect('log', 'base:rp open;M1:rp open;M2:rp open;B1:rp open;B2:rp open;B3:rp open;D1:rp open;F1:rp open;F2:rp open;base:rp close;M1:rp close;M2:rp close;B1:rp close;B2:rp close;B3:rp close;D1:rp close;F1:rp close;F2:rp close;');
        Observer.Expect('options', '<Field name="BaseOptionValue">false</Field><Field name="M1FieldValue">false</Field><Field name="M2FieldValue">false</Field><Field name="B1FieldValue">false</Field><Field name="B2FieldValue">false</Field><Field name="B3FieldValue">false</Field><Field name="D1FieldValue">false</Field><Field name="F1FieldValue">false</Field><Field name="F2FieldValue">false</Field>');
        Observer.Verify();
    end;

    // Dependency path: B depends on A, A holds 2 (A also holds the report)
    [Test]
    procedure DependencyPath_A2B1_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV12 A2B1");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('dataset', ' Head[HeadNo,A1Col,A2Col,B1Col, A1Item[A1ItemNo,] A2Item[A2ItemNo,] B1Item[B1ItemNo,]]');
        Observer.Expect('log', 'base:pre;A1:pre;A2:pre;B1:pre;A1:bpre;A2:bpre;B1:bpre;base:pre data item;A1:apre;A2:apre;B1:apre;A1:bagr;A2:bagr;B1:bagr;base:row;A1:aagr;A2:aagr;B1:aagr;A1:item row;A2:item row;B1:item row;A1:bpost;A2:bpost;B1:bpost;base:post data item;A1:apost;A2:apost;B1:apost;base:post;A1:post;A2:post;B1:post;');
        Observer.Verify();
    end;

    [Test]
    procedure DependencyPath_A2B1_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV12 A2B1");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('labels', 'BaseLabel,A1Label,A2Label,B1Label,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Rp12')]
    procedure DependencyPath_A2B1_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV12 A2B1");
        Observer.Expect('log', 'base:rp open;A1:rp open;A2:rp open;B1:rp open;base:rp close;A1:rp close;A2:rp close;B1:rp close;');
        Observer.Expect('options', '<Field name="BaseOptionValue">false</Field><Field name="A1FieldValue">false</Field><Field name="A2FieldValue">false</Field><Field name="B1FieldValue">false</Field>');
        Observer.Verify();
    end;

    // A holds the report and 2 extensions; B (2) and D (1) depend on A, not on each other
    [Test]
    procedure DependencyPath_A2B2D1_DatasetAndTriggers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatasetAndTriggers(Observer, Report::"RPT SV13 A2B2D1");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('dataset', ' Head[HeadNo,A1Col,A2Col,B1Col,B2Col,D1Col, A1Item[A1ItemNo,] A2Item[A2ItemNo,] B1Item[B1ItemNo,] B2Item[B2ItemNo,] D1Item[D1ItemNo,]]');
        Observer.Expect('log', 'base:pre;A1:pre;A2:pre;B1:pre;B2:pre;D1:pre;A1:bpre;A2:bpre;B1:bpre;B2:bpre;D1:bpre;base:pre data item;A1:apre;A2:apre;B1:apre;B2:apre;D1:apre;A1:bagr;A2:bagr;B1:bagr;B2:bagr;D1:bagr;base:row;A1:aagr;A2:aagr;B1:aagr;B2:aagr;D1:aagr;A1:item row;A2:item row;B1:item row;B2:item row;D1:item row;A1:bpost;A2:bpost;B1:bpost;B2:bpost;D1:bpost;base:post data item;A1:apost;A2:apost;B1:apost;B2:apost;D1:apost;base:post;A1:post;A2:post;B1:post;B2:post;D1:post;');
        Observer.Verify();
    end;

    [Test]
    procedure DependencyPath_A2B2D1_Labels()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Labels(Observer, Report::"RPT SV13 A2B2D1");
        Observer.Expect('saved', 'Yes');
        Observer.Expect('labels', 'BaseLabel,A1Label,A2Label,B1Label,B2Label,D1Label,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Rp13')]
    procedure DependencyPath_A2B2D1_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RequestPage(Observer, Report::"RPT SV13 A2B2D1");
        Observer.Expect('log', 'base:rp open;A1:rp open;A2:rp open;B1:rp open;B2:rp open;D1:rp open;base:rp close;A1:rp close;A2:rp close;B1:rp close;B2:rp close;D1:rp close;');
        Observer.Expect('options', '<Field name="BaseOptionValue">false</Field><Field name="A1FieldValue">false</Field><Field name="A2FieldValue">false</Field><Field name="B1FieldValue">false</Field><Field name="B2FieldValue">false</Field><Field name="D1FieldValue">false</Field>');
        Observer.Verify();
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
