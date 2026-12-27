// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sourcetabletemporary-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects 93870 - 93885
// local object: the page's triggers and properties are what the tests check
// BC versions: 27.5, 28.5, 29.0
// Observe round: no value is asserted yet.

codeunit 93877 "PGWR Empty AGR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PGWR Log";

    local procedure AddKeys(First: Integer; Count: Integer)
    var
        I: Integer;
    begin
        for I := 0 to Count - 1 do
            Log.AddKey(First + I);
    end;

    [TryFunction]
    local procedure TryOpen(var Ws: TestPage "PGWR Row Trigger"; Mode: Integer)
    begin
        case Mode of
            0:
                Ws.OpenView();
            1:
                Ws.OpenEdit();
            2:
                Ws.OpenNew();
        end;
    end;

    [TryFunction]
    local procedure TrySetZone(var Ws: TestPage "PGWR Row Trigger")
    begin
        Ws.Zone.SetValue('X');
    end;

    [TryFunction]
    local procedure TryFill(var Ws: TestPage "PGWR Row Trigger")
    begin
        Ws.Fill.Invoke();
    end;

    [TryFunction]
    local procedure TryRead(var Ws: TestPage "PGWR Row Trigger"; var Value: Text)
    begin
        Value := Ws.RowKey.Value();
    end;

    [TryFunction]
    local procedure TryMove(var Ws: TestPage "PGWR Row Trigger"; Move: Integer; var Moved: Boolean)
    begin
        if Move = 0 then
            Moved := Ws.Next()
        else
            Moved := Ws.First();
    end;

    local procedure Shown(var Ws: TestPage "PGWR Row Trigger"): Text
    var
        Value: Text;
    begin
        if TryRead(Ws, Value) then
            exit(Value);
        exit('E[' + GetLastErrorText() + ']');
    end;

    local procedure Step(var Ws: TestPage "PGWR Row Trigger"; Move: Integer): Text
    var
        Moved: Boolean;
    begin
        if TryMove(Ws, Move, Moved) then
            exit(Format(Moved) + '|' + Shown(Ws));
        exit('E[' + GetLastErrorText() + ']');
    end;

    local procedure Walk(var Ws: TestPage "PGWR Row Trigger") Rows: Text
    var
        Moved: Boolean;
        Steps: Integer;
    begin
        if not TryMove(Ws, 1, Moved) then
            exit('E[' + GetLastErrorText() + ']');
        while Moved and (Steps < 60) do begin
            Rows += Shown(Ws) + ' ';
            Steps += 1;
            if not TryMove(Ws, 0, Moved) then
                exit(Rows + 'E[' + GetLastErrorText() + ']');
        end;
    end;

    [Test]
    procedure E_Fld_View_AGR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_AGR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_AGR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_New_AGR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_New_AGR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_New_AGR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N2_NoFind_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N2_Last_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N2_Last_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N2_NoFind_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N2_First_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N2_Last_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_AGR_N2_NoFind_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_AGR_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_AGR_N2_Last_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_AGR_N2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_AGR_N2_Last_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_AGR_N2_NoFind_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_AGR_N2_First_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_AGR_N2_Last_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_AGR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_AGR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_AGR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_New_AGR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_New_AGR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_New_AGR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N2_NoFind_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N2_Last_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N2_Last_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N2_NoFind_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N2_First_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N2_Last_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_AGR_N2_NoFind_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_AGR_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_AGR_N2_Last_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_AGR_N2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_AGR_N2_Last_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_AGR_N2_NoFind_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_AGR_N2_First_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_AGR_N2_Last_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_AGR_N3_Get102_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 3, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_AGR_N3_Get102_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 3, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;
}

