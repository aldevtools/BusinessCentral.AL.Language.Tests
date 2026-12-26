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

codeunit 96477 "RCE RN Tests 1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Data: Codeunit "RCE Data RN";
        State: Text;
        Close: Text;

    local procedure Cell(First: Code[10]; St: Text; Cl: Text): Text
    var
        Row: Record "RCE RN Row";
        Host: Record "RCE RN Host";
        Card: TestPage "RCE RN Host Page";
    begin
        Data.Seed(St);
        Row.DeleteAll();
        Host.DeleteAll();
        Row."Code" := 'A';
        Row.Grp := 'C';
        Row.Insert();
        if St.EndsWith('2') then begin
            Row."Code" := 'B';
            Row.Insert();
        end;
        Row."Code" := 'Z';
        Row.Grp := 'Z';
        Row.Insert();
        Host."Code" := 'H';
        Host.Ref := First;
        Host.Insert();
        Commit();
        State := St;
        Close := Cl;
        Card.OpenEdit();
        Card.Ref.Lookup();
        exit(StrSubstNo('OBS ref=%1;%2', Card.Ref.Value(), Data.Noted()));
    end;

    local procedure Leave()
    var
        Row: Record "RCE RN Row";
    begin
        if State.StartsWith('ModOut') then begin
            Row.Get('A');
            Row.Grp := 'X';
            Row.Modify();
        end;
    end;

    [ModalPageHandler]
    procedure Handle(var P: TestPage "RCE RN Page")
    begin
        if State.StartsWith('SetOut') then
            P.Grp.SetValue('X');
        Leave();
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
    procedure RNE_Nop2_No()
    begin
        Assert.AreEqual('OBS ref=A;', Cell('', 'Nop2', 'No'), 'RNE_Nop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_Nop2_Rd()
    begin
        Assert.AreEqual('OBS ref=A;H:A;', Cell('', 'Nop2', 'Rd'), 'RNE_Nop2_Rd');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_Nop2_OK()
    begin
        Assert.AreEqual('OBS ref=A;', Cell('', 'Nop2', 'OK'), 'RNE_Nop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_Nop2_Cancel()
    begin
        Assert.AreEqual('OBS ref=;', Cell('', 'Nop2', 'Cancel'), 'RNE_Nop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ActOut_No()
    begin
        Assert.AreEqual('OBS ref=;', Cell('', 'ActOut', 'No'), 'RNE_ActOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ActOut_Rd()
    begin
        asserterror Cell('', 'ActOut', 'Rd');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ActOut_OK()
    begin
        asserterror Cell('', 'ActOut', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ActOut_Cancel()
    begin
        asserterror Cell('', 'ActOut', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ActOut2_No()
    begin
        Assert.AreEqual('OBS ref=B;', Cell('', 'ActOut2', 'No'), 'RNE_ActOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ActOut2_Rd()
    begin
        Assert.AreEqual('OBS ref=B;H:B;', Cell('', 'ActOut2', 'Rd'), 'RNE_ActOut2_Rd');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ActOut2_OK()
    begin
        Assert.AreEqual('OBS ref=B;', Cell('', 'ActOut2', 'OK'), 'RNE_ActOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ActOut2_Cancel()
    begin
        Assert.AreEqual('OBS ref=;', Cell('', 'ActOut2', 'Cancel'), 'RNE_ActOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ActDel_No()
    begin
        Assert.AreEqual('OBS ref=;', Cell('', 'ActDel', 'No'), 'RNE_ActDel_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ActDel_Rd()
    begin
        asserterror Cell('', 'ActDel', 'Rd');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ActDel_OK()
    begin
        asserterror Cell('', 'ActDel', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ActDel_Cancel()
    begin
        asserterror Cell('', 'ActDel', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ActDel2_No()
    begin
        Assert.AreEqual('OBS ref=;', Cell('', 'ActDel2', 'No'), 'RNE_ActDel2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ActDel2_Rd()
    begin
        asserterror Cell('', 'ActDel2', 'Rd');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ActDel2_OK()
    begin
        asserterror Cell('', 'ActDel2', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ActDel2_Cancel()
    begin
        asserterror Cell('', 'ActDel2', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ModOutNop_No()
    begin
        Assert.AreEqual('OBS ref=;', Cell('', 'ModOutNop', 'No'), 'RNE_ModOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ModOutNop_Rd()
    begin
        asserterror Cell('', 'ModOutNop', 'Rd');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ModOutNop_OK()
    begin
        asserterror Cell('', 'ModOutNop', 'OK');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ModOutNop_Cancel()
    begin
        asserterror Cell('', 'ModOutNop', 'Cancel');
        Assert.ExpectedError('The TestPage is not open.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ModOutNop2_No()
    begin
        Assert.AreEqual('OBS ref=B;', Cell('', 'ModOutNop2', 'No'), 'RNE_ModOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ModOutNop2_Rd()
    begin
        Assert.AreEqual('OBS ref=B;H:B;', Cell('', 'ModOutNop2', 'Rd'), 'RNE_ModOutNop2_Rd');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ModOutNop2_OK()
    begin
        Assert.AreEqual('OBS ref=B;', Cell('', 'ModOutNop2', 'OK'), 'RNE_ModOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RNE_ModOutNop2_Cancel()
    begin
        Assert.AreEqual('OBS ref=;', Cell('', 'ModOutNop2', 'Cancel'), 'RNE_ModOutNop2_Cancel');
    end;
}
