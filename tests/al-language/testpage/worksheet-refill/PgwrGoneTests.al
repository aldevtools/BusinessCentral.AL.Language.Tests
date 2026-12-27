// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sourcetabletemporary-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects 94480 - 94495
// local object: the page's triggers and properties are what the tests check
// BC versions: 27.5, 28.5, 29.0
// Observe round: no value is asserted yet.

codeunit 94492 "PGWR Gone AGR Tests"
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
    procedure G_Act_Edit_AGR_H2_S1_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Act_Edit_AGR_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Act_Edit_AGR_H2_S1_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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

    [Test]
    procedure G_Act_Edit_AGR_H2_S1_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Act_Edit_AGR_H2_S2_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H2_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H2_S2_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H2_S2_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H3_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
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
    procedure G_Act_Edit_AGR_H3_S1_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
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
    procedure G_Act_Edit_AGR_H3_S1_ShownGone_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(30);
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
    procedure G_Act_Edit_AGR_H3_S1_OthersGone_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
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
    procedure G_Act_Edit_AGR_H3_S1_OneOtherGone_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
        Log.AddKey(30);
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
    procedure G_Act_Edit_AGR_H3_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H3_S2_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H3_S2_ShownGone_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
        Log.AddKey(30);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H3_S2_OthersGone_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H3_S2_OneOtherGone_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(30);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H3_S3_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H3_S3_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H3_S3_ShownGone_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H3_S3_OthersGone_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(30);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H3_S3_OneOtherGone_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(30);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H2_S1_All2_First_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 0);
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
    procedure G_Act_Edit_AGR_H2_S1_All2_First_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 2);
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
    procedure G_Act_View_AGR_H2_S1_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Act_View_AGR_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Act_Edit_AGR_H2_S1_Kept_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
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
    procedure G_Act_Edit_AGR_H2_S2_All2_First_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H2_S2_All2_First_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_View_AGR_H2_S2_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_View_AGR_H2_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H2_S2_Kept_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H2_S1_All2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 0, 1);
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
    procedure G_Act_Edit_AGR_H2_S1_All2_Last_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 2, 1);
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
    procedure G_Act_Edit_AGR_H2_S1_All3_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 0, 1);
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

    [Test]
    procedure G_Act_Edit_AGR_H2_S1_All3_Last_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 2, 1);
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

    [Test]
    procedure G_Act_Edit_AGR_H2_S2_All2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H2_S2_All2_Last_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H2_S2_All3_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H2_S2_All3_Last_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Fld_Edit_AGR_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Fld_Edit_AGR_H2_S1_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Fld_Edit_AGR_H2_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Fld_Edit_AGR_H2_S2_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H2_S1_All3_Get102_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 3, 1);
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

    [Test]
    procedure G_Act_Edit_AGR_H2_S2_All3_Get102_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 3, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H2_S1_All45_Get102_UpdF()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 3, 1);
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
    procedure G_Act_Edit_AGR_H3_S2_ShownGone_First_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 0);
        Log.AddKey(10);
        Log.AddKey(30);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Fld_Edit_AGR_H2_S2_All2_First_NoUpd()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGR_H3_S2_ShownGone_First_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 2);
        Log.AddKey(10);
        Log.AddKey(30);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Fld_Edit_AGR_H2_S2_All2_First_UpdT()
    var
        Ws: TestPage "PGWR Row Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
}

codeunit 94493 "PGWR Gone AGCR Tests"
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
    procedure G_Act_Edit_AGCR_H2_S1_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Act_Edit_AGCR_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Act_Edit_AGCR_H2_S1_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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

    [Test]
    procedure G_Act_Edit_AGCR_H2_S1_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Act_Edit_AGCR_H2_S2_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGCR_H2_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGCR_H2_S2_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGCR_H2_S2_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGCR_H3_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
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
    procedure G_Act_Edit_AGCR_H3_S1_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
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
    procedure G_Act_Edit_AGCR_H3_S1_ShownGone_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(30);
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
    procedure G_Act_Edit_AGCR_H3_S1_OthersGone_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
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
    procedure G_Act_Edit_AGCR_H3_S1_OneOtherGone_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
        Log.AddKey(30);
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
    procedure G_Act_Edit_AGCR_H3_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGCR_H3_S2_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGCR_H3_S2_ShownGone_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
        Log.AddKey(30);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGCR_H3_S2_OthersGone_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGCR_H3_S2_OneOtherGone_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(30);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGCR_H3_S3_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
        Ws.Next();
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
    procedure G_Act_Edit_AGCR_H3_S3_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
        Ws.Next();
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
    procedure G_Act_Edit_AGCR_H3_S3_ShownGone_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
        Ws.Next();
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
    procedure G_Act_Edit_AGCR_H3_S3_OthersGone_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(30);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
        Ws.Next();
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
    procedure G_Act_Edit_AGCR_H3_S3_OneOtherGone_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(30);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
        Ws.Next();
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
    procedure G_Act_Edit_AGCR_H2_S1_All2_First_NoUpd()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 0);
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
    procedure G_Act_Edit_AGCR_H2_S1_All2_First_UpdT()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 2);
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
    procedure G_Act_View_AGCR_H2_S1_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Act_View_AGCR_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Act_Edit_AGCR_H2_S1_Kept_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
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
    procedure G_Act_Edit_AGCR_H2_S2_All2_First_NoUpd()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGCR_H2_S2_All2_First_UpdT()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_View_AGCR_H2_S2_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_View_AGCR_H2_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_AGCR_H2_S2_Kept_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Fld_Edit_AGCR_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Fld_Edit_AGCR_H2_S1_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Fld_Edit_AGCR_H2_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Fld_Edit_AGCR_H2_S2_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Curr Trigger";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
}

