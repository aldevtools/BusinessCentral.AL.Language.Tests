// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sublink-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT PartReads Host / Parts / Log (PartReadsFixtures.al)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: AGR/OnOpenPage reads of each of six distinct parts (plain, linked, SubPageView, same-field view and link, hidden, view-filtered) in OpenView/OpenEdit/OpenNew, after host Next/Last/Previous/First, rows each part shows
// BC versions: 29 (27 and 28 by CI)

codeunit 56453 "LT PartReads Open General"
{
    Subtype = Test;
    TestPermissions = Disabled;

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

    // ---- Writer SH, al-runner issue 5959: a FactBox part that serves its rows from OnFindRecord/OnNextRecord over a temporary buffer (the
    // shape of page 9126 "Lot Numbers by Bin FactBox" on page 7351 "Movement Worksheet"), linked to the current line of a Worksheet host.
    // What the part shows and which Which/Steps it gets when the host moves back (First, Previous) and forward (Next, Last). The log
    // entries are FR.Find(<Which>|<link filter>), FR.Next(<Steps>), FR.AGR(<code>), Host.AGR(<head>/<line>).

    local procedure ShFrStep(var Observer: Codeunit "Probe Observer"; var Ws: TestPage "LT SH FR Host"; Tag: Text)
    var
        Log: Codeunit "LT PartReads Log";
    begin
        Observer.Observe(Tag + ' host', Ws.HeadCtl.Value() + '/' + Ws.LineNoCtl.Value());
        Observer.Observe(Tag + ' part', Ws.GroupPart.DescrCtl.Value());
        Observer.Observe(Tag + ' part log', Log.DumpOf('FR'));
        Log.Reset();
    end;

    [Test]
    procedure SH_FindRecordPart_HostFirstAfterGoToKey()
    var
        Observer: Codeunit "Probe Observer";
        Ws: TestPage "LT SH FR Host";
    begin
        Seed();
        Ws.OpenEdit();
        ShFrStep(Observer, Ws, 'open');
        Ws.GoToKey('H2', 10000);
        ShFrStep(Observer, Ws, 'gotokey H2/10000');
        Ws.First();
        ShFrStep(Observer, Ws, 'first');
        Ws.Close();
        Observer.Expect('open host', 'H1/10000');
        Observer.Expect('open part', 'Filled for H1');
        Observer.Expect('open part log', 'Find(=><|);AGR(H1);Next(1);Next(-1)');
        Observer.Expect('gotokey H2/10000 host', 'H2/10000');
        Observer.Expect('gotokey H2/10000 part', 'Filled for H2');
        Observer.Expect('gotokey H2/10000 part log', 'Find(=><|);AGR(H2);Next(1);Next(-1)');
        Observer.Expect('first host', 'H1/10000');
        Observer.Expect('first part', 'Filled for H1');
        Observer.Expect('first part log', 'Find(=><|);AGR(H1);Next(1);Next(-1)');
        Observer.Verify();
    end;

    [Test]
    procedure SH_FindRecordPart_HostNextLastPrevious()
    var
        Observer: Codeunit "Probe Observer";
        Ws: TestPage "LT SH FR Host";
    begin
        Seed();
        Ws.OpenEdit();
        ShFrStep(Observer, Ws, 'open');
        Ws.Next();
        Ws.Next();
        Ws.Next();
        ShFrStep(Observer, Ws, 'next x3');
        Ws.Last();
        ShFrStep(Observer, Ws, 'last');
        Ws.Previous();
        ShFrStep(Observer, Ws, 'previous');
        Ws.Close();
        Observer.Expect('open host', 'H1/10000');
        Observer.Expect('open part', 'Filled for H1');
        Observer.Expect('open part log', 'Find(=><|);AGR(H1);Next(1);Next(-1)');
        Observer.Expect('next x3 host', 'H2/10000');
        Observer.Expect('next x3 part', 'Filled for H2');
        Observer.Expect('next x3 part log', 'Find(=><|);AGR(H2);Next(1);Next(-1)');
        Observer.Expect('last host', 'H3/10000');
        Observer.Expect('last part', 'Filled for H3');
        Observer.Expect('last part log', 'Find(=><|);AGR(H3);Next(1);Next(-1)');
        Observer.Expect('previous host', 'H2/20000');
        Observer.Expect('previous part', 'Filled for H2');
        Observer.Expect('previous part log', 'Find(=><|);AGR(H2);Next(1);Next(-1)');
        Observer.Verify();
    end;
}
