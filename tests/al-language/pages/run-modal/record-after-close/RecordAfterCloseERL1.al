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

codeunit 96475 "RCK RL Tests 1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Data: Codeunit "RCK Data RL";
        State: Text;
        Close: Text;

    local procedure Cell(First: Code[10]; St: Text; Cl: Text): Text
    var
        Row: Record "RCK RL Row";
        Host: Record "RCK RL Host";
        Card: TestPage "RCK RL Host Page";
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
        Row: Record "RCK RL Row";
    begin
        if State.StartsWith('ModOut') then begin
            Row.Get('A');
            Row.Grp := 'X';
            Row.Modify();
        end;
    end;

    [ModalPageHandler]
    procedure Handle(var P: TestPage "RCK RL Page")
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
    procedure RLE_Nop2_No()
    begin
        Assert.AreEqual('OBS ref=A;', Cell('', 'Nop2', 'No'), 'RLE_Nop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_Nop2_Rd()
    begin
        Assert.AreEqual('OBS ref=A;H:A;', Cell('', 'Nop2', 'Rd'), 'RLE_Nop2_Rd');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_Nop2_OK()
    begin
        Assert.AreEqual('OBS ref=A;', Cell('', 'Nop2', 'OK'), 'RLE_Nop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_Nop2_Cancel()
    begin
        Assert.AreEqual('OBS ref=;', Cell('', 'Nop2', 'Cancel'), 'RLE_Nop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ActOut_No()
    begin
        Assert.AreEqual('OBS ref=;', Cell('', 'ActOut', 'No'), 'RLE_ActOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ActOut_Rd()
    begin
        Assert.AreEqual('OBS ref=;H:;', Cell('', 'ActOut', 'Rd'), 'RLE_ActOut_Rd');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ActOut_OK()
    begin
        asserterror Cell('', 'ActOut', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ActOut_Cancel()
    begin
        Assert.AreEqual('OBS ref=;', Cell('', 'ActOut', 'Cancel'), 'RLE_ActOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ActOut2_No()
    begin
        Assert.AreEqual('OBS ref=B;', Cell('', 'ActOut2', 'No'), 'RLE_ActOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ActOut2_Rd()
    begin
        Assert.AreEqual('OBS ref=B;H:B;', Cell('', 'ActOut2', 'Rd'), 'RLE_ActOut2_Rd');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ActOut2_OK()
    begin
        Assert.AreEqual('OBS ref=B;', Cell('', 'ActOut2', 'OK'), 'RLE_ActOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ActOut2_Cancel()
    begin
        Assert.AreEqual('OBS ref=;', Cell('', 'ActOut2', 'Cancel'), 'RLE_ActOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ActDel_No()
    begin
        Assert.AreEqual('OBS ref=;', Cell('', 'ActDel', 'No'), 'RLE_ActDel_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ActDel_Rd()
    begin
        Assert.AreEqual('OBS ref=;H:;', Cell('', 'ActDel', 'Rd'), 'RLE_ActDel_Rd');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ActDel_OK()
    begin
        asserterror Cell('', 'ActDel', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ActDel_Cancel()
    begin
        Assert.AreEqual('OBS ref=;', Cell('', 'ActDel', 'Cancel'), 'RLE_ActDel_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ActDel2_No()
    begin
        Assert.AreEqual('OBS ref=B;', Cell('', 'ActDel2', 'No'), 'RLE_ActDel2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ActDel2_Rd()
    begin
        Assert.AreEqual('OBS ref=B;H:B;', Cell('', 'ActDel2', 'Rd'), 'RLE_ActDel2_Rd');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ActDel2_OK()
    begin
        Assert.AreEqual('OBS ref=B;', Cell('', 'ActDel2', 'OK'), 'RLE_ActDel2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ActDel2_Cancel()
    begin
        Assert.AreEqual('OBS ref=;', Cell('', 'ActDel2', 'Cancel'), 'RLE_ActDel2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ModOutNop_No()
    begin
        Assert.AreEqual('OBS ref=;', Cell('', 'ModOutNop', 'No'), 'RLE_ModOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ModOutNop_Rd()
    begin
        Assert.AreEqual('OBS ref=;H:;', Cell('', 'ModOutNop', 'Rd'), 'RLE_ModOutNop_Rd');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ModOutNop_OK()
    begin
        asserterror Cell('', 'ModOutNop', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ModOutNop_Cancel()
    begin
        Assert.AreEqual('OBS ref=;', Cell('', 'ModOutNop', 'Cancel'), 'RLE_ModOutNop_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ModOutNop2_No()
    begin
        Assert.AreEqual('OBS ref=B;', Cell('', 'ModOutNop2', 'No'), 'RLE_ModOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ModOutNop2_Rd()
    begin
        Assert.AreEqual('OBS ref=B;H:B;', Cell('', 'ModOutNop2', 'Rd'), 'RLE_ModOutNop2_Rd');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ModOutNop2_OK()
    begin
        Assert.AreEqual('OBS ref=B;', Cell('', 'ModOutNop2', 'OK'), 'RLE_ModOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLE_ModOutNop2_Cancel()
    begin
        Assert.AreEqual('OBS ref=;', Cell('', 'ModOutNop2', 'Cancel'), 'RLE_ModOutNop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_Nop2_No()
    begin
        Assert.AreEqual('OBS ref=A;', Cell('A', 'Nop2', 'No'), 'RLA_Nop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_Nop2_Rd()
    begin
        Assert.AreEqual('OBS ref=A;H:A;', Cell('A', 'Nop2', 'Rd'), 'RLA_Nop2_Rd');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_Nop2_OK()
    begin
        Assert.AreEqual('OBS ref=A;', Cell('A', 'Nop2', 'OK'), 'RLA_Nop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_Nop2_Cancel()
    begin
        Assert.AreEqual('OBS ref=A;', Cell('A', 'Nop2', 'Cancel'), 'RLA_Nop2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ActOut_No()
    begin
        Assert.AreEqual('OBS ref=A;', Cell('A', 'ActOut', 'No'), 'RLA_ActOut_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ActOut_Rd()
    begin
        Assert.AreEqual('OBS ref=A;H:;', Cell('A', 'ActOut', 'Rd'), 'RLA_ActOut_Rd');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ActOut_OK()
    begin
        asserterror Cell('A', 'ActOut', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ActOut_Cancel()
    begin
        Assert.AreEqual('OBS ref=A;', Cell('A', 'ActOut', 'Cancel'), 'RLA_ActOut_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ActOut2_No()
    begin
        Assert.AreEqual('OBS ref=B;', Cell('A', 'ActOut2', 'No'), 'RLA_ActOut2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ActOut2_Rd()
    begin
        Assert.AreEqual('OBS ref=B;H:B;', Cell('A', 'ActOut2', 'Rd'), 'RLA_ActOut2_Rd');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ActOut2_OK()
    begin
        Assert.AreEqual('OBS ref=B;', Cell('A', 'ActOut2', 'OK'), 'RLA_ActOut2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ActOut2_Cancel()
    begin
        Assert.AreEqual('OBS ref=A;', Cell('A', 'ActOut2', 'Cancel'), 'RLA_ActOut2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ActDel_No()
    begin
        Assert.AreEqual('OBS ref=A;', Cell('A', 'ActDel', 'No'), 'RLA_ActDel_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ActDel_Rd()
    begin
        Assert.AreEqual('OBS ref=A;H:;', Cell('A', 'ActDel', 'Rd'), 'RLA_ActDel_Rd');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ActDel_OK()
    begin
        asserterror Cell('A', 'ActDel', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ActDel_Cancel()
    begin
        Assert.AreEqual('OBS ref=A;', Cell('A', 'ActDel', 'Cancel'), 'RLA_ActDel_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ActDel2_No()
    begin
        Assert.AreEqual('OBS ref=B;', Cell('A', 'ActDel2', 'No'), 'RLA_ActDel2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ActDel2_Rd()
    begin
        Assert.AreEqual('OBS ref=B;H:B;', Cell('A', 'ActDel2', 'Rd'), 'RLA_ActDel2_Rd');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ActDel2_OK()
    begin
        Assert.AreEqual('OBS ref=B;', Cell('A', 'ActDel2', 'OK'), 'RLA_ActDel2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ActDel2_Cancel()
    begin
        Assert.AreEqual('OBS ref=A;', Cell('A', 'ActDel2', 'Cancel'), 'RLA_ActDel2_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ModOutNop_No()
    begin
        Assert.AreEqual('OBS ref=A;', Cell('A', 'ModOutNop', 'No'), 'RLA_ModOutNop_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ModOutNop_Rd()
    begin
        Assert.AreEqual('OBS ref=A;H:;', Cell('A', 'ModOutNop', 'Rd'), 'RLA_ModOutNop_Rd');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ModOutNop_OK()
    begin
        asserterror Cell('A', 'ModOutNop', 'OK');
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ModOutNop_Cancel()
    begin
        Assert.AreEqual('OBS ref=A;', Cell('A', 'ModOutNop', 'Cancel'), 'RLA_ModOutNop_Cancel');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ModOutNop2_No()
    begin
        Assert.AreEqual('OBS ref=B;', Cell('A', 'ModOutNop2', 'No'), 'RLA_ModOutNop2_No');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ModOutNop2_Rd()
    begin
        Assert.AreEqual('OBS ref=B;H:B;', Cell('A', 'ModOutNop2', 'Rd'), 'RLA_ModOutNop2_Rd');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ModOutNop2_OK()
    begin
        Assert.AreEqual('OBS ref=B;', Cell('A', 'ModOutNop2', 'OK'), 'RLA_ModOutNop2_OK');
    end;

    [Test]
    [HandlerFunctions('Handle')]
    procedure RLA_ModOutNop2_Cancel()
    begin
        Assert.AreEqual('OBS ref=A;', Cell('A', 'ModOutNop2', 'Cancel'), 'RLA_ModOutNop2_Cancel');
    end;
}