codeunit 94494 "PGWR Gone BOTH Tests"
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
    procedure G_Act_Edit_BOTH_H2_S1_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Act_Edit_BOTH_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Act_Edit_BOTH_H2_S1_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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

    [Test]
    procedure G_Act_Edit_BOTH_H2_S1_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Act_Edit_BOTH_H2_S2_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H2_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H2_S2_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H2_S2_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H3_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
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
    procedure G_Act_Edit_BOTH_H3_S1_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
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
    procedure G_Act_Edit_BOTH_H3_S1_ShownGone_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(30);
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
    procedure G_Act_Edit_BOTH_H3_S1_OthersGone_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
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
    procedure G_Act_Edit_BOTH_H3_S1_OneOtherGone_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
        Log.AddKey(30);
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
    procedure G_Act_Edit_BOTH_H3_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H3_S2_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H3_S2_ShownGone_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
        Log.AddKey(30);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H3_S2_OthersGone_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H3_S2_OneOtherGone_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(30);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H3_S3_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H3_S3_All45_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        AddKeys(101, 45);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H3_S3_ShownGone_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H3_S3_OthersGone_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(30);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H3_S3_OneOtherGone_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 1);
        Log.AddKey(20);
        Log.AddKey(30);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H2_S1_All2_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 0);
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
    procedure G_Act_Edit_BOTH_H2_S1_All2_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 2);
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
    procedure G_Act_View_BOTH_H2_S1_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Act_View_BOTH_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Act_Edit_BOTH_H2_S1_Kept_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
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
    procedure G_Act_Edit_BOTH_H2_S2_All2_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H2_S2_All2_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_View_BOTH_H2_S2_All1_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_View_BOTH_H2_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 0) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H2_S2_Kept_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(10);
        Log.AddKey(20);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H2_S1_All2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 0, 1);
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
    procedure G_Act_Edit_BOTH_H2_S1_All2_Last_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 2, 1);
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
    procedure G_Act_Edit_BOTH_H2_S1_All3_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 0, 1);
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

    [Test]
    procedure G_Act_Edit_BOTH_H2_S1_All3_Last_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 2, 1);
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

    [Test]
    procedure G_Act_Edit_BOTH_H2_S2_All2_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H2_S2_All2_Last_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H2_S2_All3_NoFind_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 0, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H2_S2_All3_Last_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 2, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Fld_Edit_BOTH_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Fld_Edit_BOTH_H2_S1_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Fld_Edit_BOTH_H2_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Fld_Edit_BOTH_H2_S2_All3_First_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H2_S1_All3_Get102_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 3, 1);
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

    [Test]
    procedure G_Act_Edit_BOTH_H2_S2_All3_Get102_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 3, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        Log.AddKey(103);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H2_S1_All45_Get102_UpdF()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 3, 1);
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
    procedure G_Act_Edit_BOTH_H3_S2_ShownGone_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 0);
        Log.AddKey(10);
        Log.AddKey(30);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Fld_Edit_BOTH_H2_S2_All2_First_NoUpd()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 0);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_BOTH_H3_S2_ShownGone_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(3, 1, 2);
        Log.AddKey(10);
        Log.AddKey(30);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Fld_Edit_BOTH_H2_S2_All2_First_UpdT()
    var
        Ws: TestPage "PGWR Both Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 2);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
}

codeunit 94495 "PGWR Gone NONE Tests"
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
    procedure G_Act_Edit_NONE_H2_S1_All1_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Act_Edit_NONE_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Act_Edit_NONE_H2_S2_All1_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Act_Edit_NONE_H2_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
    procedure G_Fld_Edit_NONE_H2_S1_All2_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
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
    procedure G_Fld_Edit_NONE_H2_S2_All2_First_UpdF()
    var
        Ws: TestPage "PGWR No Triggers";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Setup(2, 1, 1);
        Log.AddKey(101);
        Log.AddKey(102);
        ClearLastError();
        if not TryOpen(Ws, 1) then begin
            Observer.ObserveError('open');
            Observer.Finish();
            exit;
        end;
        Ws.Next();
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
}
