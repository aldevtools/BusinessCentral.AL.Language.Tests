// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and codeunits, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: pages with FlowFields, with close triggers, of type Document, ListPlus and without PageType, after an action.
// Nop: an action with an empty trigger ran; Upd: an action calling CurrPage.Update(false); ActOut/ActDel: the action
// itself moves the row out of the filter or deletes it; Nxt: the handler calls Next().
// Test name = <page kind>_<run form>_<state>_<how the handler leaves>.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

codeunit 96442 "RCC CQ Tests 1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Data: Codeunit "RCC Data CQ";
        State: Text;
        Close: Text;

    local procedure Cell(Form: Text; St: Text; Cl: Text): Text
    var
        Row: Record "RCC Row";
        Got: Record "RCC Row";
        Pg: Page "RCC CQ Page";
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
                    Page.RunModal(Page::"RCC CQ Page", Row);
                    Got := Row;
                end;
            'SR':
                begin
                    Row.Name := 'caller';
                    A := Page.RunModal(Page::"RCC CQ Page", Row);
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
    procedure Handle(var P: TestPage "RCC CQ Page")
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
    procedure CQ_SR_SetOutNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A;', Cell('SR', 'SetOutNop', 'No'), 'CQ_SR_SetOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_SR_SetOutNop_OK()
    begin
        asserterror Cell('SR', 'SetOutNop', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_SR_SetOutNop_Cancel()
    begin
        asserterror Cell('SR', 'SetOutNop', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_SR_ModOutNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A;', Cell('SR', 'ModOutNop', 'No'), 'CQ_SR_ModOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_SR_ModOutNop_OK()
    begin
        asserterror Cell('SR', 'ModOutNop', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_SR_ModOutNop_Cancel()
    begin
        asserterror Cell('SR', 'ModOutNop', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_SR_DelNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0/0;db=gone;Q:LookupCancel;C:;', Cell('SR', 'DelNop', 'No'), 'CQ_SR_DelNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_SR_DelNop_OK()
    begin
        asserterror Cell('SR', 'DelNop', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_SR_DelNop_Cancel()
    begin
        asserterror Cell('SR', 'DelNop', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_SR_SetOutNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:B;', Cell('SR', 'SetOutNop2', 'No'), 'CQ_SR_SetOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_SR_SetOutNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;Q:LookupOK;C:B;', Cell('SR', 'SetOutNop2', 'OK'), 'CQ_SR_SetOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_SR_SetOutNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:B;', Cell('SR', 'SetOutNop2', 'Cancel'), 'CQ_SR_SetOutNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VV1_SetOutNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:;', Cell('VV1', 'SetOutNop', 'No'), 'CQ_VV1_SetOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VV1_SetOutNop_OK()
    begin
        asserterror Cell('VV1', 'SetOutNop', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VV1_SetOutNop_Cancel()
    begin
        asserterror Cell('VV1', 'SetOutNop', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VV1_ModOutNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:;', Cell('VV1', 'ModOutNop', 'No'), 'CQ_VV1_ModOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VV1_ModOutNop_OK()
    begin
        asserterror Cell('VV1', 'ModOutNop', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VV1_ModOutNop_Cancel()
    begin
        asserterror Cell('VV1', 'ModOutNop', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VV1_DelNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0/0;db=gone;Q:LookupCancel;C:;', Cell('VV1', 'DelNop', 'No'), 'CQ_VV1_DelNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VV1_DelNop_OK()
    begin
        asserterror Cell('VV1', 'DelNop', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VV1_DelNop_Cancel()
    begin
        asserterror Cell('VV1', 'DelNop', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VV1_SetOutNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:B;', Cell('VV1', 'SetOutNop2', 'No'), 'CQ_VV1_SetOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VV1_SetOutNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;Q:LookupOK;C:B;', Cell('VV1', 'SetOutNop2', 'OK'), 'CQ_VV1_SetOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VV1_SetOutNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:B;', Cell('VV1', 'SetOutNop2', 'Cancel'), 'CQ_VV1_SetOutNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VB1_SetOutNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A;', Cell('VB1', 'SetOutNop', 'No'), 'CQ_VB1_SetOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VB1_SetOutNop_OK()
    begin
        asserterror Cell('VB1', 'SetOutNop', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VB1_SetOutNop_Cancel()
    begin
        asserterror Cell('VB1', 'SetOutNop', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VB1_ModOutNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A;', Cell('VB1', 'ModOutNop', 'No'), 'CQ_VB1_ModOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VB1_ModOutNop_OK()
    begin
        asserterror Cell('VB1', 'ModOutNop', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VB1_ModOutNop_Cancel()
    begin
        asserterror Cell('VB1', 'ModOutNop', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VB1_DelNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0/0;db=gone;Q:LookupCancel;C:;', Cell('VB1', 'DelNop', 'No'), 'CQ_VB1_DelNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VB1_DelNop_OK()
    begin
        asserterror Cell('VB1', 'DelNop', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VB1_DelNop_Cancel()
    begin
        asserterror Cell('VB1', 'DelNop', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VB1_SetOutNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:B;', Cell('VB1', 'SetOutNop2', 'No'), 'CQ_VB1_SetOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VB1_SetOutNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;Q:LookupOK;C:B;', Cell('VB1', 'SetOutNop2', 'OK'), 'CQ_VB1_SetOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQ_VB1_SetOutNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:B;', Cell('VB1', 'SetOutNop2', 'Cancel'), 'CQ_VB1_SetOutNop2_Cancel');
    end;
}