codeunit 93878 "PGWR Empty AGCR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PGWR Log";

    local procedure AddKeys(First: Integer; Count: Integer)
    var
        I: Integer;
    begin
        for I := 0 to Count - 1 do
            Log.AddKey(First + I);
    end;

    [TryFunction]
    local procedure TryOpen(var Ws: TestPage "PGWR Curr Trigger"; Mode: Integer)
    begin
        case Mode of
            0:
                Ws.OpenView();
            1:
                Ws.OpenEdit();
            2:
                Ws.OpenNew();
        end;
    end;

    [TryFunction]
    local procedure TrySetZone(var Ws: TestPage "PGWR Curr Trigger")
    begin
        Ws.Zone.SetValue('X');
    end;

    [TryFunction]
    local procedure TryFill(var Ws: TestPage "PGWR Curr Trigger")
    begin
        Ws.Fill.Invoke();
    end;

    [TryFunction]
    local procedure TryRead(var Ws: TestPage "PGWR Curr Trigger"; var Value: Text)
    begin
        Value := Ws.RowKey.Value();
    end;

    [TryFunction]
    local procedure TryMove(var Ws: TestPage "PGWR Curr Trigger"; Move: Integer; var Moved: Boolean)
    begin
        if Move = 0 then
            Moved := Ws.Next()
        else
            Moved := Ws.First();
    end;

    local procedure Shown(var Ws: TestPage "PGWR Curr Trigger"): Text
    var
        Value: Text;
    begin
        if TryRead(Ws, Value) then
            exit(Value);
        exit('E[' + GetLastErrorText() + ']');
    end;

    local procedure Step(var Ws: TestPage "PGWR Curr Trigger"; Move: Integer): Text
    var
        Moved: Boolean;
    begin
        if TryMove(Ws, Move, Moved) then
            exit(Format(Moved) + '|' + Shown(Ws));
        exit('E[' + GetLastErrorText() + ']');
    end;

    local procedure Walk(var Ws: TestPage "PGWR Curr Trigger") Rows: Text
    var
        Moved: Boolean;
        Steps: Integer;
    begin
        if not TryMove(Ws, 1, Moved) then
            exit('E[' + GetLastErrorText() + ']');
        while Moved and (Steps < 60) do begin
            Rows += Shown(Ws) + ' ';
            Steps += 1;
            if not TryMove(Ws, 0, Moved) then
                exit(Rows + 'E[' + GetLastErrorText() + ']');
        end;
    end;

    [Test]
    procedure E_Fld_View_AGCR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_AGCR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_AGCR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_AGCR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_AGCR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_AGCR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_New_AGCR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_New_AGCR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_New_AGCR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_AGCR_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_AGCR_N2_First_UpdT()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_AGCR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_AGCR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_AGCR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_AGCR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_AGCR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_AGCR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_New_AGCR_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_New_AGCR_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_New_AGCR_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_AGCR_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_AGCR_N2_First_UpdT()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;
}

