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

codeunit 96408 "RCA D Tests 2"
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
    procedure D_VR1_MkOff2_No()
    begin
        asserterror Cell('VR1', 'MkOff2', 'No');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_MkOff2_OK()
    begin
        asserterror Cell('VR1', 'MkOff2', 'OK');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR1_MkOff2_Cancel()
    begin
        asserterror Cell('VR1', 'MkOff2', 'Cancel');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_Row_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VV1', 'Row', 'No'), 'D_VV1_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_Row_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VV1', 'Row', 'OK'), 'D_VV1_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_Row_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VV1', 'Row', 'Cancel'), 'D_VV1_Row_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_SetV_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VV1', 'SetV', 'No'), 'D_VV1_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_SetV_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VV1', 'SetV', 'OK'), 'D_VV1_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_SetV_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VV1', 'SetV', 'Cancel'), 'D_VV1_SetV_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_SetVSave_No()
    begin
        asserterror Cell('VV1', 'SetVSave', 'No');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_SetVSave_OK()
    begin
        asserterror Cell('VV1', 'SetVSave', 'OK');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_SetVSave_Cancel()
    begin
        asserterror Cell('VV1', 'SetVSave', 'Cancel');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_SetOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VV1', 'SetOut', 'No'), 'D_VV1_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VV1', 'SetOut', 'OK'), 'D_VV1_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_SetOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=A/stA/X/3/0', Cell('VV1', 'SetOut', 'Cancel'), 'D_VV1_SetOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_SetOutSave_No()
    begin
        asserterror Cell('VV1', 'SetOutSave', 'No');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_SetOutSave_OK()
    begin
        asserterror Cell('VV1', 'SetOutSave', 'OK');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_SetOutSave_Cancel()
    begin
        asserterror Cell('VV1', 'SetOutSave', 'Cancel');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_ModIn_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/db/C/3/0', Cell('VV1', 'ModIn', 'No'), 'D_VV1_ModIn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_ModIn_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/db/C/3/0', Cell('VV1', 'ModIn', 'OK'), 'D_VV1_ModIn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_ModIn_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/db/C/3/0;db=A/db/C/3/0', Cell('VV1', 'ModIn', 'Cancel'), 'D_VV1_ModIn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'ModOut', 'No'), 'D_VV1_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'ModOut', 'OK'), 'D_VV1_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=A/stA/X/3/0', Cell('VV1', 'ModOut', 'Cancel'), 'D_VV1_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_Del_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=gone', Cell('VV1', 'Del', 'No'), 'D_VV1_Del_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_Del_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=gone', Cell('VV1', 'Del', 'OK'), 'D_VV1_Del_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_Del_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=gone', Cell('VV1', 'Del', 'Cancel'), 'D_VV1_Del_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_MkOn_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VV1', 'MkOn', 'No'), 'D_VV1_MkOn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_MkOn_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VV1', 'MkOn', 'OK'), 'D_VV1_MkOn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_MkOn_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VV1', 'MkOn', 'Cancel'), 'D_VV1_MkOn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_MkView_No()
    begin
        asserterror Cell('VV1', 'MkView', 'No');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_MkView_OK()
    begin
        asserterror Cell('VV1', 'MkView', 'OK');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_MkView_Cancel()
    begin
        asserterror Cell('VV1', 'MkView', 'Cancel');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_MkOff_No()
    begin
        asserterror Cell('VV1', 'MkOff', 'No');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_MkOff_OK()
    begin
        asserterror Cell('VV1', 'MkOff', 'OK');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_MkOff_Cancel()
    begin
        asserterror Cell('VV1', 'MkOff', 'Cancel');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_None_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/C/3/0', Cell('VV1', 'None', 'No'), 'D_VV1_None_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_None_OK()
    begin
        asserterror Cell('VV1', 'None', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_None_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/C/3/0', Cell('VV1', 'None', 'Cancel'), 'D_VV1_None_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_SetOut2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VV1', 'SetOut2', 'No'), 'D_VV1_SetOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_SetOut2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VV1', 'SetOut2', 'OK'), 'D_VV1_SetOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_SetOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VV1', 'SetOut2', 'Cancel'), 'D_VV1_SetOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_SetOutSave2_No()
    begin
        asserterror Cell('VV1', 'SetOutSave2', 'No');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_SetOutSave2_OK()
    begin
        asserterror Cell('VV1', 'SetOutSave2', 'OK');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_SetOutSave2_Cancel()
    begin
        asserterror Cell('VV1', 'SetOutSave2', 'Cancel');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_ModOut2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'ModOut2', 'No'), 'D_VV1_ModOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_ModOut2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'ModOut2', 'OK'), 'D_VV1_ModOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_ModOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VV1', 'ModOut2', 'Cancel'), 'D_VV1_ModOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_Del2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=gone', Cell('VV1', 'Del2', 'No'), 'D_VV1_Del2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_Del2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=gone', Cell('VV1', 'Del2', 'OK'), 'D_VV1_Del2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_Del2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=gone', Cell('VV1', 'Del2', 'Cancel'), 'D_VV1_Del2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_MkOff2_No()
    begin
        asserterror Cell('VV1', 'MkOff2', 'No');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_MkOff2_OK()
    begin
        asserterror Cell('VV1', 'MkOff2', 'OK');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VV1_MkOff2_Cancel()
    begin
        asserterror Cell('VV1', 'MkOff2', 'Cancel');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_Row_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VB1', 'Row', 'No'), 'D_VB1_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_Row_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VB1', 'Row', 'OK'), 'D_VB1_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_Row_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VB1', 'Row', 'Cancel'), 'D_VB1_Row_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_SetV_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VB1', 'SetV', 'No'), 'D_VB1_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_SetV_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VB1', 'SetV', 'OK'), 'D_VB1_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_SetV_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VB1', 'SetV', 'Cancel'), 'D_VB1_SetV_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_SetVSave_No()
    begin
        asserterror Cell('VB1', 'SetVSave', 'No');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_SetVSave_OK()
    begin
        asserterror Cell('VB1', 'SetVSave', 'OK');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_SetVSave_Cancel()
    begin
        asserterror Cell('VB1', 'SetVSave', 'Cancel');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_SetOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VB1', 'SetOut', 'No'), 'D_VB1_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VB1', 'SetOut', 'OK'), 'D_VB1_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_SetOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=A/stA/X/3/0', Cell('VB1', 'SetOut', 'Cancel'), 'D_VB1_SetOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_SetOutSave_No()
    begin
        asserterror Cell('VB1', 'SetOutSave', 'No');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_SetOutSave_OK()
    begin
        asserterror Cell('VB1', 'SetOutSave', 'OK');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_SetOutSave_Cancel()
    begin
        asserterror Cell('VB1', 'SetOutSave', 'Cancel');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_ModIn_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/db/C/3/0', Cell('VB1', 'ModIn', 'No'), 'D_VB1_ModIn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_ModIn_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/db/C/3/0', Cell('VB1', 'ModIn', 'OK'), 'D_VB1_ModIn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_ModIn_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/db/C/3/0;db=A/db/C/3/0', Cell('VB1', 'ModIn', 'Cancel'), 'D_VB1_ModIn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'ModOut', 'No'), 'D_VB1_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'ModOut', 'OK'), 'D_VB1_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=A/stA/X/3/0', Cell('VB1', 'ModOut', 'Cancel'), 'D_VB1_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_Del_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=gone', Cell('VB1', 'Del', 'No'), 'D_VB1_Del_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_Del_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=gone', Cell('VB1', 'Del', 'OK'), 'D_VB1_Del_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_Del_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0;db=gone', Cell('VB1', 'Del', 'Cancel'), 'D_VB1_Del_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_MkOn_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VB1', 'MkOn', 'No'), 'D_VB1_MkOn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_MkOn_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VB1', 'MkOn', 'OK'), 'D_VB1_MkOn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_MkOn_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VB1', 'MkOn', 'Cancel'), 'D_VB1_MkOn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_MkView_No()
    begin
        asserterror Cell('VB1', 'MkView', 'No');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_MkView_OK()
    begin
        asserterror Cell('VB1', 'MkView', 'OK');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_MkView_Cancel()
    begin
        asserterror Cell('VB1', 'MkView', 'Cancel');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_MkOff_No()
    begin
        asserterror Cell('VB1', 'MkOff', 'No');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_MkOff_OK()
    begin
        asserterror Cell('VB1', 'MkOff', 'OK');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_MkOff_Cancel()
    begin
        asserterror Cell('VB1', 'MkOff', 'Cancel');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_None_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/C/3/0', Cell('VB1', 'None', 'No'), 'D_VB1_None_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_None_OK()
    begin
        asserterror Cell('VB1', 'None', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_None_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=///7/0;db=A/stA/C/3/0', Cell('VB1', 'None', 'Cancel'), 'D_VB1_None_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_SetOut2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VB1', 'SetOut2', 'No'), 'D_VB1_SetOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_SetOut2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VB1', 'SetOut2', 'OK'), 'D_VB1_SetOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_SetOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VB1', 'SetOut2', 'Cancel'), 'D_VB1_SetOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_SetOutSave2_No()
    begin
        asserterror Cell('VB1', 'SetOutSave2', 'No');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_SetOutSave2_OK()
    begin
        asserterror Cell('VB1', 'SetOutSave2', 'OK');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_SetOutSave2_Cancel()
    begin
        asserterror Cell('VB1', 'SetOutSave2', 'Cancel');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_ModOut2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'ModOut2', 'No'), 'D_VB1_ModOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_ModOut2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'ModOut2', 'OK'), 'D_VB1_ModOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_ModOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VB1', 'ModOut2', 'Cancel'), 'D_VB1_ModOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_Del2_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=gone', Cell('VB1', 'Del2', 'No'), 'D_VB1_Del2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_Del2_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0;db=gone', Cell('VB1', 'Del2', 'OK'), 'D_VB1_Del2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_Del2_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0;db=gone', Cell('VB1', 'Del2', 'Cancel'), 'D_VB1_Del2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_MkOff2_No()
    begin
        asserterror Cell('VB1', 'MkOff2', 'No');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_MkOff2_OK()
    begin
        asserterror Cell('VB1', 'MkOff2', 'OK');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VB1_MkOff2_Cancel()
    begin
        asserterror Cell('VB1', 'MkOff2', 'Cancel');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_Row_No()
    begin
        Assert.AreEqual('OBS a=Cancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR0', 'Row', 'No'), 'D_VR0_Row_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_Row_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR0', 'Row', 'OK'), 'D_VR0_Row_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_Row_Cancel()
    begin
        Assert.AreEqual('OBS a=Cancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR0', 'Row', 'Cancel'), 'D_VR0_Row_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_SetV_No()
    begin
        Assert.AreEqual('OBS a=Cancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR0', 'SetV', 'No'), 'D_VR0_SetV_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_SetV_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR0', 'SetV', 'OK'), 'D_VR0_SetV_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_SetV_Cancel()
    begin
        Assert.AreEqual('OBS a=Cancel;rec=A/typed/C/3/0;db=A/typed/C/3/0', Cell('VR0', 'SetV', 'Cancel'), 'D_VR0_SetV_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_SetVSave_No()
    begin
        asserterror Cell('VR0', 'SetVSave', 'No');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_SetVSave_OK()
    begin
        asserterror Cell('VR0', 'SetVSave', 'OK');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_SetVSave_Cancel()
    begin
        asserterror Cell('VR0', 'SetVSave', 'Cancel');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_SetOut_No()
    begin
        Assert.AreEqual('OBS a=Cancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR0', 'SetOut', 'No'), 'D_VR0_SetOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_SetOut_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR0', 'SetOut', 'OK'), 'D_VR0_SetOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_SetOut_Cancel()
    begin
        Assert.AreEqual('OBS a=Cancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR0', 'SetOut', 'Cancel'), 'D_VR0_SetOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_SetOutSave_No()
    begin
        asserterror Cell('VR0', 'SetOutSave', 'No');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_SetOutSave_OK()
    begin
        asserterror Cell('VR0', 'SetOutSave', 'OK');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_SetOutSave_Cancel()
    begin
        asserterror Cell('VR0', 'SetOutSave', 'Cancel');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_ModIn_No()
    begin
        Assert.AreEqual('OBS a=Cancel;rec=A/stA/C/3/0;db=A/db/C/3/0', Cell('VR0', 'ModIn', 'No'), 'D_VR0_ModIn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_ModIn_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/db/C/3/0', Cell('VR0', 'ModIn', 'OK'), 'D_VR0_ModIn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_ModIn_Cancel()
    begin
        Assert.AreEqual('OBS a=Cancel;rec=A/stA/C/3/0;db=A/db/C/3/0', Cell('VR0', 'ModIn', 'Cancel'), 'D_VR0_ModIn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_ModOut_No()
    begin
        Assert.AreEqual('OBS a=Cancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VR0', 'ModOut', 'No'), 'D_VR0_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VR0', 'ModOut', 'OK'), 'D_VR0_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=Cancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VR0', 'ModOut', 'Cancel'), 'D_VR0_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_Del_No()
    begin
        Assert.AreEqual('OBS a=Cancel;rec=A/stA/C/3/0;db=gone', Cell('VR0', 'Del', 'No'), 'D_VR0_Del_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_Del_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=gone', Cell('VR0', 'Del', 'OK'), 'D_VR0_Del_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_Del_Cancel()
    begin
        Assert.AreEqual('OBS a=Cancel;rec=A/stA/C/3/0;db=gone', Cell('VR0', 'Del', 'Cancel'), 'D_VR0_Del_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_MkOn_No()
    begin
        Assert.AreEqual('OBS a=Cancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VR0', 'MkOn', 'No'), 'D_VR0_MkOn_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_MkOn_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VR0', 'MkOn', 'OK'), 'D_VR0_MkOn_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_MkOn_Cancel()
    begin
        Assert.AreEqual('OBS a=Cancel;rec=A/stA/C/3/1;db=A/stA/C/3/1', Cell('VR0', 'MkOn', 'Cancel'), 'D_VR0_MkOn_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_MkView_No()
    begin
        asserterror Cell('VR0', 'MkView', 'No');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_MkView_OK()
    begin
        asserterror Cell('VR0', 'MkView', 'OK');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_MkView_Cancel()
    begin
        asserterror Cell('VR0', 'MkView', 'Cancel');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_MkOff_No()
    begin
        asserterror Cell('VR0', 'MkOff', 'No');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_MkOff_OK()
    begin
        asserterror Cell('VR0', 'MkOff', 'OK');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_MkOff_Cancel()
    begin
        asserterror Cell('VR0', 'MkOff', 'Cancel');
        Assert.ExpectedError('The action with ID = 931478763 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_None_No()
    begin
        Assert.AreEqual('OBS a=Cancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR0', 'None', 'No'), 'D_VR0_None_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_None_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR0', 'None', 'OK'), 'D_VR0_None_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_None_Cancel()
    begin
        Assert.AreEqual('OBS a=Cancel;rec=A/stA/C/3/0;db=A/stA/C/3/0', Cell('VR0', 'None', 'Cancel'), 'D_VR0_None_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_SetOut2_No()
    begin
        Assert.AreEqual('OBS a=Cancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR0', 'SetOut2', 'No'), 'D_VR0_SetOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_SetOut2_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR0', 'SetOut2', 'OK'), 'D_VR0_SetOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_SetOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=Cancel;rec=A/stA/X/3/0;db=A/stA/X/3/0', Cell('VR0', 'SetOut2', 'Cancel'), 'D_VR0_SetOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_SetOutSave2_No()
    begin
        asserterror Cell('VR0', 'SetOutSave2', 'No');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_SetOutSave2_OK()
    begin
        asserterror Cell('VR0', 'SetOutSave2', 'OK');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_SetOutSave2_Cancel()
    begin
        asserterror Cell('VR0', 'SetOutSave2', 'Cancel');
        Assert.ExpectedError('The action with ID = 927817597 is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_ModOut2_No()
    begin
        Assert.AreEqual('OBS a=Cancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VR0', 'ModOut2', 'No'), 'D_VR0_ModOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_ModOut2_OK()
    begin
        Assert.AreEqual('OBS a=OK;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VR0', 'ModOut2', 'OK'), 'D_VR0_ModOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure D_VR0_ModOut2_Cancel()
    begin
        Assert.AreEqual('OBS a=Cancel;rec=A/stA/C/3/0;db=A/stA/X/3/0', Cell('VR0', 'ModOut2', 'Cancel'), 'D_VR0_ModOut2_Cancel');
    end;
}
