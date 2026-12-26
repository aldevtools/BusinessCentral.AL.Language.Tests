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

codeunit 96418 "RCA W Tests 1"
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
        Pg: Page "RCA W Page";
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
                    Page.RunModal(Page::"RCA W Page", Row);
                    Got := Row;
                end;
            'SR':
                begin
                    Row.Name := 'caller';
                    A := Page.RunModal(Page::"RCA W Page", Row);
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
    procedure Handle(var P: TestPage "RCA W Page")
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
    procedure W_ST_Row_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/3/0', Cell('ST', 'Row', 'No'), 'W_ST_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_Row_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/3/0', Cell('ST', 'Row', 'OK'), 'W_ST_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_SetV_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/typed/C/3/0', Cell('ST', 'SetV', 'No'), 'W_ST_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_SetV_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/typed/C/3/0', Cell('ST', 'SetV', 'OK'), 'W_ST_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_SetVSave_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/typed/C/3/0', Cell('ST', 'SetVSave', 'No'), 'W_ST_SetVSave_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_SetVSave_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/typed/C/3/0', Cell('ST', 'SetVSave', 'OK'), 'W_ST_SetVSave_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_SetOut_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'SetOut', 'No'), 'W_ST_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'SetOut', 'OK'), 'W_ST_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_SetOutSave_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'SetOutSave', 'No'), 'W_ST_SetOutSave_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_SetOutSave_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'SetOutSave', 'OK'), 'W_ST_SetOutSave_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_ModIn_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/db/C/3/0', Cell('ST', 'ModIn', 'No'), 'W_ST_ModIn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_ModIn_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/db/C/3/0', Cell('ST', 'ModIn', 'OK'), 'W_ST_ModIn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_ModOut_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'ModOut', 'No'), 'W_ST_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'ModOut', 'OK'), 'W_ST_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_Del_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=gone', Cell('ST', 'Del', 'No'), 'W_ST_Del_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_Del_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=gone', Cell('ST', 'Del', 'OK'), 'W_ST_Del_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_MkOn_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/3/1', Cell('ST', 'MkOn', 'No'), 'W_ST_MkOn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_MkOn_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/3/1', Cell('ST', 'MkOn', 'OK'), 'W_ST_MkOn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_MkView_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/typed/C/3/0', Cell('ST', 'MkView', 'No'), 'W_ST_MkView_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_MkView_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/typed/C/3/0', Cell('ST', 'MkView', 'OK'), 'W_ST_MkView_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_MkOff_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/5/0', Cell('ST', 'MkOff', 'No'), 'W_ST_MkOff_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_MkOff_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/5/0', Cell('ST', 'MkOff', 'OK'), 'W_ST_MkOff_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_None_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/3/0', Cell('ST', 'None', 'No'), 'W_ST_None_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_None_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/3/0', Cell('ST', 'None', 'OK'), 'W_ST_None_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_SetOut2_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'SetOut2', 'No'), 'W_ST_SetOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_SetOut2_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'SetOut2', 'OK'), 'W_ST_SetOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_SetOutSave2_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'SetOutSave2', 'No'), 'W_ST_SetOutSave2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_SetOutSave2_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'SetOutSave2', 'OK'), 'W_ST_SetOutSave2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_ModOut2_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'ModOut2', 'No'), 'W_ST_ModOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_ModOut2_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/X/3/0', Cell('ST', 'ModOut2', 'OK'), 'W_ST_ModOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_Del2_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=gone', Cell('ST', 'Del2', 'No'), 'W_ST_Del2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_Del2_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=gone', Cell('ST', 'Del2', 'OK'), 'W_ST_Del2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_MkOff2_No()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/5/0', Cell('ST', 'MkOff2', 'No'), 'W_ST_MkOff2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_ST_MkOff2_OK()
    begin
        Assert.AreEqual('OBS a=-;rec=A/caller/C/3/0;db=A/stA/C/5/0', Cell('ST', 'MkOff2', 'OK'), 'W_ST_MkOff2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_Row_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('SR', 'Row', 'No'), 'W_SR_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_Row_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('SR', 'Row', 'OK'), 'W_SR_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_Row_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('SR', 'Row', 'Cancel'), 'W_SR_Row_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_SetV_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('SR', 'SetV', 'No'), 'W_SR_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_SetV_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('SR', 'SetV', 'OK'), 'W_SR_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_SetV_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('SR', 'SetV', 'Cancel'), 'W_SR_SetV_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_SetVSave_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('SR', 'SetVSave', 'No'), 'W_SR_SetVSave_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_SetVSave_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('SR', 'SetVSave', 'OK'), 'W_SR_SetVSave_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_SetVSave_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('SR', 'SetVSave', 'Cancel'), 'W_SR_SetVSave_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_SetOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('SR', 'SetOut', 'No'), 'W_SR_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('SR', 'SetOut', 'OK'), 'W_SR_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_SetOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('SR', 'SetOut', 'Cancel'), 'W_SR_SetOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_SetOutSave_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('SR', 'SetOutSave', 'No'), 'W_SR_SetOutSave_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_SetOutSave_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=///7/0;db=A/stA/X/3/0', Cell('SR', 'SetOutSave', 'OK'), 'W_SR_SetOutSave_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_SetOutSave_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('SR', 'SetOutSave', 'Cancel'), 'W_SR_SetOutSave_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_ModIn_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/db/C/3/0', Cell('SR', 'ModIn', 'No'), 'W_SR_ModIn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_ModIn_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/db/C/3/0', Cell('SR', 'ModIn', 'OK'), 'W_SR_ModIn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_ModIn_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/db/C/3/0;db=A/db/C/3/0', Cell('SR', 'ModIn', 'Cancel'), 'W_SR_ModIn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('SR', 'ModOut', 'No'), 'W_SR_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('SR', 'ModOut', 'OK'), 'W_SR_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('SR', 'ModOut', 'Cancel'), 'W_SR_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_Del_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=gone', Cell('SR', 'Del', 'No'), 'W_SR_Del_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_Del_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=gone', Cell('SR', 'Del', 'OK'), 'W_SR_Del_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_Del_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=gone', Cell('SR', 'Del', 'Cancel'), 'W_SR_Del_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_MkOn_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('SR', 'MkOn', 'No'), 'W_SR_MkOn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_MkOn_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('SR', 'MkOn', 'OK'), 'W_SR_MkOn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_MkOn_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('SR', 'MkOn', 'Cancel'), 'W_SR_MkOn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_MkView_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('SR', 'MkView', 'No'), 'W_SR_MkView_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_MkView_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('SR', 'MkView', 'OK'), 'W_SR_MkView_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_MkView_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('SR', 'MkView', 'Cancel'), 'W_SR_MkView_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_MkOff_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('SR', 'MkOff', 'No'), 'W_SR_MkOff_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_MkOff_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('SR', 'MkOff', 'OK'), 'W_SR_MkOff_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_MkOff_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/C/5/0', Cell('SR', 'MkOff', 'Cancel'), 'W_SR_MkOff_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_None_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/C/3/0', Cell('SR', 'None', 'No'), 'W_SR_None_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_None_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=///7/0;db=A/stA/C/3/0', Cell('SR', 'None', 'OK'), 'W_SR_None_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_None_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/C/3/0', Cell('SR', 'None', 'Cancel'), 'W_SR_None_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_SetOut2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('SR', 'SetOut2', 'No'), 'W_SR_SetOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_SetOut2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('SR', 'SetOut2', 'OK'), 'W_SR_SetOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_SetOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('SR', 'SetOut2', 'Cancel'), 'W_SR_SetOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_SetOutSave2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('SR', 'SetOutSave2', 'No'), 'W_SR_SetOutSave2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_SetOutSave2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('SR', 'SetOutSave2', 'OK'), 'W_SR_SetOutSave2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_SetOutSave2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('SR', 'SetOutSave2', 'Cancel'), 'W_SR_SetOutSave2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_ModOut2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('SR', 'ModOut2', 'No'), 'W_SR_ModOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_ModOut2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('SR', 'ModOut2', 'OK'), 'W_SR_ModOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_ModOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/X/3/0', Cell('SR', 'ModOut2', 'Cancel'), 'W_SR_ModOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_Del2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=gone', Cell('SR', 'Del2', 'No'), 'W_SR_Del2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_Del2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=gone', Cell('SR', 'Del2', 'OK'), 'W_SR_Del2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_Del2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=gone', Cell('SR', 'Del2', 'Cancel'), 'W_SR_Del2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_MkOff2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('SR', 'MkOff2', 'No'), 'W_SR_MkOff2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_MkOff2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('SR', 'MkOff2', 'OK'), 'W_SR_MkOff2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_SR_MkOff2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/C/5/0', Cell('SR', 'MkOff2', 'Cancel'), 'W_SR_MkOff2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_Row_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR1', 'Row', 'No'), 'W_VR1_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_Row_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR1', 'Row', 'OK'), 'W_VR1_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_Row_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR1', 'Row', 'Cancel'), 'W_VR1_Row_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_SetV_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR1', 'SetV', 'No'), 'W_VR1_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_SetV_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR1', 'SetV', 'OK'), 'W_VR1_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_SetV_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR1', 'SetV', 'Cancel'), 'W_VR1_SetV_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_SetVSave_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR1', 'SetVSave', 'No'), 'W_VR1_SetVSave_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_SetVSave_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR1', 'SetVSave', 'OK'), 'W_VR1_SetVSave_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_SetVSave_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR1', 'SetVSave', 'Cancel'), 'W_VR1_SetVSave_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_SetOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOut', 'No'), 'W_VR1_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOut', 'OK'), 'W_VR1_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_SetOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOut', 'Cancel'), 'W_VR1_SetOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_SetOutSave_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOutSave', 'No'), 'W_VR1_SetOutSave_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_SetOutSave_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOutSave', 'OK'), 'W_VR1_SetOutSave_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_SetOutSave_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOutSave', 'Cancel'), 'W_VR1_SetOutSave_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_ModIn_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/db/C/3/0', Cell('VR1', 'ModIn', 'No'), 'W_VR1_ModIn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_ModIn_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/db/C/3/0', Cell('VR1', 'ModIn', 'OK'), 'W_VR1_ModIn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_ModIn_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/db/C/3/0;db=A/db/C/3/0', Cell('VR1', 'ModIn', 'Cancel'), 'W_VR1_ModIn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOut', 'No'), 'W_VR1_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOut', 'OK'), 'W_VR1_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOut', 'Cancel'), 'W_VR1_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_Del_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=gone', Cell('VR1', 'Del', 'No'), 'W_VR1_Del_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_Del_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=gone', Cell('VR1', 'Del', 'OK'), 'W_VR1_Del_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_Del_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=Z/stZ/Z/3/0;db=gone', Cell('VR1', 'Del', 'Cancel'), 'W_VR1_Del_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_MkOn_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VR1', 'MkOn', 'No'), 'W_VR1_MkOn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_MkOn_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VR1', 'MkOn', 'OK'), 'W_VR1_MkOn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_MkOn_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VR1', 'MkOn', 'Cancel'), 'W_VR1_MkOn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_MkView_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR1', 'MkView', 'No'), 'W_VR1_MkView_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_MkView_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR1', 'MkView', 'OK'), 'W_VR1_MkView_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_MkView_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR1', 'MkView', 'Cancel'), 'W_VR1_MkView_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_MkOff_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VR1', 'MkOff', 'No'), 'W_VR1_MkOff_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_MkOff_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VR1', 'MkOff', 'OK'), 'W_VR1_MkOff_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_MkOff_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=Z/stZ/Z/3/0;db=A/stA/C/5/0', Cell('VR1', 'MkOff', 'Cancel'), 'W_VR1_MkOff_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_None_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR1', 'None', 'No'), 'W_VR1_None_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_None_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR1', 'None', 'OK'), 'W_VR1_None_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_None_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR1', 'None', 'Cancel'), 'W_VR1_None_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_SetOut2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOut2', 'No'), 'W_VR1_SetOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_SetOut2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOut2', 'OK'), 'W_VR1_SetOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_SetOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOut2', 'Cancel'), 'W_VR1_SetOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_SetOutSave2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOutSave2', 'No'), 'W_VR1_SetOutSave2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_SetOutSave2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOutSave2', 'OK'), 'W_VR1_SetOutSave2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_SetOutSave2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'SetOutSave2', 'Cancel'), 'W_VR1_SetOutSave2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_ModOut2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOut2', 'No'), 'W_VR1_ModOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_ModOut2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOut2', 'OK'), 'W_VR1_ModOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_ModOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR1', 'ModOut2', 'Cancel'), 'W_VR1_ModOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_Del2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=gone', Cell('VR1', 'Del2', 'No'), 'W_VR1_Del2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_Del2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=gone', Cell('VR1', 'Del2', 'OK'), 'W_VR1_Del2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_Del2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=gone', Cell('VR1', 'Del2', 'Cancel'), 'W_VR1_Del2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_MkOff2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VR1', 'MkOff2', 'No'), 'W_VR1_MkOff2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_MkOff2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/5/0;db=A/stA/C/5/0', Cell('VR1', 'MkOff2', 'OK'), 'W_VR1_MkOff2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VR1_MkOff2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=B/stB/C/3/0;db=A/stA/C/5/0', Cell('VR1', 'MkOff2', 'Cancel'), 'W_VR1_MkOff2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VV1_Row_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VV1', 'Row', 'No'), 'W_VV1_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VV1_Row_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VV1', 'Row', 'OK'), 'W_VV1_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VV1_Row_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VV1', 'Row', 'Cancel'), 'W_VV1_Row_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VV1_SetV_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VV1', 'SetV', 'No'), 'W_VV1_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VV1_SetV_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VV1', 'SetV', 'OK'), 'W_VV1_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VV1_SetV_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VV1', 'SetV', 'Cancel'), 'W_VV1_SetV_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VV1_SetVSave_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VV1', 'SetVSave', 'No'), 'W_VV1_SetVSave_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VV1_SetVSave_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VV1', 'SetVSave', 'OK'), 'W_VV1_SetVSave_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VV1_SetVSave_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VV1', 'SetVSave', 'Cancel'), 'W_VV1_SetVSave_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VV1_SetOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VV1', 'SetOut', 'No'), 'W_VV1_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VV1_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VV1', 'SetOut', 'OK'), 'W_VV1_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VV1_SetOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VV1', 'SetOut', 'Cancel'), 'W_VV1_SetOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VV1_SetOutSave_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/X/3/0', Cell('VV1', 'SetOutSave', 'No'), 'W_VV1_SetOutSave_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure W_VV1_SetOutSave_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=///7/0;db=A/stA/X/3/0', Cell('VV1', 'SetOutSave', 'OK'), 'W_VV1_SetOutSave_OK');
    end;
}
