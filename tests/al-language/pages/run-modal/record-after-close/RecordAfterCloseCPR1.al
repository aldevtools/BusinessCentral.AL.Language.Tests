// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and codeunits, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: pages with FlowFields, with close triggers, of type Document, ListPlus and without PageType, after an action.
// Nop: an action with an empty trigger ran; Upd: an action calling CurrPage.Update(false); ActOut/ActDel: the action
// itself moves the row out of the filter or deletes it; Nxt: the handler calls Next().
// Test name = <page kind>_<run form>_<state>_<how the handler leaves>.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

codeunit 96450 "RCC PR Tests 1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Data: Codeunit "RCC Data PR";
        State: Text;
        Close: Text;

    local procedure Cell(Form: Text; St: Text; Cl: Text): Text
    var
        Row: Record "RCC Row";
        Got: Record "RCC Row";
        Pg: Page "RCC PR Page";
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
                    Page.RunModal(Page::"RCC PR Page", Row);
                    Got := Row;
                end;
            'SR':
                begin
                    Row.Name := 'caller';
                    A := Page.RunModal(Page::"RCC PR Page", Row);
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
    procedure Handle(var P: TestPage "RCC PR Page")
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
    procedure PR_SR_SetOutNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0/0;db=A/stA/X/3/0/0;', Cell('SR', 'SetOutNop', 'No'), 'PR_SR_SetOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_SR_SetOutNop_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=///7/0/0;db=A/stA/X/3/0/0;', Cell('SR', 'SetOutNop', 'OK'), 'PR_SR_SetOutNop_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_SR_SetOutNop_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0/0;db=A/stA/X/3/0/0;', Cell('SR', 'SetOutNop', 'Cancel'), 'PR_SR_SetOutNop_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_SR_SetOutNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;', Cell('SR', 'SetOutNop2', 'No'), 'PR_SR_SetOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_SR_SetOutNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;', Cell('SR', 'SetOutNop2', 'OK'), 'PR_SR_SetOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_SR_SetOutNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;', Cell('SR', 'SetOutNop2', 'Cancel'), 'PR_SR_SetOutNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_SR_DelNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0/0;db=gone;', Cell('SR', 'DelNop', 'No'), 'PR_SR_DelNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_SR_DelNop_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=///7/0/0;db=gone;', Cell('SR', 'DelNop', 'OK'), 'PR_SR_DelNop_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_SR_DelNop_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0/0;db=gone;', Cell('SR', 'DelNop', 'Cancel'), 'PR_SR_DelNop_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_SR_DelNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=gone;', Cell('SR', 'DelNop2', 'No'), 'PR_SR_DelNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_SR_DelNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0/0;db=gone;', Cell('SR', 'DelNop2', 'OK'), 'PR_SR_DelNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_SR_DelNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=gone;', Cell('SR', 'DelNop2', 'Cancel'), 'PR_SR_DelNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_SR_SetOutSave_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0/0;db=A/stA/X/3/0/0;', Cell('SR', 'SetOutSave', 'No'), 'PR_SR_SetOutSave_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_SR_SetOutSave_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=///7/0/0;db=A/stA/X/3/0/0;', Cell('SR', 'SetOutSave', 'OK'), 'PR_SR_SetOutSave_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_SR_SetOutSave_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0/0;db=A/stA/X/3/0/0;', Cell('SR', 'SetOutSave', 'Cancel'), 'PR_SR_SetOutSave_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_SR_SetOutSave2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;', Cell('SR', 'SetOutSave2', 'No'), 'PR_SR_SetOutSave2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_SR_SetOutSave2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;', Cell('SR', 'SetOutSave2', 'OK'), 'PR_SR_SetOutSave2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_SR_SetOutSave2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;', Cell('SR', 'SetOutSave2', 'Cancel'), 'PR_SR_SetOutSave2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VV1_SetOutNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0/0;db=A/stA/X/3/0/0;', Cell('VV1', 'SetOutNop', 'No'), 'PR_VV1_SetOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VV1_SetOutNop_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=///7/0/0;db=A/stA/X/3/0/0;', Cell('VV1', 'SetOutNop', 'OK'), 'PR_VV1_SetOutNop_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VV1_SetOutNop_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0/0;db=A/stA/X/3/0/0;', Cell('VV1', 'SetOutNop', 'Cancel'), 'PR_VV1_SetOutNop_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VV1_SetOutNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;', Cell('VV1', 'SetOutNop2', 'No'), 'PR_VV1_SetOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VV1_SetOutNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;', Cell('VV1', 'SetOutNop2', 'OK'), 'PR_VV1_SetOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VV1_SetOutNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;', Cell('VV1', 'SetOutNop2', 'Cancel'), 'PR_VV1_SetOutNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VV1_DelNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0/0;db=gone;', Cell('VV1', 'DelNop', 'No'), 'PR_VV1_DelNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VV1_DelNop_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=///7/0/0;db=gone;', Cell('VV1', 'DelNop', 'OK'), 'PR_VV1_DelNop_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VV1_DelNop_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0/0;db=gone;', Cell('VV1', 'DelNop', 'Cancel'), 'PR_VV1_DelNop_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VV1_DelNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=gone;', Cell('VV1', 'DelNop2', 'No'), 'PR_VV1_DelNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VV1_DelNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0/0;db=gone;', Cell('VV1', 'DelNop2', 'OK'), 'PR_VV1_DelNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VV1_DelNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=gone;', Cell('VV1', 'DelNop2', 'Cancel'), 'PR_VV1_DelNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VV1_SetOutSave_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0/0;db=A/stA/X/3/0/0;', Cell('VV1', 'SetOutSave', 'No'), 'PR_VV1_SetOutSave_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VV1_SetOutSave_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=///7/0/0;db=A/stA/X/3/0/0;', Cell('VV1', 'SetOutSave', 'OK'), 'PR_VV1_SetOutSave_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VV1_SetOutSave_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0/0;db=A/stA/X/3/0/0;', Cell('VV1', 'SetOutSave', 'Cancel'), 'PR_VV1_SetOutSave_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VV1_SetOutSave2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;', Cell('VV1', 'SetOutSave2', 'No'), 'PR_VV1_SetOutSave2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VV1_SetOutSave2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;', Cell('VV1', 'SetOutSave2', 'OK'), 'PR_VV1_SetOutSave2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VV1_SetOutSave2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;', Cell('VV1', 'SetOutSave2', 'Cancel'), 'PR_VV1_SetOutSave2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VB1_SetOutNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0/0;db=A/stA/X/3/0/0;', Cell('VB1', 'SetOutNop', 'No'), 'PR_VB1_SetOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VB1_SetOutNop_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=///7/0/0;db=A/stA/X/3/0/0;', Cell('VB1', 'SetOutNop', 'OK'), 'PR_VB1_SetOutNop_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VB1_SetOutNop_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0/0;db=A/stA/X/3/0/0;', Cell('VB1', 'SetOutNop', 'Cancel'), 'PR_VB1_SetOutNop_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VB1_SetOutNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;', Cell('VB1', 'SetOutNop2', 'No'), 'PR_VB1_SetOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VB1_SetOutNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;', Cell('VB1', 'SetOutNop2', 'OK'), 'PR_VB1_SetOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VB1_SetOutNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;', Cell('VB1', 'SetOutNop2', 'Cancel'), 'PR_VB1_SetOutNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VB1_DelNop_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0/0;db=gone;', Cell('VB1', 'DelNop', 'No'), 'PR_VB1_DelNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VB1_DelNop_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=///7/0/0;db=gone;', Cell('VB1', 'DelNop', 'OK'), 'PR_VB1_DelNop_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VB1_DelNop_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0/0;db=gone;', Cell('VB1', 'DelNop', 'Cancel'), 'PR_VB1_DelNop_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VB1_DelNop2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=gone;', Cell('VB1', 'DelNop2', 'No'), 'PR_VB1_DelNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VB1_DelNop2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0/0;db=gone;', Cell('VB1', 'DelNop2', 'OK'), 'PR_VB1_DelNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VB1_DelNop2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=gone;', Cell('VB1', 'DelNop2', 'Cancel'), 'PR_VB1_DelNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VB1_SetOutSave_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0/0;db=A/stA/X/3/0/0;', Cell('VB1', 'SetOutSave', 'No'), 'PR_VB1_SetOutSave_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VB1_SetOutSave_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=///7/0/0;db=A/stA/X/3/0/0;', Cell('VB1', 'SetOutSave', 'OK'), 'PR_VB1_SetOutSave_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VB1_SetOutSave_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0/0;db=A/stA/X/3/0/0;', Cell('VB1', 'SetOutSave', 'Cancel'), 'PR_VB1_SetOutSave_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VB1_SetOutSave2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;', Cell('VB1', 'SetOutSave2', 'No'), 'PR_VB1_SetOutSave2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VB1_SetOutSave2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;', Cell('VB1', 'SetOutSave2', 'OK'), 'PR_VB1_SetOutSave2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PR_VB1_SetOutSave2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0/0;db=A/stA/X/3/0/0;', Cell('VB1', 'SetOutSave2', 'Cancel'), 'PR_VB1_SetOutSave2_Cancel');
    end;
}
