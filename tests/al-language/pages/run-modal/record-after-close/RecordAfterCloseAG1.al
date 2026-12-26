// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and codeunits, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: the built-in OK, Cancel and close of a modal page after the handler changed, marked, deleted or filtered out
//   the row, over page type, run form and a second run.
// State: Row none of these; SetV a value typed; SetVSave typed then saved; SetOut typed out of the filter; SetOutSave the
// same, saved; ModIn/ModOut changed by code, inside or outside the filter; Del deleted; MkOn marked; MkView marked view;
// MkOff marked view, then unmarked; None no row in the view. A trailing 2 means a second row in the view.
// Test name = <page kind>_<run form>_<state>_<how the handler leaves>.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

codeunit 96413 "RCA G Tests 1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Data: Codeunit "RCA Data";
        State: Text;
        Close: Text;

    local procedure Cell(Form: Text; St: Text; Cl: Text): Text
    var
        Row: Record "RCA Row";
        Got: Record "RCA Row";
        Pg: Page "RCA G Page";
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
                    Page.RunModal(Page::"RCA G Page", Row);
                    Got := Row;
                end;
            'SR':
                begin
                    Row.Name := 'caller';
                    A := Page.RunModal(Page::"RCA G Page", Row);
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
        exit(StrSubstNo('OBS a=%1;rec=%2;db=%3', Told, Data.Show(Got), Data.Db()));
    end;

    [ModalPageHandler]
    procedure Handle(var P: TestPage "RCA G Page")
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
        if Close = 'OK' then
            P.OK().Invoke();
        if Close = 'Cancel' then
            P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_ST_Row_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/3/0', Cell('ST', 'Row', 'No'), 'G_ST_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_ST_Row_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/3/0', Cell('ST', 'Row', 'OK'), 'G_ST_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_ST_SetV_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/typed/C/3/0', Cell('ST', 'SetV', 'No'), 'G_ST_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_ST_SetV_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/typed/C/3/0', Cell('ST', 'SetV', 'OK'), 'G_ST_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_ST_SetOut_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'SetOut', 'No'), 'G_ST_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_ST_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'SetOut', 'OK'), 'G_ST_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_ST_ModOut_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'ModOut', 'No'), 'G_ST_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_ST_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'ModOut', 'OK'), 'G_ST_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_ST_MkOn_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/3/1', Cell('ST', 'MkOn', 'No'), 'G_ST_MkOn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_ST_MkOn_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/3/1', Cell('ST', 'MkOn', 'OK'), 'G_ST_MkOn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_ST_MkView_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/typed/C/3/0', Cell('ST', 'MkView', 'No'), 'G_ST_MkView_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_ST_MkView_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/typed/C/3/0', Cell('ST', 'MkView', 'OK'), 'G_ST_MkView_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_ST_MkOff_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/5/0', Cell('ST', 'MkOff', 'No'), 'G_ST_MkOff_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_ST_MkOff_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/5/0', Cell('ST', 'MkOff', 'OK'), 'G_ST_MkOff_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_ST_MkOff2_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/5/0', Cell('ST', 'MkOff2', 'No'), 'G_ST_MkOff2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_ST_MkOff2_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/5/0', Cell('ST', 'MkOff2', 'OK'), 'G_ST_MkOff2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_Row_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('SR', 'Row', 'No'), 'G_SR_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_Row_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('SR', 'Row', 'OK'), 'G_SR_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_Row_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('SR', 'Row', 'Cancel'), 'G_SR_Row_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_SetV_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('SR', 'SetV', 'No'), 'G_SR_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_SetV_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('SR', 'SetV', 'OK'), 'G_SR_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_SetV_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('SR', 'SetV', 'Cancel'), 'G_SR_SetV_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_SetOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('SR', 'SetOut', 'No'), 'G_SR_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('SR', 'SetOut', 'OK'), 'G_SR_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_SetOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=A/stA/X/3/0', Cell('SR', 'SetOut', 'Cancel'), 'G_SR_SetOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('SR', 'ModOut', 'No'), 'G_SR_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('SR', 'ModOut', 'OK'), 'G_SR_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=A/stA/X/3/0', Cell('SR', 'ModOut', 'Cancel'), 'G_SR_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_MkOn_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('SR', 'MkOn', 'No'), 'G_SR_MkOn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_MkOn_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('SR', 'MkOn', 'OK'), 'G_SR_MkOn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_MkOn_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('SR', 'MkOn', 'Cancel'), 'G_SR_MkOn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_MkView_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('SR', 'MkView', 'No'), 'G_SR_MkView_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_MkView_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('SR', 'MkView', 'OK'), 'G_SR_MkView_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_MkView_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('SR', 'MkView', 'Cancel'), 'G_SR_MkView_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_MkOff_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('SR', 'MkOff', 'No'), 'G_SR_MkOff_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_MkOff_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('SR', 'MkOff', 'OK'), 'G_SR_MkOff_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_MkOff_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=A/stA/C/5/0', Cell('SR', 'MkOff', 'Cancel'), 'G_SR_MkOff_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_MkOff2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('SR', 'MkOff2', 'No'), 'G_SR_MkOff2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_MkOff2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('SR', 'MkOff2', 'OK'), 'G_SR_MkOff2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_SR_MkOff2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/C/5/0', Cell('SR', 'MkOff2', 'Cancel'), 'G_SR_MkOff2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_Row_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR1', 'Row', 'No'), 'G_VR1_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_Row_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR1', 'Row', 'OK'), 'G_VR1_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_Row_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR1', 'Row', 'Cancel'), 'G_VR1_Row_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_SetV_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR1', 'SetV', 'No'), 'G_VR1_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_SetV_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR1', 'SetV', 'OK'), 'G_VR1_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_SetV_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR1', 'SetV', 'Cancel'), 'G_VR1_SetV_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_SetOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOut', 'No'), 'G_VR1_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOut', 'OK'), 'G_VR1_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_SetOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOut', 'Cancel'), 'G_VR1_SetOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOut', 'No'), 'G_VR1_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOut', 'OK'), 'G_VR1_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOut', 'Cancel'), 'G_VR1_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_MkOn_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VR1', 'MkOn', 'No'), 'G_VR1_MkOn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_MkOn_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VR1', 'MkOn', 'OK'), 'G_VR1_MkOn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_MkOn_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VR1', 'MkOn', 'Cancel'), 'G_VR1_MkOn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_MkView_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR1', 'MkView', 'No'), 'G_VR1_MkView_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_MkView_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR1', 'MkView', 'OK'), 'G_VR1_MkView_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_MkView_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR1', 'MkView', 'Cancel'), 'G_VR1_MkView_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_MkOff_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VR1', 'MkOff', 'No'), 'G_VR1_MkOff_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_MkOff_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VR1', 'MkOff', 'OK'), 'G_VR1_MkOff_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_MkOff_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=Z/stZ/Z/3/0;db=A/stA/C/5/0', Cell('VR1', 'MkOff', 'Cancel'), 'G_VR1_MkOff_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_MkOff2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VR1', 'MkOff2', 'No'), 'G_VR1_MkOff2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_MkOff2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VR1', 'MkOff2', 'OK'), 'G_VR1_MkOff2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR1_MkOff2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/C/5/0', Cell('VR1', 'MkOff2', 'Cancel'), 'G_VR1_MkOff2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_Row_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VV1', 'Row', 'No'), 'G_VV1_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_Row_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VV1', 'Row', 'OK'), 'G_VV1_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_Row_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VV1', 'Row', 'Cancel'), 'G_VV1_Row_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_SetV_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VV1', 'SetV', 'No'), 'G_VV1_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_SetV_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VV1', 'SetV', 'OK'), 'G_VV1_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_SetV_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VV1', 'SetV', 'Cancel'), 'G_VV1_SetV_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_SetOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VV1', 'SetOut', 'No'), 'G_VV1_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VV1', 'SetOut', 'OK'), 'G_VV1_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_SetOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=A/stA/X/3/0', Cell('VV1', 'SetOut', 'Cancel'), 'G_VV1_SetOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'ModOut', 'No'), 'G_VV1_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'ModOut', 'OK'), 'G_VV1_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=A/stA/X/3/0', Cell('VV1', 'ModOut', 'Cancel'), 'G_VV1_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_MkOn_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VV1', 'MkOn', 'No'), 'G_VV1_MkOn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_MkOn_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VV1', 'MkOn', 'OK'), 'G_VV1_MkOn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_MkOn_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VV1', 'MkOn', 'Cancel'), 'G_VV1_MkOn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_MkView_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VV1', 'MkView', 'No'), 'G_VV1_MkView_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_MkView_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VV1', 'MkView', 'OK'), 'G_VV1_MkView_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_MkView_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VV1', 'MkView', 'Cancel'), 'G_VV1_MkView_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_MkOff_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VV1', 'MkOff', 'No'), 'G_VV1_MkOff_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_MkOff_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VV1', 'MkOff', 'OK'), 'G_VV1_MkOff_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_MkOff_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=A/stA/C/5/0', Cell('VV1', 'MkOff', 'Cancel'), 'G_VV1_MkOff_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_MkOff2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VV1', 'MkOff2', 'No'), 'G_VV1_MkOff2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_MkOff2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VV1', 'MkOff2', 'OK'), 'G_VV1_MkOff2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV1_MkOff2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/C/5/0', Cell('VV1', 'MkOff2', 'Cancel'), 'G_VV1_MkOff2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_Row_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VB1', 'Row', 'No'), 'G_VB1_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_Row_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VB1', 'Row', 'OK'), 'G_VB1_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_Row_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VB1', 'Row', 'Cancel'), 'G_VB1_Row_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_SetV_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VB1', 'SetV', 'No'), 'G_VB1_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_SetV_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VB1', 'SetV', 'OK'), 'G_VB1_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_SetV_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VB1', 'SetV', 'Cancel'), 'G_VB1_SetV_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_SetOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VB1', 'SetOut', 'No'), 'G_VB1_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VB1', 'SetOut', 'OK'), 'G_VB1_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_SetOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=A/stA/X/3/0', Cell('VB1', 'SetOut', 'Cancel'), 'G_VB1_SetOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'ModOut', 'No'), 'G_VB1_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'ModOut', 'OK'), 'G_VB1_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=A/stA/X/3/0', Cell('VB1', 'ModOut', 'Cancel'), 'G_VB1_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_MkOn_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VB1', 'MkOn', 'No'), 'G_VB1_MkOn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_MkOn_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VB1', 'MkOn', 'OK'), 'G_VB1_MkOn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_MkOn_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VB1', 'MkOn', 'Cancel'), 'G_VB1_MkOn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_MkView_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VB1', 'MkView', 'No'), 'G_VB1_MkView_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_MkView_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VB1', 'MkView', 'OK'), 'G_VB1_MkView_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_MkView_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VB1', 'MkView', 'Cancel'), 'G_VB1_MkView_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_MkOff_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VB1', 'MkOff', 'No'), 'G_VB1_MkOff_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_MkOff_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VB1', 'MkOff', 'OK'), 'G_VB1_MkOff_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_MkOff_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=A/stA/C/5/0', Cell('VB1', 'MkOff', 'Cancel'), 'G_VB1_MkOff_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_MkOff2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VB1', 'MkOff2', 'No'), 'G_VB1_MkOff2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_MkOff2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VB1', 'MkOff2', 'OK'), 'G_VB1_MkOff2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB1_MkOff2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/C/5/0', Cell('VB1', 'MkOff2', 'Cancel'), 'G_VB1_MkOff2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR0_Row_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR0', 'Row', 'No'), 'G_VR0_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR0_Row_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR0', 'Row', 'OK'), 'G_VR0_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR0_SetV_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR0', 'SetV', 'No'), 'G_VR0_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR0_SetV_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR0', 'SetV', 'OK'), 'G_VR0_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR0_SetOut_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR0', 'SetOut', 'No'), 'G_VR0_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR0_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR0', 'SetOut', 'OK'), 'G_VR0_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR0_ModOut_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VR0', 'ModOut', 'No'), 'G_VR0_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR0_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VR0', 'ModOut', 'OK'), 'G_VR0_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR0_MkOn_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VR0', 'MkOn', 'No'), 'G_VR0_MkOn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR0_MkOn_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VR0', 'MkOn', 'OK'), 'G_VR0_MkOn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR0_MkView_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR0', 'MkView', 'No'), 'G_VR0_MkView_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR0_MkView_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR0', 'MkView', 'OK'), 'G_VR0_MkView_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR0_MkOff_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VR0', 'MkOff', 'No'), 'G_VR0_MkOff_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR0_MkOff_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VR0', 'MkOff', 'OK'), 'G_VR0_MkOff_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR0_MkOff2_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VR0', 'MkOff2', 'No'), 'G_VR0_MkOff2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VR0_MkOff2_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VR0', 'MkOff2', 'OK'), 'G_VR0_MkOff2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV0_Row_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VV0', 'Row', 'No'), 'G_VV0_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV0_Row_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VV0', 'Row', 'OK'), 'G_VV0_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV0_SetV_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VV0', 'SetV', 'No'), 'G_VV0_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV0_SetV_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VV0', 'SetV', 'OK'), 'G_VV0_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV0_SetOut_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VV0', 'SetOut', 'No'), 'G_VV0_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV0_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VV0', 'SetOut', 'OK'), 'G_VV0_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV0_ModOut_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VV0', 'ModOut', 'No'), 'G_VV0_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV0_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VV0', 'ModOut', 'OK'), 'G_VV0_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV0_MkOn_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VV0', 'MkOn', 'No'), 'G_VV0_MkOn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV0_MkOn_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VV0', 'MkOn', 'OK'), 'G_VV0_MkOn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV0_MkView_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VV0', 'MkView', 'No'), 'G_VV0_MkView_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV0_MkView_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VV0', 'MkView', 'OK'), 'G_VV0_MkView_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV0_MkOff_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VV0', 'MkOff', 'No'), 'G_VV0_MkOff_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV0_MkOff_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VV0', 'MkOff', 'OK'), 'G_VV0_MkOff_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV0_MkOff2_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VV0', 'MkOff2', 'No'), 'G_VV0_MkOff2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VV0_MkOff2_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VV0', 'MkOff2', 'OK'), 'G_VV0_MkOff2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB0_Row_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VB0', 'Row', 'No'), 'G_VB0_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB0_Row_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VB0', 'Row', 'OK'), 'G_VB0_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB0_SetV_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VB0', 'SetV', 'No'), 'G_VB0_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB0_SetV_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VB0', 'SetV', 'OK'), 'G_VB0_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB0_SetOut_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VB0', 'SetOut', 'No'), 'G_VB0_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure G_VB0_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VB0', 'SetOut', 'OK'), 'G_VB0_SetOut_OK');
    end;
}
