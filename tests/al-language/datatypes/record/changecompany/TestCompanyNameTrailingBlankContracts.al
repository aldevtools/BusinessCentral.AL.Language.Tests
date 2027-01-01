// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-delete-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-rename-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: shared Assert (60021); table 68390 "Probe Chg Table" of TestChangeCompanyFiltersCopyDeleteContracts.al
// Measured on a real BC 28.5 service tier on Linux. The one test makes one company at a time.
//
// Pins: a Delete and a Rename of the Company row through a name with a trailing blank act on the company of the name
// without the blank: Delete removes it with its data (a company inserted again starts empty), Rename takes the data along.

codeunit 68395 "Probe Chg Company Blank Name"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure DeleteAndRename_ThroughANameWithATrailingBlank_ActOnTheCompany()
    var
        Company: Record Company;
        Later: Record "Probe Chg Table";
    begin
        CleanName('PRB CHGCO PAD');
        CleanName('PRB CHGCO PAD2');
        Company.Name := 'PRB CHGCO PAD';
        Company.Insert();
        Commit();
        WriteRow('PRB CHGCO PAD');

        Clear(Company);
        Company.Name := 'PRB CHGCO PAD ';
        Assert.IsTrue(Company.Delete(), 'Delete through the name with a blank');
        Commit();
        Assert.IsFalse(Company.Get('PRB CHGCO PAD'), 'the Company row is gone');

        Clear(Company);
        Company.Name := 'PRB CHGCO PAD';
        Assert.IsTrue(Company.Insert(), 'inserted again');
        Commit();
        Assert.IsTrue(Later.ChangeCompany('PRB CHGCO PAD'), 'ChangeCompany to the company made again');
        Assert.AreEqual(0, Later.Count(), 'starts empty');

        WriteRow('PRB CHGCO PAD');
        Clear(Company);
        Company.Name := 'PRB CHGCO PAD ';
        Assert.IsTrue(Company.Rename('PRB CHGCO PAD2'), 'Rename through the name with a blank');
        Commit();
        Assert.IsFalse(Company.Get('PRB CHGCO PAD'), 'the old name');
        Assert.IsTrue(Company.Get('PRB CHGCO PAD2'), 'the new name');
        Assert.IsTrue(Later.ChangeCompany('PRB CHGCO PAD2'), 'ChangeCompany to the new name');
        Assert.AreEqual(1, Later.Count(), 'the data went with the company');

        CleanName('PRB CHGCO PAD2');
    end;

    local procedure WriteRow(CompanyTok: Text[30])
    var
        Data: Record "Probe Chg Table";
    begin
        Data.ChangeCompany(CompanyTok);
        Data.Id := 1;
        Data.Insert();
        Commit();
    end;

    local procedure CleanName(CompanyTok: Text[30])
    var
        Company: Record Company;
    begin
        if Company.Get(CompanyTok) then begin
            Company.Delete(true);
            Commit();
        end;
    end;
}
