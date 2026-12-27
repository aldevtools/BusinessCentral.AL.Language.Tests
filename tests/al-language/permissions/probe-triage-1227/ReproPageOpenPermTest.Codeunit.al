using System.TestLibraries.Security.AccessControl;

codeunit 99792 "Repro Page Open Perm Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        PermissionsMock: Codeunit "Permissions Mock";

    [Test]
    procedure APageThatReadsADeniedTableAtItsOpenClosesWithFormAbort()
    var
        Row: Record "Repro Open Row";
        Extra: Record "Repro Open Extra";
        Rows: TestPage "Repro Open Rows";
    begin
        Row."Code" := 'A';
        Row.Insert();
        Extra."Code" := 'A';
        Extra.Insert();
        Commit();
        PermissionsMock.Start();
        PermissionsMock.Set('REPRO OPEN ROWS');

        asserterror OpenRows(Rows);
        PermissionsMock.Stop();

        Assert.ExpectedErrorCode('FormAbort:Permission');
    end;

    local procedure OpenRows(var Rows: TestPage "Repro Open Rows")
    var
        RowsPage: Page "Repro Open Rows";
    begin
        Rows.Trap();
        RowsPage.Run();
    end;
}
