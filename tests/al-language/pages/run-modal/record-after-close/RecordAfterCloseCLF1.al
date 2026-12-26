// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and codeunits, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: pages with FlowFields, with close triggers, of type Document, ListPlus and without PageType, after an action.
// Nop: an action with an empty trigger ran; Upd: an action calling CurrPage.Update(false); ActOut/ActDel: the action
// itself moves the row out of the filter or deletes it; Nxt: the handler calls Next().
// Test name = <page kind>_<run form>_<state>_<how the handler leaves>.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

codeunit 96446 "RCC LF Tests 1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Data: Codeunit "RCC Data LF";
        State: Text;
        Close: Text;

    local procedure Cell(Form: Text; St: Text; Cl: Text): Text
    var
        Row: Record "RCC Row";
        Got: Record "RCC Row";
        Pg: Page "RCC LF Page";
        A: Action;
        Told: Text;
    begin
        Data.Seed(St);
        State := St;
        Close := Cl;
        Row.Get('A');
        if St = 'None' then
            Row.SetRange(Grp, 'N')
        else
            Row.SetRange(Grp, 'C');
        Told := '-';
        case Form of
            'ST':
                begin
                    Row.Name := 'caller';
                    Page.RunModal(Page::"RCC LF Page", Row);
                    Got := Row;
                end;
            'SR':
                begin
                    Row.Name := 'caller';
                    A := Page.RunModal(Page::"RCC LF Page", Row);
                    Told := Format(A);
                    Got := Row;
                end;
            'L2', 'K2', 'C2':
                begin
                    Pg.SetTableView(Row);
                    Pg.LookupMode(true);
                    Close := 'Cancel';
                    State := 'Row';
                    if Form = 'L2' then
                        State := 'ModOut';
                    if Form = 'K2' then
                        Close := 'OK';
                    A := Pg.RunModal();
                    Data.Seed(St);
                    State := St;
                    Close := Cl;
                    Pg.LookupMode(true);
                    A := Pg.RunModal();
                    Told := Format(A);
                    Pg.GetRecord(Got);
                end;
            else begin
                Got."Code" := 'PRE';
                if CopyStr(Form, 2, 1) in ['R', 'B'] then
                    Pg.SetRecord(Row);
                if CopyStr(Form, 2, 1) in ['V', 'B'] then
                    Pg.SetTableView(Row);
                if Form.EndsWith('1') then
                    Pg.LookupMode(true);
                A := Pg.RunModal();
                Told := Format(A);
                Pg.GetRecord(Got);
            end;
        end;
        exit(StrSubstNo('OBS a=%1;rec=%2;db=%3;%4', Told, Data.Show(Got), Data.Db(), Data.Noted()));
    end;

    [ModalPageHandler]
    procedure Handle(var P: TestPage "RCC LF Page")
    begin
        if State.StartsWith('SetV') then
            P.Name.SetValue('typed');
        if State.StartsWith('SetOut') then
            P.Grp.SetValue('X');
        if State.Contains('Save') then
            P.Save.Invoke();
        if State.StartsWith('MkOff') or (State = 'MkView') then
            P.MarkOnly.Invoke();
        if State = 'MkOn' then
            P.Rank.SetValue(1);
        if State = 'MkView' then
            P.Name.SetValue('typed');
        if State.StartsWith('MkOff') then
            P.Num.SetValue(5);
        Data.Outside(State);
        if State.Contains('Nop') then
            P.Nop.Invoke();
        if State.Contains('Upd') then
            P.Upd.Invoke();
        if State.StartsWith('ActOut') then
            P.Out.Invoke();
        if State.StartsWith('ActDel') then
            P.DelRow.Invoke();
        if State = 'Nxt' then
            if P.Next() then;
        if Close = 'OK' then
            P.OK().Invoke();
        if Close = 'Cancel' then
            P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_SR_Row_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/2;db=A/stA/C/3/0/0;', Cell('SR', 'Row', 'No'), 'LF_SR_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_SR_Row_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/2;db=A/stA/C/3/0/0;', Cell('SR', 'Row', 'OK'), 'LF_SR_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_SR_Row_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/2;db=A/stA/C/3/0/0;', Cell('SR', 'Row', 'Cancel'), 'LF_SR_Row_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_SR_SetV_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0/2;db=A/typed/C/3/0/0;', Cell('SR', 'SetV', 'No'), 'LF_SR_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_SR_SetV_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0/2;db=A/typed/C/3/0/0;', Cell('SR', 'SetV', 'OK'), 'LF_SR_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_SR_SetV_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0/2;db=A/typed/C/3/0/0;', Cell('SR', 'SetV', 'Cancel'), 'LF_SR_SetV_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_SR_ModIn_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/2;db=A/db/C/3/0/0;', Cell('SR', 'ModIn', 'No'), 'LF_SR_ModIn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_SR_ModIn_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/2;db=A/db/C/3/0/0;', Cell('SR', 'ModIn', 'OK'), 'LF_SR_ModIn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_SR_ModIn_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/db/C/3/0/2;db=A/db/C/3/0/0;', Cell('SR', 'ModIn', 'Cancel'), 'LF_SR_ModIn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_SR_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/2;db=A/stA/X/3/0/0;', Cell('SR', 'ModOut', 'No'), 'LF_SR_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_SR_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/2;db=A/stA/X/3/0/0;', Cell('SR', 'ModOut', 'OK'), 'LF_SR_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_SR_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0/0;db=A/stA/X/3/0/0;', Cell('SR', 'ModOut', 'Cancel'), 'LF_SR_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_SR_SetOutNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;', Cell('SR', 'SetOutNop2', 'No'), 'LF_SR_SetOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_SR_SetOutNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;', Cell('SR', 'SetOutNop2', 'OK'), 'LF_SR_SetOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_SR_SetOutNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;', Cell('SR', 'SetOutNop2', 'Cancel'), 'LF_SR_SetOutNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VV1_Row_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/2;db=A/stA/C/3/0/0;', Cell('VV1', 'Row', 'No'), 'LF_VV1_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VV1_Row_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/2;db=A/stA/C/3/0/0;', Cell('VV1', 'Row', 'OK'), 'LF_VV1_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VV1_Row_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/2;db=A/stA/C/3/0/0;', Cell('VV1', 'Row', 'Cancel'), 'LF_VV1_Row_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VV1_SetV_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0/2;db=A/typed/C/3/0/0;', Cell('VV1', 'SetV', 'No'), 'LF_VV1_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VV1_SetV_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0/2;db=A/typed/C/3/0/0;', Cell('VV1', 'SetV', 'OK'), 'LF_VV1_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VV1_SetV_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0/2;db=A/typed/C/3/0/0;', Cell('VV1', 'SetV', 'Cancel'), 'LF_VV1_SetV_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VV1_ModIn_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/2;db=A/db/C/3/0/0;', Cell('VV1', 'ModIn', 'No'), 'LF_VV1_ModIn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VV1_ModIn_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/2;db=A/db/C/3/0/0;', Cell('VV1', 'ModIn', 'OK'), 'LF_VV1_ModIn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VV1_ModIn_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/db/C/3/0/2;db=A/db/C/3/0/0;', Cell('VV1', 'ModIn', 'Cancel'), 'LF_VV1_ModIn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VV1_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/2;db=A/stA/X/3/0/0;', Cell('VV1', 'ModOut', 'No'), 'LF_VV1_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VV1_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/2;db=A/stA/X/3/0/0;', Cell('VV1', 'ModOut', 'OK'), 'LF_VV1_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VV1_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0/0;db=A/stA/X/3/0/0;', Cell('VV1', 'ModOut', 'Cancel'), 'LF_VV1_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VV1_SetOutNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;', Cell('VV1', 'SetOutNop2', 'No'), 'LF_VV1_SetOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VV1_SetOutNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;', Cell('VV1', 'SetOutNop2', 'OK'), 'LF_VV1_SetOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VV1_SetOutNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;', Cell('VV1', 'SetOutNop2', 'Cancel'), 'LF_VV1_SetOutNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VB1_Row_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/2;db=A/stA/C/3/0/0;', Cell('VB1', 'Row', 'No'), 'LF_VB1_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VB1_Row_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/2;db=A/stA/C/3/0/0;', Cell('VB1', 'Row', 'OK'), 'LF_VB1_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VB1_Row_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/2;db=A/stA/C/3/0/0;', Cell('VB1', 'Row', 'Cancel'), 'LF_VB1_Row_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VB1_SetV_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0/2;db=A/typed/C/3/0/0;', Cell('VB1', 'SetV', 'No'), 'LF_VB1_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VB1_SetV_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0/2;db=A/typed/C/3/0/0;', Cell('VB1', 'SetV', 'OK'), 'LF_VB1_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VB1_SetV_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0/2;db=A/typed/C/3/0/0;', Cell('VB1', 'SetV', 'Cancel'), 'LF_VB1_SetV_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VB1_ModIn_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/2;db=A/db/C/3/0/0;', Cell('VB1', 'ModIn', 'No'), 'LF_VB1_ModIn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VB1_ModIn_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/2;db=A/db/C/3/0/0;', Cell('VB1', 'ModIn', 'OK'), 'LF_VB1_ModIn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VB1_ModIn_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/db/C/3/0/2;db=A/db/C/3/0/0;', Cell('VB1', 'ModIn', 'Cancel'), 'LF_VB1_ModIn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VB1_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/2;db=A/stA/X/3/0/0;', Cell('VB1', 'ModOut', 'No'), 'LF_VB1_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VB1_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/2;db=A/stA/X/3/0/0;', Cell('VB1', 'ModOut', 'OK'), 'LF_VB1_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VB1_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0/0;db=A/stA/X/3/0/0;', Cell('VB1', 'ModOut', 'Cancel'), 'LF_VB1_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VB1_SetOutNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;', Cell('VB1', 'SetOutNop2', 'No'), 'LF_VB1_SetOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VB1_SetOutNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;', Cell('VB1', 'SetOutNop2', 'OK'), 'LF_VB1_SetOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure LF_VB1_SetOutNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;', Cell('VB1', 'SetOutNop2', 'Cancel'), 'LF_VB1_SetOutNop2_Cancel');
    end;
}
