// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autosplitkey-property
// Scope: in-scope
// Fixtures used: ASN Row, ASN Load Request, ASN Temporary Worksheet, ASN Page Steps; shared Assert (60021)
// local object: the pages set AutoSplitKey and the step runner commits.
// BC versions: 27.5+
// Probe: written against BC 28.5.
// The same action on a Worksheet with a temporary source table: the positions the page shows and the number of the typed line.
// Each test runs one list of steps through "ASN Page Steps" (see its summary for the notation) and asserts what BC noted
// and the rows stored at the end.

codeunit 94409 "ASN Numbering Temporary"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure TempSheet_NoRows_Load1_Look_New_Look_Type_Look()
    begin
        Check('TempSheet', '', 'Load=1 See New See Name=n1 See',
            'at=0/ at=0/ at=0/n1 |');
    end;

    [Test]
    procedure TempSheet_NoRows_Load1_Newx2_Type_Look()
    begin
        Check('TempSheet', '', 'Load=1 New New Name=n1 See',
            'at=0/n1 |');
    end;

    [Test]
    procedure TempSheet_NoRows_Load1F_Look_New_Look_Type_Look()
    begin
        Check('TempSheet', '', 'Load=1F See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 |');
    end;

    [Test]
    procedure TempSheet_NoRows_Load1F_Newx2_Type_Look()
    begin
        Check('TempSheet', '', 'Load=1F New New Name=n1 See',
            'at=0/n1 |');
    end;

    [Test]
    procedure TempSheet_NoRows_Load2_Look_New_Look_Type_Look()
    begin
        Check('TempSheet', '', 'Load=2 See New See Name=n1 See',
            'at=0/ at=0/ at=0/n1 |');
    end;

    [Test]
    procedure TempSheet_NoRows_Load2_Newx2_Type_Look()
    begin
        Check('TempSheet', '', 'Load=2 New New Name=n1 See',
            'at=0/n1 |');
    end;

    [Test]
    procedure TempSheet_NoRows_Load2F_Look_New_Look_Type_Look()
    begin
        Check('TempSheet', '', 'Load=2F See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 |');
    end;

    [Test]
    procedure TempSheet_NoRows_Load2F_Newx2_Type_Look()
    begin
        Check('TempSheet', '', 'Load=2F New New Name=n1 See',
            'at=0/n1 |');
    end;

    [Test]
    procedure TempSheet_NoRows_Load3_Look_New_Look_Type_Look()
    begin
        Check('TempSheet', '', 'Load=3 See New See Name=n1 See',
            'at=0/ at=0/ at=0/n1 |');
    end;

    [Test]
    procedure TempSheet_NoRows_Load3_Newx2_Type_Look()
    begin
        Check('TempSheet', '', 'Load=3 New New Name=n1 See',
            'at=0/n1 |');
    end;

    [Test]
    procedure TempSheet_NoRows_Load3F_Look_New_Look_Type_Look()
    begin
        Check('TempSheet', '', 'Load=3F See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 |');
    end;

    [Test]
    procedure TempSheet_NoRows_Load3F_Newx2_Type_Look()
    begin
        Check('TempSheet', '', 'Load=3F New New Name=n1 See',
            'at=0/n1 |');
    end;

    [Test]
    procedure TempSheet_NoRows_Load3U_Look_New_Look_Type_Look()
    begin
        Check('TempSheet', '', 'Load=3U See New See Name=n1 See',
            'at=0/ at=0/ at=0/n1 |');
    end;

    [Test]
    procedure TempSheet_NoRows_Load3U_Newx2_Type_Look()
    begin
        Check('TempSheet', '', 'Load=3U New New Name=n1 See',
            'at=0/n1 |');
    end;

    [Test]
    procedure TempSheet_NoRows_Load3FU_Look_New_Look_Type_Look()
    begin
        Check('TempSheet', '', 'Load=3FU See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 |');
    end;

    [Test]
    procedure TempSheet_NoRows_Load3FU_Newx2_Type_Look()
    begin
        Check('TempSheet', '', 'Load=3FU New New Name=n1 See',
            'at=0/n1 |');
    end;

    [Test]
    procedure TempSheet_NoRows_Load60_Look_New_Look_Type_Look()
    begin
        Check('TempSheet', '', 'Load=60 See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 |');
    end;

    [Test]
    procedure TempSheet_NoRows_Load60_Newx2_Type_Look()
    begin
        Check('TempSheet', '', 'Load=60 New New Name=n1 See',
            'at=0/n1 |');
    end;

    [Test]
    procedure TempSheet_NoRows_Load60F_Look_New_Look_Type_Look()
    begin
        Check('TempSheet', '', 'Load=60F See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 |');
    end;

    [Test]
    procedure TempSheet_NoRows_Load60F_Newx2_Type_Look()
    begin
        Check('TempSheet', '', 'Load=60F New New Name=n1 See',
            'at=0/n1 |');
    end;

    [Test]
    procedure TempSheet_NoRows_Load2_New_Type_First_LookNextx3_Look()
    begin
        Check('TempSheet', '', 'Load=2 New Name=n1 First See Next See Next See Next See',
            'at=10000/r at=20000/r at=0/ at=0/ |');
    end;

    [Test]
    procedure TempSheet_NoRows_Load2F_New_Type_First_LookNextx3_Look()
    begin
        Check('TempSheet', '', 'Load=2F New Name=n1 First See Next See Next See Next See',
            'at=10000/r at=15000/n1 at=20000/r at=0/ |');
    end;

    local procedure Check(Kind: Text; Seed: Text; Steps: Text; Expected: Text)
    var
        PageSteps: Codeunit "ASN Page Steps";
    begin
        Assert.AreEqual(Expected, PageSteps.Run(Kind, Seed, Steps), Steps);
    end;
}
