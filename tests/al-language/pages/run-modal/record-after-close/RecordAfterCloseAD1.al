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

codeunit 96406 "RCA D Tests 1"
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
        Pg: Page "RCA D Page";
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
                    Page.RunModal(Page::"RCA D Page", Row);
                    Got := Row;
                end;
            'SR':
                begin
                    Row.Name := 'caller';
                    A := Page.RunModal(Page::"RCA D Page", Row);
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
    procedure Handle(var P: TestPage "RCA D Page")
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
    procedure D_ST_Row_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/3/0', Cell('ST', 'Row', 'No'), 'D_ST_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_Row_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/3/0', Cell('ST', 'Row', 'OK'), 'D_ST_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_Row_Cancel()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/3/0', Cell('ST', 'Row', 'Cancel'), 'D_ST_Row_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_SetV_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/typed/C/3/0', Cell('ST', 'SetV', 'No'), 'D_ST_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_SetV_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/typed/C/3/0', Cell('ST', 'SetV', 'OK'), 'D_ST_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_SetV_Cancel()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/typed/C/3/0', Cell('ST', 'SetV', 'Cancel'), 'D_ST_SetV_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_SetVSave_No()
    begin
        asserterror Cell('ST', 'SetVSave', 'No');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_SetVSave_OK()
    begin
        asserterror Cell('ST', 'SetVSave', 'OK');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_SetVSave_Cancel()
    begin
        asserterror Cell('ST', 'SetVSave', 'Cancel');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_SetOut_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'SetOut', 'No'), 'D_ST_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'SetOut', 'OK'), 'D_ST_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_SetOut_Cancel()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'SetOut', 'Cancel'), 'D_ST_SetOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_SetOutSave_No()
    begin
        asserterror Cell('ST', 'SetOutSave', 'No');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_SetOutSave_OK()
    begin
        asserterror Cell('ST', 'SetOutSave', 'OK');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_SetOutSave_Cancel()
    begin
        asserterror Cell('ST', 'SetOutSave', 'Cancel');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_ModIn_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/db/C/3/0', Cell('ST', 'ModIn', 'No'), 'D_ST_ModIn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_ModIn_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/db/C/3/0', Cell('ST', 'ModIn', 'OK'), 'D_ST_ModIn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_ModIn_Cancel()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/db/C/3/0', Cell('ST', 'ModIn', 'Cancel'), 'D_ST_ModIn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_ModOut_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'ModOut', 'No'), 'D_ST_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'ModOut', 'OK'), 'D_ST_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'ModOut', 'Cancel'), 'D_ST_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_Del_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=gone', Cell('ST', 'Del', 'No'), 'D_ST_Del_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_Del_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=gone', Cell('ST', 'Del', 'OK'), 'D_ST_Del_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_Del_Cancel()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=gone', Cell('ST', 'Del', 'Cancel'), 'D_ST_Del_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_MkOn_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/3/1', Cell('ST', 'MkOn', 'No'), 'D_ST_MkOn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_MkOn_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/3/1', Cell('ST', 'MkOn', 'OK'), 'D_ST_MkOn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_MkOn_Cancel()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/3/1', Cell('ST', 'MkOn', 'Cancel'), 'D_ST_MkOn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_MkView_No()
    begin
        asserterror Cell('ST', 'MkView', 'No');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_MkView_OK()
    begin
        asserterror Cell('ST', 'MkView', 'OK');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_MkView_Cancel()
    begin
        asserterror Cell('ST', 'MkView', 'Cancel');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_MkOff_No()
    begin
        asserterror Cell('ST', 'MkOff', 'No');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_MkOff_OK()
    begin
        asserterror Cell('ST', 'MkOff', 'OK');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_MkOff_Cancel()
    begin
        asserterror Cell('ST', 'MkOff', 'Cancel');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_None_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/3/0', Cell('ST', 'None', 'No'), 'D_ST_None_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_None_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/3/0', Cell('ST', 'None', 'OK'), 'D_ST_None_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_None_Cancel()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/3/0', Cell('ST', 'None', 'Cancel'), 'D_ST_None_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_SetOut2_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'SetOut2', 'No'), 'D_ST_SetOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_SetOut2_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'SetOut2', 'OK'), 'D_ST_SetOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_SetOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'SetOut2', 'Cancel'), 'D_ST_SetOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_SetOutSave2_No()
    begin
        asserterror Cell('ST', 'SetOutSave2', 'No');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_SetOutSave2_OK()
    begin
        asserterror Cell('ST', 'SetOutSave2', 'OK');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_SetOutSave2_Cancel()
    begin
        asserterror Cell('ST', 'SetOutSave2', 'Cancel');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_ModOut2_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'ModOut2', 'No'), 'D_ST_ModOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_ModOut2_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'ModOut2', 'OK'), 'D_ST_ModOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_ModOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'ModOut2', 'Cancel'), 'D_ST_ModOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_Del2_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=gone', Cell('ST', 'Del2', 'No'), 'D_ST_Del2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_Del2_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=gone', Cell('ST', 'Del2', 'OK'), 'D_ST_Del2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_Del2_Cancel()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=gone', Cell('ST', 'Del2', 'Cancel'), 'D_ST_Del2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_MkOff2_No()
    begin
        asserterror Cell('ST', 'MkOff2', 'No');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_MkOff2_OK()
    begin
        asserterror Cell('ST', 'MkOff2', 'OK');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_ST_MkOff2_Cancel()
    begin
        asserterror Cell('ST', 'MkOff2', 'Cancel');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_Row_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('SR', 'Row', 'No'), 'D_SR_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_Row_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('SR', 'Row', 'OK'), 'D_SR_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_Row_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('SR', 'Row', 'Cancel'), 'D_SR_Row_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_SetV_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('SR', 'SetV', 'No'), 'D_SR_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_SetV_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('SR', 'SetV', 'OK'), 'D_SR_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_SetV_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('SR', 'SetV', 'Cancel'), 'D_SR_SetV_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_SetVSave_No()
    begin
        asserterror Cell('SR', 'SetVSave', 'No');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_SetVSave_OK()
    begin
        asserterror Cell('SR', 'SetVSave', 'OK');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_SetVSave_Cancel()
    begin
        asserterror Cell('SR', 'SetVSave', 'Cancel');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_SetOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('SR', 'SetOut', 'No'), 'D_SR_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('SR', 'SetOut', 'OK'), 'D_SR_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_SetOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=A/stA/X/3/0', Cell('SR', 'SetOut', 'Cancel'), 'D_SR_SetOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_SetOutSave_No()
    begin
        asserterror Cell('SR', 'SetOutSave', 'No');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_SetOutSave_OK()
    begin
        asserterror Cell('SR', 'SetOutSave', 'OK');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_SetOutSave_Cancel()
    begin
        asserterror Cell('SR', 'SetOutSave', 'Cancel');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_ModIn_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/db/C/3/0', Cell('SR', 'ModIn', 'No'), 'D_SR_ModIn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_ModIn_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/db/C/3/0', Cell('SR', 'ModIn', 'OK'), 'D_SR_ModIn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_ModIn_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/db/C/3/0;db=A/db/C/3/0', Cell('SR', 'ModIn', 'Cancel'), 'D_SR_ModIn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('SR', 'ModOut', 'No'), 'D_SR_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('SR', 'ModOut', 'OK'), 'D_SR_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=A/stA/X/3/0', Cell('SR', 'ModOut', 'Cancel'), 'D_SR_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_Del_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=gone', Cell('SR', 'Del', 'No'), 'D_SR_Del_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_Del_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=gone', Cell('SR', 'Del', 'OK'), 'D_SR_Del_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_Del_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=gone', Cell('SR', 'Del', 'Cancel'), 'D_SR_Del_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_MkOn_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('SR', 'MkOn', 'No'), 'D_SR_MkOn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_MkOn_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('SR', 'MkOn', 'OK'), 'D_SR_MkOn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_MkOn_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('SR', 'MkOn', 'Cancel'), 'D_SR_MkOn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_MkView_No()
    begin
        asserterror Cell('SR', 'MkView', 'No');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_MkView_OK()
    begin
        asserterror Cell('SR', 'MkView', 'OK');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_MkView_Cancel()
    begin
        asserterror Cell('SR', 'MkView', 'Cancel');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_MkOff_No()
    begin
        asserterror Cell('SR', 'MkOff', 'No');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_MkOff_OK()
    begin
        asserterror Cell('SR', 'MkOff', 'OK');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_MkOff_Cancel()
    begin
        asserterror Cell('SR', 'MkOff', 'Cancel');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_None_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/C/3/0', Cell('SR', 'None', 'No'), 'D_SR_None_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_None_OK()
    begin
        asserterror Cell('SR', 'None', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_None_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/C/3/0', Cell('SR', 'None', 'Cancel'), 'D_SR_None_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_SetOut2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('SR', 'SetOut2', 'No'), 'D_SR_SetOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_SetOut2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('SR', 'SetOut2', 'OK'), 'D_SR_SetOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_SetOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('SR', 'SetOut2', 'Cancel'), 'D_SR_SetOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_SetOutSave2_No()
    begin
        asserterror Cell('SR', 'SetOutSave2', 'No');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_SetOutSave2_OK()
    begin
        asserterror Cell('SR', 'SetOutSave2', 'OK');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_SetOutSave2_Cancel()
    begin
        asserterror Cell('SR', 'SetOutSave2', 'Cancel');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_ModOut2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('SR', 'ModOut2', 'No'), 'D_SR_ModOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_ModOut2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('SR', 'ModOut2', 'OK'), 'D_SR_ModOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_ModOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('SR', 'ModOut2', 'Cancel'), 'D_SR_ModOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_Del2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=gone', Cell('SR', 'Del2', 'No'), 'D_SR_Del2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_Del2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=gone', Cell('SR', 'Del2', 'OK'), 'D_SR_Del2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_Del2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=gone', Cell('SR', 'Del2', 'Cancel'), 'D_SR_Del2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_MkOff2_No()
    begin
        asserterror Cell('SR', 'MkOff2', 'No');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_MkOff2_OK()
    begin
        asserterror Cell('SR', 'MkOff2', 'OK');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_SR_MkOff2_Cancel()
    begin
        asserterror Cell('SR', 'MkOff2', 'Cancel');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_Row_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR1', 'Row', 'No'), 'D_VR1_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_Row_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR1', 'Row', 'OK'), 'D_VR1_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_Row_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR1', 'Row', 'Cancel'), 'D_VR1_Row_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_SetV_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR1', 'SetV', 'No'), 'D_VR1_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_SetV_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR1', 'SetV', 'OK'), 'D_VR1_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_SetV_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR1', 'SetV', 'Cancel'), 'D_VR1_SetV_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_SetVSave_No()
    begin
        asserterror Cell('VR1', 'SetVSave', 'No');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_SetVSave_OK()
    begin
        asserterror Cell('VR1', 'SetVSave', 'OK');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_SetVSave_Cancel()
    begin
        asserterror Cell('VR1', 'SetVSave', 'Cancel');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_SetOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOut', 'No'), 'D_VR1_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOut', 'OK'), 'D_VR1_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_SetOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOut', 'Cancel'), 'D_VR1_SetOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_SetOutSave_No()
    begin
        asserterror Cell('VR1', 'SetOutSave', 'No');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_SetOutSave_OK()
    begin
        asserterror Cell('VR1', 'SetOutSave', 'OK');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_SetOutSave_Cancel()
    begin
        asserterror Cell('VR1', 'SetOutSave', 'Cancel');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_ModIn_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/db/C/3/0', Cell('VR1', 'ModIn', 'No'), 'D_VR1_ModIn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_ModIn_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/db/C/3/0', Cell('VR1', 'ModIn', 'OK'), 'D_VR1_ModIn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_ModIn_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/db/C/3/0;db=A/db/C/3/0', Cell('VR1', 'ModIn', 'Cancel'), 'D_VR1_ModIn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOut', 'No'), 'D_VR1_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOut', 'OK'), 'D_VR1_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOut', 'Cancel'), 'D_VR1_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_Del_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=gone', Cell('VR1', 'Del', 'No'), 'D_VR1_Del_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_Del_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=gone', Cell('VR1', 'Del', 'OK'), 'D_VR1_Del_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_Del_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=gone', Cell('VR1', 'Del', 'Cancel'), 'D_VR1_Del_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_MkOn_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VR1', 'MkOn', 'No'), 'D_VR1_MkOn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_MkOn_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VR1', 'MkOn', 'OK'), 'D_VR1_MkOn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_MkOn_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VR1', 'MkOn', 'Cancel'), 'D_VR1_MkOn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_MkView_No()
    begin
        asserterror Cell('VR1', 'MkView', 'No');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_MkView_OK()
    begin
        asserterror Cell('VR1', 'MkView', 'OK');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_MkView_Cancel()
    begin
        asserterror Cell('VR1', 'MkView', 'Cancel');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_MkOff_No()
    begin
        asserterror Cell('VR1', 'MkOff', 'No');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_MkOff_OK()
    begin
        asserterror Cell('VR1', 'MkOff', 'OK');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_MkOff_Cancel()
    begin
        asserterror Cell('VR1', 'MkOff', 'Cancel');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_None_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR1', 'None', 'No'), 'D_VR1_None_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_None_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR1', 'None', 'OK'), 'D_VR1_None_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_None_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR1', 'None', 'Cancel'), 'D_VR1_None_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_SetOut2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOut2', 'No'), 'D_VR1_SetOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_SetOut2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOut2', 'OK'), 'D_VR1_SetOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_SetOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOut2', 'Cancel'), 'D_VR1_SetOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_SetOutSave2_No()
    begin
        asserterror Cell('VR1', 'SetOutSave2', 'No');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_SetOutSave2_OK()
    begin
        asserterror Cell('VR1', 'SetOutSave2', 'OK');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_SetOutSave2_Cancel()
    begin
        asserterror Cell('VR1', 'SetOutSave2', 'Cancel');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_ModOut2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOut2', 'No'), 'D_VR1_ModOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_ModOut2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOut2', 'OK'), 'D_VR1_ModOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_ModOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOut2', 'Cancel'), 'D_VR1_ModOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_Del2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=gone', Cell('VR1', 'Del2', 'No'), 'D_VR1_Del2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_Del2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=gone', Cell('VR1', 'Del2', 'OK'), 'D_VR1_Del2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_Del2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=gone', Cell('VR1', 'Del2', 'Cancel'), 'D_VR1_Del2_Cancel');
    end;
}
