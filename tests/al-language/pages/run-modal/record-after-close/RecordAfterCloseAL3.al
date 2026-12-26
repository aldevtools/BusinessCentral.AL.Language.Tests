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

codeunit 96417 "RCA L Tests 3"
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
        Pg: Page "RCA L Page";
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
                    Page.RunModal(Page::"RCA L Page", Row);
                    Got := Row;
                end;
            'SR':
                begin
                    Row.Name := 'caller';
                    A := Page.RunModal(Page::"RCA L Page", Row);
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
    procedure Handle(var P: TestPage "RCA L Page")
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
    procedure L_VV0_ModOut2_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VV0', 'ModOut2', 'No'), 'L_VV0_ModOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_ModOut2_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VV0', 'ModOut2', 'OK'), 'L_VV0_ModOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_Del2_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=gone', Cell('VV0', 'Del2', 'No'), 'L_VV0_Del2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_Del2_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=gone', Cell('VV0', 'Del2', 'OK'), 'L_VV0_Del2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_MkOff2_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VV0', 'MkOff2', 'No'), 'L_VV0_MkOff2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VV0_MkOff2_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VV0', 'MkOff2', 'OK'), 'L_VV0_MkOff2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_Row_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VB0', 'Row', 'No'), 'L_VB0_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_Row_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VB0', 'Row', 'OK'), 'L_VB0_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_SetV_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VB0', 'SetV', 'No'), 'L_VB0_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_SetV_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VB0', 'SetV', 'OK'), 'L_VB0_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_SetVSave_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VB0', 'SetVSave', 'No'), 'L_VB0_SetVSave_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_SetVSave_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VB0', 'SetVSave', 'OK'), 'L_VB0_SetVSave_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_SetOut_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VB0', 'SetOut', 'No'), 'L_VB0_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VB0', 'SetOut', 'OK'), 'L_VB0_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_SetOutSave_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=///7/0;db=A/stA/X/3/0', Cell('VB0', 'SetOutSave', 'No'), 'L_VB0_SetOutSave_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_SetOutSave_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=///7/0;db=A/stA/X/3/0', Cell('VB0', 'SetOutSave', 'OK'), 'L_VB0_SetOutSave_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_ModIn_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/db/C/3/0', Cell('VB0', 'ModIn', 'No'), 'L_VB0_ModIn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_ModIn_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/db/C/3/0', Cell('VB0', 'ModIn', 'OK'), 'L_VB0_ModIn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_ModOut_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VB0', 'ModOut', 'No'), 'L_VB0_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VB0', 'ModOut', 'OK'), 'L_VB0_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_Del_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=gone', Cell('VB0', 'Del', 'No'), 'L_VB0_Del_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_Del_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=gone', Cell('VB0', 'Del', 'OK'), 'L_VB0_Del_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_MkOn_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VB0', 'MkOn', 'No'), 'L_VB0_MkOn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_MkOn_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VB0', 'MkOn', 'OK'), 'L_VB0_MkOn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_MkView_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VB0', 'MkView', 'No'), 'L_VB0_MkView_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_MkView_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VB0', 'MkView', 'OK'), 'L_VB0_MkView_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_MkOff_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VB0', 'MkOff', 'No'), 'L_VB0_MkOff_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_MkOff_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VB0', 'MkOff', 'OK'), 'L_VB0_MkOff_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_None_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=///7/0;db=A/stA/C/3/0', Cell('VB0', 'None', 'No'), 'L_VB0_None_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_None_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=///7/0;db=A/stA/C/3/0', Cell('VB0', 'None', 'OK'), 'L_VB0_None_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_SetOut2_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VB0', 'SetOut2', 'No'), 'L_VB0_SetOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_SetOut2_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VB0', 'SetOut2', 'OK'), 'L_VB0_SetOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_SetOutSave2_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VB0', 'SetOutSave2', 'No'), 'L_VB0_SetOutSave2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_SetOutSave2_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VB0', 'SetOutSave2', 'OK'), 'L_VB0_SetOutSave2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_ModOut2_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VB0', 'ModOut2', 'No'), 'L_VB0_ModOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_ModOut2_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VB0', 'ModOut2', 'OK'), 'L_VB0_ModOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_Del2_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=gone', Cell('VB0', 'Del2', 'No'), 'L_VB0_Del2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_Del2_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=gone', Cell('VB0', 'Del2', 'OK'), 'L_VB0_Del2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_MkOff2_No()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VB0', 'MkOff2', 'No'), 'L_VB0_MkOff2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_VB0_MkOff2_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VB0', 'MkOff2', 'OK'), 'L_VB0_MkOff2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_L2_Row_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('L2', 'Row', 'No'), 'L_L2_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_L2_Row_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('L2', 'Row', 'OK'), 'L_L2_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_L2_Row_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('L2', 'Row', 'Cancel'), 'L_L2_Row_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_L2_SetOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('L2', 'SetOut', 'No'), 'L_L2_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_L2_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('L2', 'SetOut', 'OK'), 'L_L2_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_L2_SetOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=A/stA/X/3/0', Cell('L2', 'SetOut', 'Cancel'), 'L_L2_SetOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_L2_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('L2', 'ModOut', 'No'), 'L_L2_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_L2_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('L2', 'ModOut', 'OK'), 'L_L2_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_L2_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=A/stA/X/3/0', Cell('L2', 'ModOut', 'Cancel'), 'L_L2_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_L2_Del_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=gone', Cell('L2', 'Del', 'No'), 'L_L2_Del_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_L2_Del_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=gone', Cell('L2', 'Del', 'OK'), 'L_L2_Del_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_L2_Del_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=gone', Cell('L2', 'Del', 'Cancel'), 'L_L2_Del_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_L2_ModOut2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('L2', 'ModOut2', 'No'), 'L_L2_ModOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_L2_ModOut2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('L2', 'ModOut2', 'OK'), 'L_L2_ModOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_L2_ModOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('L2', 'ModOut2', 'Cancel'), 'L_L2_ModOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_K2_Row_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('K2', 'Row', 'No'), 'L_K2_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_K2_Row_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('K2', 'Row', 'OK'), 'L_K2_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_K2_Row_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('K2', 'Row', 'Cancel'), 'L_K2_Row_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_K2_SetOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('K2', 'SetOut', 'No'), 'L_K2_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_K2_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('K2', 'SetOut', 'OK'), 'L_K2_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_K2_SetOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=A/stA/X/3/0', Cell('K2', 'SetOut', 'Cancel'), 'L_K2_SetOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_K2_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('K2', 'ModOut', 'No'), 'L_K2_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_K2_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('K2', 'ModOut', 'OK'), 'L_K2_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_K2_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=A/stA/X/3/0', Cell('K2', 'ModOut', 'Cancel'), 'L_K2_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_K2_Del_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=gone', Cell('K2', 'Del', 'No'), 'L_K2_Del_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_K2_Del_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=gone', Cell('K2', 'Del', 'OK'), 'L_K2_Del_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_K2_Del_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=gone', Cell('K2', 'Del', 'Cancel'), 'L_K2_Del_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_K2_ModOut2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('K2', 'ModOut2', 'No'), 'L_K2_ModOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_K2_ModOut2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('K2', 'ModOut2', 'OK'), 'L_K2_ModOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_K2_ModOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('K2', 'ModOut2', 'Cancel'), 'L_K2_ModOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_C2_Row_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('C2', 'Row', 'No'), 'L_C2_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_C2_Row_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('C2', 'Row', 'OK'), 'L_C2_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_C2_Row_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('C2', 'Row', 'Cancel'), 'L_C2_Row_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_C2_SetOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('C2', 'SetOut', 'No'), 'L_C2_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_C2_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('C2', 'SetOut', 'OK'), 'L_C2_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_C2_SetOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=A/stA/X/3/0', Cell('C2', 'SetOut', 'Cancel'), 'L_C2_SetOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_C2_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('C2', 'ModOut', 'No'), 'L_C2_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_C2_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('C2', 'ModOut', 'OK'), 'L_C2_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_C2_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=A/stA/X/3/0', Cell('C2', 'ModOut', 'Cancel'), 'L_C2_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_C2_Del_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=gone', Cell('C2', 'Del', 'No'), 'L_C2_Del_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_C2_Del_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=gone', Cell('C2', 'Del', 'OK'), 'L_C2_Del_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_C2_Del_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=gone', Cell('C2', 'Del', 'Cancel'), 'L_C2_Del_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_C2_ModOut2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('C2', 'ModOut2', 'No'), 'L_C2_ModOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_C2_ModOut2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('C2', 'ModOut2', 'OK'), 'L_C2_ModOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_C2_ModOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('C2', 'ModOut2', 'Cancel'), 'L_C2_ModOut2_Cancel');
    end;
}
