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

codeunit 96474 "RCE PG Tests 1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Data: Codeunit "RCE Data PG";
        State: Text;
        Close: Text;

    local procedure Cell(Flt: Text; Form: Text; St: Text; Cl: Text): Text
    var
        Row: Record "RCE Row";
        Got: Record "RCE Row";
        Pg: Page "RCE PG Page";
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
                    Page.RunModal(Page::"RCE PG Page", Row);
                    Got := Row;
                end;
            'SR':
                begin
                    A := Page.RunModal(Page::"RCE PG Page", Row);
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
    procedure Handle(var P: TestPage "RCE PG Page")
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
    procedure PGK_SR_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/0;db=A/stA/X/3/0/0;', Cell('K', 'SR', 'ModOut', 'No'), 'PGK_SR_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PGK_SR_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/0;db=A/stA/X/3/0/0;', Cell('K', 'SR', 'ModOut', 'OK'), 'PGK_SR_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PGK_SR_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A//C/7/0/0;db=A/stA/X/3/0/0;', Cell('K', 'SR', 'ModOut', 'Cancel'), 'PGK_SR_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PGK_SR_ActOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;', Cell('K', 'SR', 'ActOut', 'No'), 'PGK_SR_ActOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PGK_SR_ActOut_OK()
    begin
        asserterror Cell('K', 'SR', 'ActOut', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PGK_SR_ActOut_Cancel()
    begin
        asserterror Cell('K', 'SR', 'ActOut', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PGK_VB1_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/0;db=A/stA/X/3/0/0;', Cell('K', 'VB1', 'ModOut', 'No'), 'PGK_VB1_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PGK_VB1_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/0;db=A/stA/X/3/0/0;', Cell('K', 'VB1', 'ModOut', 'OK'), 'PGK_VB1_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PGK_VB1_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A//C/7/0/0;db=A/stA/X/3/0/0;', Cell('K', 'VB1', 'ModOut', 'Cancel'), 'PGK_VB1_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PGK_VB1_ActOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/X/3/0/0;db=A/stA/X/3/0/0;', Cell('K', 'VB1', 'ActOut', 'No'), 'PGK_VB1_ActOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PGK_VB1_ActOut_OK()
    begin
        asserterror Cell('K', 'VB1', 'ActOut', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PGK_VB1_ActOut_Cancel()
    begin
        asserterror Cell('K', 'VB1', 'ActOut', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PGK_VV1_ModOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A/stA/C/3/0/0;db=A/stA/X/3/0/0;', Cell('K', 'VV1', 'ModOut', 'No'), 'PGK_VV1_ModOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PGK_VV1_ModOut_OK()
    begin
        Assert.AreEqual('OBS a=LookupOK;rec=A/stA/C/3/0/0;db=A/stA/X/3/0/0;', Cell('K', 'VV1', 'ModOut', 'OK'), 'PGK_VV1_ModOut_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PGK_VV1_ModOut_Cancel()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=A//C/7/0/0;db=A/stA/X/3/0/0;', Cell('K', 'VV1', 'ModOut', 'Cancel'), 'PGK_VV1_ModOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PGK_VV1_ActOut_No()
    begin
        Assert.AreEqual('OBS a=LookupCancel;rec=//C/7/0/0;db=A/stA/X/3/0/0;', Cell('K', 'VV1', 'ActOut', 'No'), 'PGK_VV1_ActOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PGK_VV1_ActOut_OK()
    begin
        asserterror Cell('K', 'VV1', 'ActOut', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure PGK_VV1_ActOut_Cancel()
    begin
        asserterror Cell('K', 'VV1', 'ActOut', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;
}
