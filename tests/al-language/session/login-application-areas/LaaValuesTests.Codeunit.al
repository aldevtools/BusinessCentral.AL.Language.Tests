// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-app-area
// Scope: in-scope
// Fixtures used: Assert (60021).
// Probe: al-runner issue 12841. What ApplicationArea() gives in a test codeunit that runs without a test isolation rollback
//   (RequiredTestIsolation = Disabled, TestPermissions = Disabled).
// "The list" below is what the login's application area setup gives: the text of
//   "Application Area Mgmt. Facade".GetApplicationAreaSetup(), which is not empty in the test company.
// BC result (measured on BC 28.5): OnRun and each test start with the list. What an earlier test set, emptied or set in a
//   procedure that raised does not carry over. Deleting the setup rows does not change it.
// The tests of this codeunit run in order. The test that deletes the setup rows keeps them, and the next test puts them back.
// Not measured: the 27 series, which has no runner without a client that these tests can use.
#if BC28PLUS
codeunit 90831 "LT LAA Values"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Assert: Codeunit Assert;
        TempSaved: Record "Application Area Setup" temporary;
        OnRunAreas: Text;
        ListBeforeDelete: Text;

    trigger OnRun()
    begin
        OnRunAreas := ApplicationArea();
    end;

    local procedure List(): Text
    var
        AppAreaMgmt: Codeunit "Application Area Mgmt. Facade";
        Result: Text;
    begin
        Result := AppAreaMgmt.GetApplicationAreaSetup();
        Assert.AreNotEqual('', Result, 'the setup rows of the test company must give a list');
        exit(Result);
    end;

    [Test]
    procedure T1_OnRunReadsTheList()
    begin
        Assert.AreEqual(List(), OnRunAreas, 'ApplicationArea() in OnRun');
    end;

    [Test]
    procedure T2_FirstReadsTheListThenSetsSuite()
    begin
        Assert.AreEqual(List(), ApplicationArea(), 'ApplicationArea() at the start of the test');
        ApplicationArea('#Suite');
        Assert.AreEqual('#Suite', ApplicationArea(), 'the test reads what it set');
    end;

    [Test]
    procedure T3_AfterASetReadsTheListThenEmpties()
    begin
        Assert.AreEqual(List(), ApplicationArea(), 'after a test that set #Suite');
        ApplicationArea('');
        Assert.AreEqual('', ApplicationArea(), 'the test reads what it set');
    end;

    [Test]
    procedure T4_AfterAnEmptyingReadsTheListThenAProcedureSetsAndRaises()
    begin
        Assert.AreEqual(List(), ApplicationArea(), 'after a test that emptied the areas');
        asserterror SetBasicAndRaise();
        Assert.ExpectedError('raised on purpose');
    end;

    [Test]
    procedure T5_AfterARaisedErrorReadsTheList()
    begin
        Assert.AreEqual(List(), ApplicationArea(), 'after a procedure set #Basic and raised');
    end;

    [Test]
    procedure T6_SetupRowsDeletedKeepsTheList()
    var
        Setup: Record "Application Area Setup";
    begin
        ListBeforeDelete := List();
        TempSaved.Reset();
        TempSaved.DeleteAll();
        if Setup.FindSet() then
            repeat
                TempSaved := Setup;
                TempSaved.Insert();
            until Setup.Next() = 0;
        Setup.DeleteAll();
        Commit();
        Assert.AreEqual(ListBeforeDelete, ApplicationArea(), 'in the test that deleted the setup rows');
    end;

    [Test]
    procedure T7_NextTestAfterTheDeleteReadsTheList()
    var
        Setup: Record "Application Area Setup";
        Seen: Text;
    begin
        Seen := ApplicationArea();
        if TempSaved.FindSet() then
            repeat
                Setup := TempSaved;
                Setup.Insert();
            until TempSaved.Next() = 0;
        Commit();
        ApplicationArea('#Suite');
        Assert.AreEqual(ListBeforeDelete, Seen, 'in the test after the setup rows were deleted');
    end;

    local procedure SetBasicAndRaise()
    begin
        ApplicationArea('#Basic');
        Error('raised on purpose');
    end;
}
#endif
