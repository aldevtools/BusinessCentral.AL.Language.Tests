// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "XA XSM Log" (54104) and "XA XSM Mode" (54106) of XApp A; table extensions of Location in XApp B, C and
//   D, and the two of this app: "LT XSM Location Ext" (54213, XRecMsTablesObjects.al) and "LT XPR Location Ext" (54236,
//   XRecPageChainReadObjects.al), which logs only in mode 'two' of "LT XPR Log" and only for rows with code XTW*
// Probe (al-runner issue 12169): what xRec holds in the insert and delete triggers when TWO table extensions of one app (with an
//   extension of other apps next to them) declare triggers on the same Microsoft table, Location.
//   Each log line reads: trigger tag, r= (Rec: Code|Name|whether "Name 2" is empty), x= (the same for xRec).
// Not measured: Modify and Rename triggers ("LT XPR Location Ext" has none), three or more extensions of one app, two in a dependency
//   app, other tables.

codeunit 89100 "LT XTW Tests"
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
        Observer.Verify();
    end;
}
