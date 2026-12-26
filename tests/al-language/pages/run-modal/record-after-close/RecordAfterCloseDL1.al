// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: own tables, pages and codeunits, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: Page.RunModal(Id, Rec) called as a statement, after an action left the row.
// ActOut/ActDel: the action moves the row out of the filter or deletes it; ModOutNop: code changed the row and an empty
// action ran. A trailing 2 means a second row in the view.
// Test name = <page kind>_<run form>_<state>_<how the handler leaves>.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

codeunit 96456 "RCD L Tests 1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Data: Codeunit "RCD Data L";
        State: Text;
        Close: Text;

    local procedure Cell(St: Text; Cl: Text): Text
    var
        Row: Record "RCD Row";
    begin
        Data.Seed(St);
        State := St;
        Close := Cl;
        Row.Get('A');
        Row.SetRange(Grp, 'C');
        Row.Name := 'caller';
        ClearLastError();
        Page.RunModal(Page::"RCD L Page", Row);
        exit(StrSubstNo('OBS code=%1;rec=%2;flt=%3;db=%4;%5', GetLastErrorCode(), Data.Show(Row), Row.GetFilters(), Data.Db(), Data.Noted()));
    end;

    [ModalPageHandler]
    procedure Handle(var P: TestPage "RCD L Page")
    begin
        Data.Outside(State);
        if State.Contains('Nop') then
            P.Nop.Invoke();
        if State.StartsWith('ActOut') then
            P.Out.Invoke();
        if State.StartsWith('ActDel') then
            P.DelRow.Invoke();
        Data.Note('H:' + P."Code".Value() + ';');
        if Close = 'OK' then
            P.OK().Invoke();
        if Close = 'Cancel' then
            P.Cancel().Invoke();
        if Close = 'Close' then
            P.Close();
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ActOut_No()
    begin
        Assert.AreEqual('OBS code=;rec=A/caller/C/3/0/0;flt=Grp: C;db=A/stA/X/3/0/0;H:;Q:OK;C:;', Cell('ActOut', 'No'), 'L_ST_ActOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ActOut_OK()
    begin
        Assert.AreEqual('OBS code=;rec=A/caller/C/3/0/0;flt=Grp: C;db=A/stA/X/3/0/0;H:;Q:OK;C:;', Cell('ActOut', 'OK'), 'L_ST_ActOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ActOut_Cancel()
    begin
        asserterror Cell('ActOut', 'Cancel');
        Assert.ExpectedError('The built-in action = Cancel is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ActOut_Close()
    begin
        asserterror Cell('ActOut', 'Close');
        Assert.ExpectedError('The RunModal procedure could not close the page 96420 as it has already been closed.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ActDel_No()
    begin
        Assert.AreEqual('OBS code=;rec=A/caller/C/3/0/0;flt=Grp: C;db=gone;H:;Q:OK;C:;', Cell('ActDel', 'No'), 'L_ST_ActDel_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ActDel_OK()
    begin
        Assert.AreEqual('OBS code=;rec=A/caller/C/3/0/0;flt=Grp: C;db=gone;H:;Q:OK;C:;', Cell('ActDel', 'OK'), 'L_ST_ActDel_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ActDel_Cancel()
    begin
        asserterror Cell('ActDel', 'Cancel');
        Assert.ExpectedError('The built-in action = Cancel is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ActDel_Close()
    begin
        asserterror Cell('ActDel', 'Close');
        Assert.ExpectedError('The RunModal procedure could not close the page 96420 as it has already been closed.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ModOutNop_No()
    begin
        Assert.AreEqual('OBS code=;rec=A/caller/C/3/0/0;flt=Grp: C;db=A/stA/X/3/0/0;H:;Q:OK;C:;', Cell('ModOutNop', 'No'), 'L_ST_ModOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ModOutNop_OK()
    begin
        Assert.AreEqual('OBS code=;rec=A/caller/C/3/0/0;flt=Grp: C;db=A/stA/X/3/0/0;H:;Q:OK;C:;', Cell('ModOutNop', 'OK'), 'L_ST_ModOutNop_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ModOutNop_Cancel()
    begin
        asserterror Cell('ModOutNop', 'Cancel');
        Assert.ExpectedError('The built-in action = Cancel is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ModOutNop_Close()
    begin
        asserterror Cell('ModOutNop', 'Close');
        Assert.ExpectedError('The RunModal procedure could not close the page 96420 as it has already been closed.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ActOut2_No()
    begin
        Assert.AreEqual('OBS code=;rec=A/caller/C/3/0/0;flt=Grp: C;db=A/stA/X/3/0/0;H:B;Q:OK;C:B;', Cell('ActOut2', 'No'), 'L_ST_ActOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ActOut2_OK()
    begin
        Assert.AreEqual('OBS code=;rec=A/caller/C/3/0/0;flt=Grp: C;db=A/stA/X/3/0/0;H:B;Q:OK;C:B;', Cell('ActOut2', 'OK'), 'L_ST_ActOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ActOut2_Cancel()
    begin
        asserterror Cell('ActOut2', 'Cancel');
        Assert.ExpectedError('The built-in action = Cancel is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ActOut2_Close()
    begin
        asserterror Cell('ActOut2', 'Close');
        Assert.ExpectedError('The RunModal procedure could not close the page 96420 as it has already been closed.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ActDel2_No()
    begin
        Assert.AreEqual('OBS code=;rec=A/caller/C/3/0/0;flt=Grp: C;db=gone;H:B;Q:OK;C:B;', Cell('ActDel2', 'No'), 'L_ST_ActDel2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ActDel2_OK()
    begin
        Assert.AreEqual('OBS code=;rec=A/caller/C/3/0/0;flt=Grp: C;db=gone;H:B;Q:OK;C:B;', Cell('ActDel2', 'OK'), 'L_ST_ActDel2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ActDel2_Cancel()
    begin
        asserterror Cell('ActDel2', 'Cancel');
        Assert.ExpectedError('The built-in action = Cancel is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ActDel2_Close()
    begin
        asserterror Cell('ActDel2', 'Close');
        Assert.ExpectedError('The RunModal procedure could not close the page 96420 as it has already been closed.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ModOutNop2_No()
    begin
        Assert.AreEqual('OBS code=;rec=A/caller/C/3/0/0;flt=Grp: C;db=A/stA/X/3/0/0;H:B;Q:OK;C:B;', Cell('ModOutNop2', 'No'), 'L_ST_ModOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ModOutNop2_OK()
    begin
        Assert.AreEqual('OBS code=;rec=A/caller/C/3/0/0;flt=Grp: C;db=A/stA/X/3/0/0;H:B;Q:OK;C:B;', Cell('ModOutNop2', 'OK'), 'L_ST_ModOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ModOutNop2_Cancel()
    begin
        asserterror Cell('ModOutNop2', 'Cancel');
        Assert.ExpectedError('The built-in action = Cancel is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure L_ST_ModOutNop2_Close()
    begin
        asserterror Cell('ModOutNop2', 'Close');
        Assert.ExpectedError('The RunModal procedure could not close the page 96420 as it has already been closed.');
    end;
}