codeunit 93879 "PGWR Empty BOTH Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PGWR Log";

    local procedure AddKeys(First: Integer; Count: Integer)
    var
        I: Integer;
    begin
        for I := 0 to Count - 1 do
            Log.AddKey(First + I);
    end;

    [TryFunction]
    local procedure TryOpen(var Ws: TestPage "PGWR Both Triggers"; Mode: Integer)
    begin
        case Mode of
            0:
                Ws.OpenView();
            1:
                Ws.OpenEdit();
            2:
                Ws.OpenNew();
        end;
    end;

    [TryFunction]
    local procedure TrySetZone(var Ws: TestPage "PGWR Both Triggers")
    begin
        Ws.Zone.SetValue('X');
    end;

    [TryFunction]
    local procedure TryFill(var Ws: TestPage "PGWR Both Triggers")
    begin
        Ws.Fill.Invoke();
    end;

    [TryFunction]
    local procedure TryRead(var Ws: TestPage "PGWR Both Triggers"; var Value: Text)
    begin
        Value := Ws.RowKey.Value();
    end;

    [TryFunction]
    local procedure TryMove(var Ws: TestPage "PGWR Both Triggers"; Move: Integer; var Moved: Boolean)
    begin
        if Move = 0 then
            Moved := Ws.Next()
        else
            Moved := Ws.First();
    end;

    local procedure Shown(var Ws: TestPage "PGWR Both Triggers"): Text
    var
        Value: Text;
    begin
        if TryRead(Ws, Value) then
            exit(Value);
        exit('E[' + GetLastErrorText() + ']');
    end;

    local procedure Step(var Ws: TestPage "PGWR Both Triggers"; Move: Integer): Text
    var
        Moved: Boolean;
    begin
        if TryMove(Ws, Move, Moved) then
            exit(Format(Moved) + '|' + Shown(Ws));
        exit('E[' + GetLastErrorText() + ']');
    end;

    local procedure Walk(var Ws: TestPage "PGWR Both Triggers") Rows: Text
    var
        Moved: Boolean;
        Steps: Integer;
    begin
        if not TryMove(Ws, 1, Moved) then
            exit('E[' + GetLastErrorText() + ']');
        while Moved and (Steps < 60) do begin
            Rows += Shown(Ws) + ' ';
            Steps += 1;
            if not TryMove(Ws, 0, Moved) then
                exit(Rows + 'E[' + GetLastErrorText() + ']');
        end;
    end;

    [Test]
    procedure E_Fld_View_BOTH_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_New_BOTH_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_New_BOTH_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_New_BOTH_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N2_NoFind_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N2_Last_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N2_Last_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N2_NoFind_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N2_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N2_Last_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N0_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N2_NoFind_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N2_Last_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N2_Last_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N2_NoFind_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N2_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N2_Last_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_BOTH_N0_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N45_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N45_Last_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 0);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N1_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N45_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N45_Last_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 2);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N1_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_BOTH_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_BOTH_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_BOTH_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_New_BOTH_N1_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_New_BOTH_N2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_New_BOTH_N45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N2_NoFind_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N2_Last_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N2_Last_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N2_NoFind_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N2_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N2_Last_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N0_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_BOTH_N2_NoFind_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_BOTH_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_BOTH_N2_Last_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_BOTH_N2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_BOTH_N2_Last_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_BOTH_N2_NoFind_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 0, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_BOTH_N2_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_BOTH_N2_Last_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_BOTH_N0_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N45_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N45_Last_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 0);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N1_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N45_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N45_Last_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 2, 2);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N1_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_BOTH_N3_Get102_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 3, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_BOTH_N3_Get102_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 3, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;
}

codeunit 93880 "PGWR Empty NONE Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PGWR Log";

    local procedure AddKeys(First: Integer; Count: Integer)
    var
        I: Integer;
    begin
        for I := 0 to Count - 1 do
            Log.AddKey(First + I);
    end;

    [TryFunction]
    local procedure TryOpen(var Ws: TestPage "PGWR No Triggers"; Mode: Integer)
    begin
        case Mode of
            0:
                Ws.OpenView();
            1:
                Ws.OpenEdit();
            2:
                Ws.OpenNew();
        end;
    end;

    [TryFunction]
    local procedure TrySetZone(var Ws: TestPage "PGWR No Triggers")
    begin
        Ws.Zone.SetValue('X');
    end;

    [TryFunction]
    local procedure TryFill(var Ws: TestPage "PGWR No Triggers")
    begin
        Ws.Fill.Invoke();
    end;

    [TryFunction]
    local procedure TryRead(var Ws: TestPage "PGWR No Triggers"; var Value: Text)
    begin
        Value := Ws.RowKey.Value();
    end;

    [TryFunction]
    local procedure TryMove(var Ws: TestPage "PGWR No Triggers"; Move: Integer; var Moved: Boolean)
    begin
        if Move = 0 then
            Moved := Ws.Next()
        else
            Moved := Ws.First();
    end;

    local procedure Shown(var Ws: TestPage "PGWR No Triggers"): Text
    var
        Value: Text;
    begin
        if TryRead(Ws, Value) then
            exit(Value);
        exit('E[' + GetLastErrorText() + ']');
    end;

    local procedure Step(var Ws: TestPage "PGWR No Triggers"; Move: Integer): Text
    var
        Moved: Boolean;
    begin
        if TryMove(Ws, Move, Moved) then
            exit(Format(Moved) + '|' + Shown(Ws));
        exit('E[' + GetLastErrorText() + ']');
    end;

    local procedure Walk(var Ws: TestPage "PGWR No Triggers") Rows: Text
    var
        Moved: Boolean;
        Steps: Integer;
    begin
        if not TryMove(Ws, 1, Moved) then
            exit('E[' + GetLastErrorText() + ']');
        while Moved and (Steps < 60) do begin
            Rows += Shown(Ws) + ' ';
            Steps += 1;
            if not TryMove(Ws, 0, Moved) then
                exit(Rows + 'E[' + GetLastErrorText() + ']');
        end;
    end;

    [Test]
    procedure E_Fld_View_NONE_N1_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_NONE_N2_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_NONE_N45_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_NONE_N1_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_NONE_N2_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_NONE_N45_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_New_NONE_N1_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_New_NONE_N2_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_New_NONE_N45_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_NONE_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_Edit_NONE_N2_First_UpdT()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_NONE_N1_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_NONE_N2_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_NONE_N45_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_NONE_N1_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_NONE_N2_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_NONE_N45_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_New_NONE_N1_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_New_NONE_N2_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_New_NONE_N45_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 2) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_NONE_N2_First_NoUpd()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_NONE_N2_First_UpdT()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;
}

