// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "XA XSM Log" (54104) and "XA XSM Mode" (54106) of XApp A; table extensions of Location in XApp B, C and
//   D, and the two of this app: "LT XSM Location Ext" (54213, XRecMsTablesObjects.al) and "LT XPR Location Ext" (54236,
//   XRecPageChainReadObjects.al), which logs only in mode 'two' of "LT XPR Log" and only for rows with code XTW*
// Probe (al-runner issue 12169): what xRec holds in the insert and delete triggers when TWO table extensions of one app (with an
//   extension of other apps next to them) declare triggers on the same Microsoft table, Location.
//   Each log line reads: trigger tag, r= (Rec: Code|Name|whether "Name 2" is empty), x= (the same for xRec).
// BC behavior (the lines below: BC 28.5, this file in a standalone app with XApp A to D; the two extensions of one app next to a dependency
//   app: the same on BC 27.5, 28.5 and 29.0 in a standalone app of its own):
//   - The second extension of one app changes nothing: each extension runs once per trigger, after the extensions of the dependency
//     apps, the two of this app in the order of their object ids, and each reads the same xRec.
//   - Insert(true) and Delete(true): xRec holds what Rec holds. A new card: the insert triggers run when Code is entered, with an
//     empty xRec.
// Not measured: Modify and Rename triggers ("LT XPR Location Ext" has none), three or more extensions of one app, two in a dependency
//   app, other tables.

codeunit 90840 "LT XTW Tests"
{
    Subtype = Test;

    var
        XsmLog: Codeunit "XA XSM Log";

    local procedure Start()
    var
        Loc: Record Location;
        XsmMode: Codeunit "XA XSM Mode";
        XprLog: Codeunit "LT XPR Log";
    begin
        XsmMode.SetMode('');
        XprLog.Reset();
        Loc.SetFilter(Code, 'XTW*');
        Loc.DeleteAll(false);
        XprLog.SetMode('two');
        XsmLog.Reset();
    end;

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        XprLog: Codeunit "LT XPR Log";
        i: Integer;
    begin
        XprLog.Reset();
        Observer.Observe('lines', Format(XsmLog.Count()));
        for i := 1 to XsmLog.Count() do
            Observer.Observe('l' + Format(i), XsmLog.Line(i));
    end;

    [Test]
    procedure TwoExtensions_CardNew()
    var
        Card: TestPage "Location Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Card.OpenNew();
        Card.Code.SetValue('XTW1');
        Card.Name.SetValue('CALLER');
        Card.Close();
        ObserveLog(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('l1', 'B.LO.BI r=XTW1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XTW1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XTW1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'M2.LO.BI r=XTW1||Yes x=||Yes');
        Observer.Expect('l5', 'B.LO.I r=XTW1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'M.LO.I r=XTW1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'M2.LO.I r=XTW1||Yes x=||Yes');
        Observer.Expect('l8', 'B.LO.AI r=XTW1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'C.LO.AI r=XTW1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l10', 'M.LO.AI r=XTW1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l11', 'M2.LO.AI r=XTW1||Yes x=||Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TwoExtensions_Insert_True()
    var
        Loc: Record Location;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Loc.Init();
        Loc.Code := 'XTW2';
        Loc.Name := 'CALLER';
        Loc.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('l1', 'B.LO.BI r=XTW2|CALLER|Yes x=XTW2|CALLER|Yes f=Yes rp=XTW2|CALLER|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XTW2|CALLER|Yes x=XTW2|CALLER|Yes f=Yes rp=XTW2|CALLER|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XTW2|CALLER|Yes x=XTW2|CALLER|Yes f=Yes rp=XTW2|CALLER|Yes');
        Observer.Expect('l4', 'M2.LO.BI r=XTW2|CALLER|Yes x=XTW2|CALLER|Yes');
        Observer.Expect('l5', 'B.LO.I r=XTW2|CALLER|Yes x=XTW2|CALLER|Yes f=Yes rp=XTW2|CALLER|Yes');
        Observer.Expect('l6', 'M.LO.I r=XTW2|CALLER|Yes x=XTW2|CALLER|Yes f=Yes rp=XTW2|CALLER|Yes');
        Observer.Expect('l7', 'M2.LO.I r=XTW2|CALLER|Yes x=XTW2|CALLER|Yes');
        Observer.Expect('l8', 'B.LO.AI r=XTW2|CALLER|Yes x=XTW2|CALLER|Yes f=Yes rp=XTW2|CALLER|Yes');
        Observer.Expect('l9', 'C.LO.AI r=XTW2|CALLER|Yes x=XTW2|CALLER|Yes f=Yes rp=XTW2|CALLER|Yes');
        Observer.Expect('l10', 'M.LO.AI r=XTW2|CALLER|Yes x=XTW2|CALLER|Yes f=Yes rp=XTW2|CALLER|Yes');
        Observer.Expect('l11', 'M2.LO.AI r=XTW2|CALLER|Yes x=XTW2|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TwoExtensions_Delete_True()
    var
        Loc: Record Location;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Loc.Init();
        Loc.Code := 'XTW3';
        Loc.Name := 'CALLER';
        Loc.Insert(false);
        Clear(Loc);
        Loc.Get('XTW3');
        XsmLog.Reset();
        Loc.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.LO.BD r=XTW3|CALLER|Yes x=XTW3|CALLER|Yes f=Yes rp=XTW3|CALLER|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XTW3|CALLER|Yes x=XTW3|CALLER|Yes f=Yes rp=XTW3|CALLER|Yes');
        Observer.Expect('l3', 'M2.LO.BD r=XTW3|CALLER|Yes x=XTW3|CALLER|Yes');
        Observer.Expect('l4', 'B.LO.D r=XTW3|CALLER|Yes x=XTW3|CALLER|Yes f=Yes rp=XTW3|CALLER|Yes');
        Observer.Expect('l5', 'M.LO.D r=XTW3|CALLER|Yes x=XTW3|CALLER|Yes f=Yes rp=XTW3|CALLER|Yes');
        Observer.Expect('l6', 'M2.LO.D r=XTW3|CALLER|Yes x=XTW3|CALLER|Yes');
        Observer.Expect('l7', 'B.LO.AD r=XTW3|CALLER|Yes x=XTW3|CALLER|Yes f=Yes rp=XTW3|CALLER|Yes');
        Observer.Expect('l8', 'C.LO.AD r=XTW3|CALLER|Yes x=XTW3|CALLER|Yes f=Yes rp=XTW3|CALLER|Yes');
        Observer.Expect('l9', 'M.LO.AD r=XTW3|CALLER|Yes x=XTW3|CALLER|Yes f=Yes rp=XTW3|CALLER|Yes');
        Observer.Expect('l10', 'M2.LO.AD r=XTW3|CALLER|Yes x=XTW3|CALLER|Yes');
        Observer.Verify();
    end;
}
