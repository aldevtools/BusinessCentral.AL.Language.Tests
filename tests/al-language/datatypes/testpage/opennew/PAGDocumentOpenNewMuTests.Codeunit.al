// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// Fixtures used: local behavior-defining objects
// BC versions: 27.5+

codeunit 51762 "PAG DocumentOpenNewMu Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TestPage_OpenNew_VariableControlCanModifyDocument()
    var
        Row: Record "Document Repro Row 51760";
        Document: TestPage "Document Repro Page 51761";
    begin
        Initialize();

        Document.OpenNew();
        if Document.Id.Value = '-1' then
            Error('Unexpected initial key.');
        Document.Scan.Value('SCANNED');
        Row.Get(10);
        if Row.Payload <> 'SCANNED' then
            Error('Expected stored payload SCANNED. Got %1.', Row.Payload);
        Document.Close();
    end;

    [Test]
    procedure OpenNewDocumentWithLinkedListAndCardPartsInsertsBeforeScan()
    var
        Row: Record "Document Repro Row 51760";
        Document: TestPage "Document Repro With Part 51763";
    begin
        Initialize();

        Document.OpenNew();
        if Document.Id.Value = '-1' then
            Error('Unexpected initial key.');
        Document.Scan.Value('SCANNED');
        Row.Get(10);
        if Row.Payload <> 'SCANNED' then
            Error('Expected stored payload SCANNED. Got %1.', Row.Payload);
        Document.Close();
    end;

    local procedure InitializeFixture()
    var
        Row: Record "Document Repro Row 51760";
    begin
        Row.DeleteAll();
    end;

    local procedure Initialize()
    var
        ProbeTable1: Record "Document Repro Row 51760";
        ProbeTable2: Record "Document Repro Line 51764";
    begin
        ProbeTable2.DeleteAll();
        ProbeTable1.DeleteAll();
        InitializeFixture();
    end;

    local procedure Seed()
    var
        Head: Record "ALT Shape 08";
        Line: Record "LT PartReads Line";
        Log: Codeunit "LT PartReads Log";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Log.SetShowHidden(false);
        Log.Reset();
        Head."Code" := 'H1';
        Head.Insert();
        Head."Code" := 'H2';
        Head.Insert();
        Head."Code" := 'H3';
        Head.Insert();
        AddLine('H1', 10000);
        AddLine('H1', 20000);
        AddLine('H1', 30000);
        AddLine('H2', 10000);
        AddLine('H2', 20000);
        AddLine('H3', 10000);
    end;

    local procedure AddLine(HeadCode: Code[20]; LineNo: Integer)
    var
        Line: Record "LT PartReads Line";
    begin
        Line."Head Code" := HeadCode;
        Line."Line No." := LineNo;
        Line.Descr := HeadCode + ' line ' + Format(LineNo);
        Line.Insert();
    end;

    local procedure ObserveLong(var Observer: Codeunit "Probe Observer"; Name: Text; Value: Text)
    var
        Part: Integer;
    begin
        if StrLen(Value) <= 800 then begin
            Observer.Observe(Name, Value);
            exit;
        end;
        while Value <> '' do begin
            Part += 1;
            Observer.Observe(Name + '-' + Format(Part), CopyStr(Value, 1, 800));
            Value := CopyStr(Value, 801);
        end;
    end;

    local procedure ObserveParts(var Observer: Codeunit "Probe Observer"; Tag: Text)
    var
        Log: Codeunit "LT PartReads Log";
    begin
        ObserveLong(Observer, Tag + '-host', Log.DumpHost());
        ObserveLong(Observer, Tag + '-Plain', Log.DumpOf('Plain'));
        Observer.Observe(Tag + '-Plain-count', Format(Log.CountOf('Plain')));
        ObserveLong(Observer, Tag + '-Linked', Log.DumpOf('Linked'));
        Observer.Observe(Tag + '-Linked-count', Format(Log.CountOf('Linked')));
        ObserveLong(Observer, Tag + '-View', Log.DumpOf('View'));
        Observer.Observe(Tag + '-View-count', Format(Log.CountOf('View')));
        ObserveLong(Observer, Tag + '-Same', Log.DumpOf('Same'));
        Observer.Observe(Tag + '-Same-count', Format(Log.CountOf('Same')));
        ObserveLong(Observer, Tag + '-Hidden', Log.DumpOf('Hidden'));
        Observer.Observe(Tag + '-Hidden-count', Format(Log.CountOf('Hidden')));
        ObserveLong(Observer, Tag + '-Filtered', Log.DumpOf('Filtered'));
        Observer.Observe(Tag + '-Filtered-count', Format(Log.CountOf('Filtered')));
        Observer.Observe(Tag + '-total', Format(Log.Count()));
    end;

    [Test]
    procedure OpenNew_SixParts_ReadsPerPartLogged()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT PartReads Log";
        Doc: TestPage "LT PartReads Host";
    begin
        Seed();
        Log.Reset();
        Doc.OpenNew();
        ObserveParts(Observer, 'open');
        Doc.Close();
        Observer.Expect('open-host', '');
        Observer.Expect('open-Plain', 'OnOpenPage(|);AGR(H1/10000);AGR(H1/20000);AGR(H1/30000);AGR(H2/10000);AGR(H2/20000);AGR(H3/10000);AGR(H1/10000)');
        Observer.Expect('open-Plain-count', '8');
        Observer.Expect('open-Linked', 'OnOpenPage(|)');
        Observer.Expect('open-Linked-count', '1');
        Observer.Expect('open-View', 'OnOpenPage(|);AGR(H1/20000);AGR(H2/20000);AGR(H1/20000)');
        Observer.Expect('open-View-count', '4');
        Observer.Expect('open-Same', 'OnOpenPage(|)');
        Observer.Expect('open-Same-count', '1');
        Observer.Expect('open-Hidden', 'OnOpenPage(|)');
        Observer.Expect('open-Hidden-count', '1');
        Observer.Expect('open-Filtered', 'OnOpenPage(|)');
        Observer.Expect('open-Filtered-count', '1');
        Observer.Expect('open-total', '16');
        Observer.Verify();
    end;

    local procedure Start()
    var
        Row: Record "LT XRM Three";
        Driver: Record "LT XRM Three Driver";
    begin
        Row.DeleteAll();
        Driver.DeleteAll();
        Log.Reset();
    end;

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    local procedure ObserveStored(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "LT XRM Three";
        Rows: Text;
    begin
        if Row.FindSet() then
            repeat
                Rows += Log.Fmt(Format(Row."Entry No."), Format(Row.Serial), Row.Name) + ';';
            until Row.Next() = 0;
        Observer.Observe('stored', Rows);
    end;

    [Test]
    procedure Insert_ThreeExt_TestPageOpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XRM Three Card";
    begin
        Start();
        Card.OpenNew();
        Card."Entry No.".SetValue(5);
        Card.Serial.SetValue(42);
        Card.Name.SetValue('P');
        Card.Close();
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=5/0/ x=0/0/ lp=0/0/ rp=0/0/');
        Observer.Expect('l2', 'E2.BI r=5/0/ x=0/0/ lp=0/0/ rp=0/0/');
        Observer.Expect('l3', 'E3.BI r=5/0/ x=0/0/ lp=0/0/ rp=0/0/');
        Observer.Expect('l4', 'T.I r=5/0/ x=0/0/ rp=0/0/');
        Observer.Expect('l5', 'E1.I r=5/0/ x=0/0/ lp=0/0/ rp=0/0/');
        Observer.Expect('l6', 'E2.I r=5/0/ x=0/0/ lp=0/0/ rp=0/0/');
        Observer.Expect('l7', 'E3.I r=5/0/ x=0/0/ lp=0/0/ rp=0/0/');
        Observer.Expect('l8', 'E1.AI r=5/0/ x=0/0/ lp=0/0/ rp=0/0/');
        Observer.Expect('l9', 'E2.AI r=5/0/ x=0/0/ lp=0/0/ rp=0/0/');
        Observer.Expect('l10', 'E3.AI r=5/0/ x=0/0/ lp=0/0/ rp=0/0/');
        Observer.Expect('stored', '5/42/P;');
        Observer.Verify();
    end;

    var
        Log: Codeunit "LT XRM Three Log";
}