codeunit 93881 "PGWR Empty BARE Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PGWR Log";

    local procedure AddKeys(First: Integer; Count: Integer)
    var
        I: Integer;
    begin
        for I := 0 to Count - 1 do
            Log.AddKey(First + I);
    end;

    [TryFunction]
    local procedure TryOpen(var Ws: TestPage "PGWR No Open Trigger"; Mode: Integer)
    begin
        case Mode of
            0:
                Ws.OpenView();
            1:
                Ws.OpenEdit();
            2:
                Ws.OpenNew();
        end;
    end;

    [TryFunction]
    local procedure TrySetZone(var Ws: TestPage "PGWR No Open Trigger")
    begin
        Ws.Zone.SetValue('X');
    end;

    [TryFunction]
    local procedure TryFill(var Ws: TestPage "PGWR No Open Trigger")
    begin
        Ws.Fill.Invoke();
    end;

    [TryFunction]
    local procedure TryRead(var Ws: TestPage "PGWR No Open Trigger"; var Value: Text)
    begin
        Value := Ws.RowKey.Value();
    end;

    [TryFunction]
    local procedure TryMove(var Ws: TestPage "PGWR No Open Trigger"; Move: Integer; var Moved: Boolean)
    begin
        if Move = 0 then
            Moved := Ws.Next()
        else
            Moved := Ws.First();
    end;

    local procedure Shown(var Ws: TestPage "PGWR No Open Trigger"): Text
    var
        Value: Text;
    begin
        if TryRead(Ws, Value) then
            exit(Value);
        exit('E[' + GetLastErrorText() + ']');
    end;

    local procedure Step(var Ws: TestPage "PGWR No Open Trigger"; Move: Integer): Text
    var
        Moved: Boolean;
    begin
        if TryMove(Ws, Move, Moved) then
            exit(Format(Moved) + '|' + Shown(Ws));
        exit('E[' + GetLastErrorText() + ']');
    end;

    local procedure Walk(var Ws: TestPage "PGWR No Open Trigger") Rows: Text
    var
        Moved: Boolean;
        Steps: Integer;
    begin
        if not TryMove(Ws, 1, Moved) then
            exit('E[' + GetLastErrorText() + ']');
        while Moved and (Steps < 60) do begin
            Rows += Shown(Ws) + ' ';
            Steps += 1;
            if not TryMove(Ws, 0, Moved) then
                exit(Rows + 'E[' + GetLastErrorText() + ']');
        end;
    end;

    [Test]
    procedure E_Fld_Edit_BARE_N2_First_UpdF()
    var
        Ws: TestPage "PGWR No Open Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Fld_View_BARE_N2_First_UpdF()
    var
        Ws: TestPage "PGWR No Open Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TrySetZone(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_Edit_BARE_N2_First_UpdF()
    var
        Ws: TestPage "PGWR No Open Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;

    [Test]
    procedure E_Act_View_BARE_N2_First_UpdF()
    var
        Ws: TestPage "PGWR No Open Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(0, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Observer.Observe('open log', Log.Take());
        if not TryFill(Ws) then
            Observer.ObserveError('drive');
        Observer.Observe('drive log', Log.Take());
        Observer.Observe('shown', Shown(Ws));
        Observer.Observe('next', Step(Ws, 0));
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Finish();
    end;
}
