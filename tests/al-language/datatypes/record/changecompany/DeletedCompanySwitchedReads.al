// A record or RecordRef switched to a company with ChangeCompany before that company is deleted: a read after the
// delete is an error. Each test makes a company of its own, and the error rolls the delete back with the test.
// The error text differs by the reader's history, so only the error is asserted.
codeunit 74569 "LT OC Deleted Read Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure MakeCompany()
    var
        Company: Record Company;
    begin
        Company.Init();
        Company.Name := 'LT OC DELREAD';
        Company.Insert(true);
    end;

    local procedure DeleteCompany()
    var
        Company: Record Company;
    begin
        Company.Get('LT OC DELREAD');
        Company.Delete(true);
    end;

    [Test]
    procedure DeletedCompany_SwitchedRecord_CountFails()
    var
        Setup: Record "Change Log Setup";
        Rows: Integer;
    begin
        MakeCompany();
        Setup.ChangeCompany('LT OC DELREAD');
        Rows := Setup.Count();
        DeleteCompany();
        asserterror Rows := Setup.Count();
    end;

    [Test]
    procedure DeletedCompany_SwitchedRecordRef_CountFails()
    var
        RecRef: RecordRef;
        Rows: Integer;
    begin
        MakeCompany();
        RecRef.Open(Database::"Change Log Setup", false, 'LT OC DELREAD');
        Rows := RecRef.Count();
        DeleteCompany();
        asserterror Rows := RecRef.Count();
    end;
}
