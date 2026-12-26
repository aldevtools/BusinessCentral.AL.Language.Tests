// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and codeunits, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: the record where the caller's view also filters
//   the primary key, and after an action on the page of a TableRelation lookup.
// ModOut changed by code out of the view; SetOut typed out of it; Nop an empty action ran; ActOut/ActDel the action moves
// the row out of the view or deletes it; Del deleted. A trailing 2 means a second row in the view.
// Test name = <page kind><key filter>_<run form>_<state>_<how the handler leaves>: K the key filtered to one value, R to
// 'A|Q', O not filtered. RL, RM, RN: a TableRelation lookup, its view on the page (RL) or in the relation (RM, RN).
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

codeunit 96469 "RCE CQ Tests 1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Data: Codeunit "RCE Data CQ";
        State: Text;
        Close: Text;

    local procedure Cell(Flt: Text; Form: Text; St: Text; Cl: Text): Text
    var
        Row: Record "RCE Row";
        Got: Record "RCE Row";
        Pg: Page "RCE CQ Page";
        A: Action;
        Told: Text;
    begin
        Data.Seed(St);
        State := St;
        Close := Cl;
        Row.Get('A');
        if Flt <> 'O' then
            Row.SetRange(Grp, 'C');
        if Flt = 'R' then
            Row.SetFilter("Code", 'A|Q')
        else
            Row.SetRange("Code", 'A');
        Told := '-';
        Row.Name := 'caller';
        case Form of
            'ST':
                begin
                    Page.RunModal(Page::"RCE CQ Page", Row);
                    Got := Row;
                end;
            'SR':
                begin
                    A := Page.RunModal(Page::"RCE CQ Page", Row);
                    Told := Format(A);
                    Got := Row;
                end;
            else begin
                Got."Code" := 'PRE';
                if Form = 'VB1' then
                    Pg.SetRecord(Row);
                Pg.SetTableView(Row);
                Pg.LookupMode(true);
                A := Pg.RunModal();
                Told := Format(A);
                Pg.GetRecord(Got);
            end;
        end;
        exit(StrSubstNo('OBS a=%1;rec=%2;db=%3;%4', Told, Data.Show(Got), Data.Db(), Data.Noted()));
    end;

    [ModalPageHandler]
    procedure Handle(var P: TestPage "RCE CQ Page")
    begin
        if State.StartsWith('SetOut') then
            P.Grp.SetValue('X');
        Data.Outside(State);
        if State.Contains('Nop') then
            P.Nop.Invoke();
        if State.StartsWith('ActOut') then
            P.Out.Invoke();
        if State.StartsWith('ActDel') then
            P.DelRow.Invoke();
        if Close = 'Rd' then
            Data.Note('H:' + P."Code".Value() + ';');
        if Close = 'OK' then
            P.OK().Invoke();
        if Close = 'Cancel' then
            P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_SR_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/C;', Cell('K', 'SR', 'ModOut', 'No'), 'CQK_SR_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_SR_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/0;db=A/stA/X/3/0/0;Q:LookupOK;C:A/C;', Cell('K', 'SR', 'ModOut', 'OK'), 'CQK_SR_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_SR_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A//C/7/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/C;', Cell('K', 'SR', 'ModOut', 'Cancel'), 'CQK_SR_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_SR_SetOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/X;', Cell('K', 'SR', 'SetOut', 'No'), 'CQK_SR_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_SR_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;Q:LookupOK;C:A/X;', Cell('K', 'SR', 'SetOut', 'OK'), 'CQK_SR_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_SR_SetOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A//C/7/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/C;', Cell('K', 'SR', 'SetOut', 'Cancel'), 'CQK_SR_SetOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_SR_ModOutNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/X;', Cell('K', 'SR', 'ModOutNop', 'No'), 'CQK_SR_ModOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_SR_ModOutNop_OK()
    begin
        asserterror Cell('K', 'SR', 'ModOutNop', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_SR_ModOutNop_Cancel()
    begin
        asserterror Cell('K', 'SR', 'ModOutNop', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_SR_ActOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/X;', Cell('K', 'SR', 'ActOut', 'No'), 'CQK_SR_ActOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_SR_ActOut_OK()
    begin
        asserterror Cell('K', 'SR', 'ActOut', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_SR_ActOut_Cancel()
    begin
        asserterror Cell('K', 'SR', 'ActOut', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_SR_Del_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/0;db=gone;Q:LookupCancel;C:A/C;', Cell('K', 'SR', 'Del', 'No'), 'CQK_SR_Del_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_SR_Del_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/0;db=gone;Q:LookupOK;C:A/C;', Cell('K', 'SR', 'Del', 'OK'), 'CQK_SR_Del_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_SR_Del_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A//C/7/0/0;db=gone;Q:LookupCancel;C:A/C;', Cell('K', 'SR', 'Del', 'Cancel'), 'CQK_SR_Del_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_SR_DelNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A//C/7/0/0;db=gone;Q:LookupCancel;C:A/C;', Cell('K', 'SR', 'DelNop', 'No'), 'CQK_SR_DelNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_SR_DelNop_OK()
    begin
        asserterror Cell('K', 'SR', 'DelNop', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_SR_DelNop_Cancel()
    begin
        asserterror Cell('K', 'SR', 'DelNop', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VB1_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/C;', Cell('K', 'VB1', 'ModOut', 'No'), 'CQK_VB1_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VB1_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/0;db=A/stA/X/3/0/0;Q:LookupOK;C:A/C;', Cell('K', 'VB1', 'ModOut', 'OK'), 'CQK_VB1_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VB1_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A//C/7/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/C;', Cell('K', 'VB1', 'ModOut', 'Cancel'), 'CQK_VB1_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VB1_SetOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/X;', Cell('K', 'VB1', 'SetOut', 'No'), 'CQK_VB1_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VB1_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;Q:LookupOK;C:A/X;', Cell('K', 'VB1', 'SetOut', 'OK'), 'CQK_VB1_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VB1_SetOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A//C/7/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/C;', Cell('K', 'VB1', 'SetOut', 'Cancel'), 'CQK_VB1_SetOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VB1_ModOutNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/X;', Cell('K', 'VB1', 'ModOutNop', 'No'), 'CQK_VB1_ModOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VB1_ModOutNop_OK()
    begin
        asserterror Cell('K', 'VB1', 'ModOutNop', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VB1_ModOutNop_Cancel()
    begin
        asserterror Cell('K', 'VB1', 'ModOutNop', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VB1_ActOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/X;', Cell('K', 'VB1', 'ActOut', 'No'), 'CQK_VB1_ActOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VB1_ActOut_OK()
    begin
        asserterror Cell('K', 'VB1', 'ActOut', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VB1_ActOut_Cancel()
    begin
        asserterror Cell('K', 'VB1', 'ActOut', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VB1_Del_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/0;db=gone;Q:LookupCancel;C:A/C;', Cell('K', 'VB1', 'Del', 'No'), 'CQK_VB1_Del_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VB1_Del_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/0;db=gone;Q:LookupOK;C:A/C;', Cell('K', 'VB1', 'Del', 'OK'), 'CQK_VB1_Del_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VB1_Del_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A//C/7/0/0;db=gone;Q:LookupCancel;C:A/C;', Cell('K', 'VB1', 'Del', 'Cancel'), 'CQK_VB1_Del_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VB1_DelNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A//C/7/0/0;db=gone;Q:LookupCancel;C:A/C;', Cell('K', 'VB1', 'DelNop', 'No'), 'CQK_VB1_DelNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VB1_DelNop_OK()
    begin
        asserterror Cell('K', 'VB1', 'DelNop', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VB1_DelNop_Cancel()
    begin
        asserterror Cell('K', 'VB1', 'DelNop', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VV1_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/C;', Cell('K', 'VV1', 'ModOut', 'No'), 'CQK_VV1_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VV1_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/0;db=A/stA/X/3/0/0;Q:LookupOK;C:A/C;', Cell('K', 'VV1', 'ModOut', 'OK'), 'CQK_VV1_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VV1_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A//C/7/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/C;', Cell('K', 'VV1', 'ModOut', 'Cancel'), 'CQK_VV1_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VV1_SetOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/X;', Cell('K', 'VV1', 'SetOut', 'No'), 'CQK_VV1_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VV1_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;Q:LookupOK;C:A/X;', Cell('K', 'VV1', 'SetOut', 'OK'), 'CQK_VV1_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VV1_SetOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A//C/7/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/C;', Cell('K', 'VV1', 'SetOut', 'Cancel'), 'CQK_VV1_SetOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VV1_ModOutNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:/C;', Cell('K', 'VV1', 'ModOutNop', 'No'), 'CQK_VV1_ModOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VV1_ModOutNop_OK()
    begin
        asserterror Cell('K', 'VV1', 'ModOutNop', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VV1_ModOutNop_Cancel()
    begin
        asserterror Cell('K', 'VV1', 'ModOutNop', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VV1_ActOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:/C;', Cell('K', 'VV1', 'ActOut', 'No'), 'CQK_VV1_ActOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VV1_ActOut_OK()
    begin
        asserterror Cell('K', 'VV1', 'ActOut', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VV1_ActOut_Cancel()
    begin
        asserterror Cell('K', 'VV1', 'ActOut', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VV1_Del_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/0;db=gone;Q:LookupCancel;C:A/C;', Cell('K', 'VV1', 'Del', 'No'), 'CQK_VV1_Del_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VV1_Del_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/0;db=gone;Q:LookupOK;C:A/C;', Cell('K', 'VV1', 'Del', 'OK'), 'CQK_VV1_Del_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VV1_Del_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A//C/7/0/0;db=gone;Q:LookupCancel;C:A/C;', Cell('K', 'VV1', 'Del', 'Cancel'), 'CQK_VV1_Del_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VV1_DelNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A//C/7/0/0;db=gone;Q:LookupCancel;C:A/C;', Cell('K', 'VV1', 'DelNop', 'No'), 'CQK_VV1_DelNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VV1_DelNop_OK()
    begin
        asserterror Cell('K', 'VV1', 'DelNop', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_VV1_DelNop_Cancel()
    begin
        asserterror Cell('K', 'VV1', 'DelNop', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_ST_ModOut_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0/0;db=A/stA/X/3/0/0;Q:OK;C:A/C;', Cell('K', 'ST', 'ModOut', 'No'), 'CQK_ST_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_ST_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0/0;db=A/stA/X/3/0/0;Q:OK;C:A/C;', Cell('K', 'ST', 'ModOut', 'OK'), 'CQK_ST_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_ST_SetOut_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0/0;db=A/stA/X/3/0/0;Q:OK;C:A/X;', Cell('K', 'ST', 'SetOut', 'No'), 'CQK_ST_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_ST_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0/0;db=A/stA/X/3/0/0;Q:OK;C:A/X;', Cell('K', 'ST', 'SetOut', 'OK'), 'CQK_ST_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_ST_ModOutNop_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0/0;db=A/stA/X/3/0/0;Q:OK;C:A/X;', Cell('K', 'ST', 'ModOutNop', 'No'), 'CQK_ST_ModOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_ST_ModOutNop_OK()
    begin
        asserterror Cell('K', 'ST', 'ModOutNop', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_ST_ActOut_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0/0;db=A/stA/X/3/0/0;Q:OK;C:A/X;', Cell('K', 'ST', 'ActOut', 'No'), 'CQK_ST_ActOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_ST_ActOut_OK()
    begin
        asserterror Cell('K', 'ST', 'ActOut', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_ST_Del_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0/0;db=gone;Q:OK;C:A/C;', Cell('K', 'ST', 'Del', 'No'), 'CQK_ST_Del_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_ST_Del_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0/0;db=gone;Q:OK;C:A/C;', Cell('K', 'ST', 'Del', 'OK'), 'CQK_ST_Del_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_ST_DelNop_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0/0;db=gone;Q:OK;C:A/C;', Cell('K', 'ST', 'DelNop', 'No'), 'CQK_ST_DelNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQK_ST_DelNop_OK()
    begin
        asserterror Cell('K', 'ST', 'DelNop', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_SR_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/C;', Cell('R', 'SR', 'ModOut', 'No'), 'CQR_SR_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_SR_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/0;db=A/stA/X/3/0/0;Q:LookupOK;C:A/C;', Cell('R', 'SR', 'ModOut', 'OK'), 'CQR_SR_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_SR_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/X;', Cell('R', 'SR', 'ModOut', 'Cancel'), 'CQR_SR_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_SR_ActOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/X;', Cell('R', 'SR', 'ActOut', 'No'), 'CQR_SR_ActOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_SR_ActOut_OK()
    begin
        asserterror Cell('R', 'SR', 'ActOut', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_SR_ActOut_Cancel()
    begin
        asserterror Cell('R', 'SR', 'ActOut', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_VB1_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/C;', Cell('R', 'VB1', 'ModOut', 'No'), 'CQR_VB1_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_VB1_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/0;db=A/stA/X/3/0/0;Q:LookupOK;C:A/C;', Cell('R', 'VB1', 'ModOut', 'OK'), 'CQR_VB1_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_VB1_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/X;', Cell('R', 'VB1', 'ModOut', 'Cancel'), 'CQR_VB1_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_VB1_ActOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/X;', Cell('R', 'VB1', 'ActOut', 'No'), 'CQR_VB1_ActOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_VB1_ActOut_OK()
    begin
        asserterror Cell('R', 'VB1', 'ActOut', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_VB1_ActOut_Cancel()
    begin
        asserterror Cell('R', 'VB1', 'ActOut', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_VV1_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:A/C;', Cell('R', 'VV1', 'ModOut', 'No'), 'CQR_VV1_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_VV1_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/0;db=A/stA/X/3/0/0;Q:LookupOK;C:A/C;', Cell('R', 'VV1', 'ModOut', 'OK'), 'CQR_VV1_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_VV1_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:/C;', Cell('R', 'VV1', 'ModOut', 'Cancel'), 'CQR_VV1_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_VV1_ActOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0/0;db=A/stA/X/3/0/0;Q:LookupCancel;C:/C;', Cell('R', 'VV1', 'ActOut', 'No'), 'CQR_VV1_ActOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_VV1_ActOut_OK()
    begin
        asserterror Cell('R', 'VV1', 'ActOut', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_VV1_ActOut_Cancel()
    begin
        asserterror Cell('R', 'VV1', 'ActOut', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_ST_ModOut_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0/0;db=A/stA/X/3/0/0;Q:OK;C:A/C;', Cell('R', 'ST', 'ModOut', 'No'), 'CQR_ST_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_ST_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0/0;db=A/stA/X/3/0/0;Q:OK;C:A/C;', Cell('R', 'ST', 'ModOut', 'OK'), 'CQR_ST_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_ST_ActOut_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0/0;db=A/stA/X/3/0/0;Q:OK;C:A/X;', Cell('R', 'ST', 'ActOut', 'No'), 'CQR_ST_ActOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQR_ST_ActOut_OK()
    begin
        asserterror Cell('R', 'ST', 'ActOut', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQO_SR_Del_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/0;db=gone;Q:LookupCancel;C:A/C;', Cell('O', 'SR', 'Del', 'No'), 'CQO_SR_Del_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQO_SR_Del_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/0;db=gone;Q:LookupOK;C:A/C;', Cell('O', 'SR', 'Del', 'OK'), 'CQO_SR_Del_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQO_SR_Del_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A///7/0/0;db=gone;Q:LookupCancel;C:A/;', Cell('O', 'SR', 'Del', 'Cancel'), 'CQO_SR_Del_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQO_SR_DelNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A///7/0/0;db=gone;Q:LookupCancel;C:A/;', Cell('O', 'SR', 'DelNop', 'No'), 'CQO_SR_DelNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQO_SR_DelNop_OK()
    begin
        asserterror Cell('O', 'SR', 'DelNop', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQO_SR_DelNop_Cancel()
    begin
        asserterror Cell('O', 'SR', 'DelNop', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQO_VB1_Del_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/0;db=gone;Q:LookupCancel;C:A/C;', Cell('O', 'VB1', 'Del', 'No'), 'CQO_VB1_Del_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQO_VB1_Del_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/0;db=gone;Q:LookupOK;C:A/C;', Cell('O', 'VB1', 'Del', 'OK'), 'CQO_VB1_Del_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQO_VB1_Del_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A///7/0/0;db=gone;Q:LookupCancel;C:A/;', Cell('O', 'VB1', 'Del', 'Cancel'), 'CQO_VB1_Del_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQO_VB1_DelNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A///7/0/0;db=gone;Q:LookupCancel;C:A/;', Cell('O', 'VB1', 'DelNop', 'No'), 'CQO_VB1_DelNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQO_VB1_DelNop_OK()
    begin
        asserterror Cell('O', 'VB1', 'DelNop', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQO_VB1_DelNop_Cancel()
    begin
        asserterror Cell('O', 'VB1', 'DelNop', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQO_VV1_Del_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/0;db=gone;Q:LookupCancel;C:A/C;', Cell('O', 'VV1', 'Del', 'No'), 'CQO_VV1_Del_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQO_VV1_Del_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/0;db=gone;Q:LookupOK;C:A/C;', Cell('O', 'VV1', 'Del', 'OK'), 'CQO_VV1_Del_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQO_VV1_Del_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A///7/0/0;db=gone;Q:LookupCancel;C:A/;', Cell('O', 'VV1', 'Del', 'Cancel'), 'CQO_VV1_Del_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQO_VV1_DelNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A///7/0/0;db=gone;Q:LookupCancel;C:A/;', Cell('O', 'VV1', 'DelNop', 'No'), 'CQO_VV1_DelNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQO_VV1_DelNop_OK()
    begin
        asserterror Cell('O', 'VV1', 'DelNop', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure CQO_VV1_DelNop_Cancel()
    begin
        asserterror Cell('O', 'VV1', 'DelNop', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;
}
