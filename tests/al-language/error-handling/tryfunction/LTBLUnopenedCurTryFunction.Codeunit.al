// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-class
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 81850, pages 81851-81853 (UnopenedFixtures.al)
// Probe: corpus issue 673 item 1 (al-runtime-rs #292). Every literal asserted below is what BC 27.5, 28.5 and 29.0 produced in the corpus CI.
// Facts: CurrPage methods (Update(false/true), SaveRecord, Activate, Caption, Editable, SetSelectionFilter, Rec) run by a procedure of a Page variable that was never opened: ListPart with a temporary Integer source, List and Card with a table; called directly and through a TryFunction; with SetRecord/SetTableView before; RunModal of the same variable afterwards.
// BC versions: 27+

codeunit 56403 "LT BL Unopened Cur TryFunction"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        HandlerSeen: Text;

    local procedure Seed()
    var
        Row: Record "ALT Shape 01";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Name := 'one';
        Row.Insert();
        Row.Id := 2;
        Row.Name := 'two';
        Row.Insert();
    end;

    local procedure RunPart(var Observer: Codeunit "Probe Observer"; Op: Text)
    var
        P: Page "LT BL Unopened Part";
        Log: Text;
    begin
        ClearLastError();
        if TryPart(P, Op, Log) then
            Observer.Observe(Op, 'ok ' + Log)
        else
            Observer.Observe(Op, 'error [' + GetLastErrorText() + '] [' + GetLastErrorCode() + '] ' + Log);
    end;

    [TryFunction]
    local procedure TryPart(var P: Page "LT BL Unopened Part"; Op: Text; var Log: Text)
    begin
        Log := P.Act(Op);
    end;

    [Test]
    procedure Never_Opened_Part_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        RunPart(Observer, 'update-false');
        RunPart(Observer, 'update-true');
        RunPart(Observer, 'saverecord');
        RunPart(Observer, 'activate');
        RunPart(Observer, 'activate-true');
        RunPart(Observer, 'caption-get');
        RunPart(Observer, 'caption-set');
        RunPart(Observer, 'editable-get');
        RunPart(Observer, 'editable-set');
        RunPart(Observer, 'selection');
        RunPart(Observer, 'rec');
        Observer.Expect('update-false', 'ok start end');
        Observer.Expect('update-true', 'ok start end');
        Observer.Expect('saverecord', 'ok start end');
        Observer.Expect('activate', 'ok start end');
        Observer.Expect('activate-true', 'ok start end');
        Observer.Expect('caption-get', 'ok start [LT BL Unopened Part] end');
        Observer.Expect('caption-set', 'ok start [LT BL Set Caption] end');
        Observer.Expect('editable-get', 'ok start Yes end');
        Observer.Expect('editable-set', 'ok start No end');
        Observer.Expect('selection', 'ok start [Number: 0] 1 end');
        Observer.Expect('rec', 'ok start [0] [] end');
        Observer.Verify();
    end;

    local procedure RunList(var Observer: Codeunit "Probe Observer"; Op: Text)
    var
        P: Page "LT BL Unopened List";
        Log: Text;
    begin
        ClearLastError();
        if TryList(P, Op, Log) then
            Observer.Observe(Op, 'ok ' + Log)
        else
            Observer.Observe(Op, 'error [' + GetLastErrorText() + '] [' + GetLastErrorCode() + '] ' + Log);
    end;

    [TryFunction]
    local procedure TryList(var P: Page "LT BL Unopened List"; Op: Text; var Log: Text)
    begin
        Log := P.Act(Op);
    end;

    [Test]
    procedure Never_Opened_List_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        RunList(Observer, 'update-false');
        RunList(Observer, 'update-true');
        RunList(Observer, 'saverecord');
        RunList(Observer, 'activate');
        RunList(Observer, 'activate-true');
        RunList(Observer, 'caption-get');
        RunList(Observer, 'caption-set');
        RunList(Observer, 'editable-get');
        RunList(Observer, 'editable-set');
        RunList(Observer, 'selection');
        RunList(Observer, 'rec');
        Observer.Expect('update-false', 'ok start end');
        Observer.Expect('update-true', 'ok start end');
        Observer.Expect('saverecord', 'ok start end');
        Observer.Expect('activate', 'ok start end');
        Observer.Expect('activate-true', 'ok start end');
        Observer.Expect('caption-get', 'ok start [LT BL Unopened List] end');
        Observer.Expect('caption-set', 'ok start [LT BL Set Caption] end');
        Observer.Expect('editable-get', 'ok start Yes end');
        Observer.Expect('editable-set', 'ok start No end');
        Observer.Expect('selection', 'ok start [Id: 0] 0 end');
        Observer.Expect('rec', 'ok start [0] [] end');
        Observer.Verify();
    end;

    local procedure RunCard(var Observer: Codeunit "Probe Observer"; Op: Text)
    var
        P: Page "LT BL Unopened Card";
        Log: Text;
    begin
        ClearLastError();
        if TryCard(P, Op, Log) then
            Observer.Observe(Op, 'ok ' + Log)
        else
            Observer.Observe(Op, 'error [' + GetLastErrorText() + '] [' + GetLastErrorCode() + '] ' + Log);
    end;

    [TryFunction]
    local procedure TryCard(var P: Page "LT BL Unopened Card"; Op: Text; var Log: Text)
    begin
        Log := P.Act(Op);
    end;

    [Test]
    procedure Never_Opened_Card_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        RunCard(Observer, 'update-false');
        RunCard(Observer, 'update-true');
        RunCard(Observer, 'saverecord');
        RunCard(Observer, 'activate');
        RunCard(Observer, 'activate-true');
        RunCard(Observer, 'caption-get');
        RunCard(Observer, 'caption-set');
        RunCard(Observer, 'editable-get');
        RunCard(Observer, 'editable-set');
        RunCard(Observer, 'selection');
        RunCard(Observer, 'rec');
        Observer.Expect('update-false', 'ok start end');
        Observer.Expect('update-true', 'ok start end');
        Observer.Expect('saverecord', 'ok start end');
        Observer.Expect('activate', 'ok start end');
        Observer.Expect('activate-true', 'ok start end');
        Observer.Expect('caption-get', 'ok start [LT BL Unopened Card] end');
        Observer.Expect('caption-set', 'ok start [LT BL Set Caption] end');
        Observer.Expect('editable-get', 'ok start Yes end');
        Observer.Expect('editable-set', 'ok start No end');
        Observer.Expect('selection', 'ok start [Id: 0] 0 end');
        Observer.Expect('rec', 'ok start [0] [] end');
        Observer.Verify();
    end;
}
