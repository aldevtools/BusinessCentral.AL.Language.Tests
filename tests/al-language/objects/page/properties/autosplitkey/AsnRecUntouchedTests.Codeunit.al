// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autosplitkey-property
// Scope: in-scope
// Fixtures used: ASN Row, ASN Load Request, the ASN worksheet pages, ASN Page Steps; shared Assert (60021)
// local object: the pages set AutoSplitKey and the step runner commits.
// BC versions: 27.5+
// Probe: written against BC 28.5.
// An action of an empty Worksheet stores rows. With Rec left alone and 1 to 3 rows the page stands on the blank line after
// them; with FindSet, or with 60 rows, it is on the first row and New() numbers between the first and the second row.
// Each test runs one list of steps through "ASN Page Steps" (see its summary for the notation) and asserts what BC noted
// and the rows stored at the end.

codeunit 94408 "ASN Numbering Rec Untouched"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Sheet_NoRows_Load1_Look_New_Look_Type_Look()
    begin
        Check('Sheet', '', 'Load=1 See New See Name=n1 See',
            'at=0/ at=0/ at=0/n1 | 30000:n1 +1');
    end;

    [Test]
    procedure Sheet_NoRows_Load1_Newx2_Type_Look()
    begin
        Check('Sheet', '', 'Load=1 New New Name=n1 See',
            'at=0/n1 | 40000:n1 +1');
    end;

    [Test]
    procedure Sheet_NoRows_Load1F_Look_New_Look_Type_Look()
    begin
        Check('Sheet', '', 'Load=1F See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 | 20000:n1 +1');
    end;

    [Test]
    procedure Sheet_NoRows_Load1F_Newx2_Type_Look()
    begin
        Check('Sheet', '', 'Load=1F New New Name=n1 See',
            'at=0/n1 | 30000:n1 +1');
    end;

    [Test]
    procedure Sheet_NoRows_Load2_Look_New_Look_Type_Look()
    begin
        Check('Sheet', '', 'Load=2 See New See Name=n1 See',
            'at=0/ at=0/ at=0/n1 | 40000:n1 +2');
    end;

    [Test]
    procedure Sheet_NoRows_Load2_Newx2_Type_Look()
    begin
        Check('Sheet', '', 'Load=2 New New Name=n1 See',
            'at=0/n1 | 50000:n1 +2');
    end;

    [Test]
    procedure Sheet_NoRows_Load2F_Look_New_Look_Type_Look()
    begin
        Check('Sheet', '', 'Load=2F See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 | 15000:n1 +2');
    end;

    [Test]
    procedure Sheet_NoRows_Load2F_Newx2_Type_Look()
    begin
        Check('Sheet', '', 'Load=2F New New Name=n1 See',
            'at=0/n1 | 16666:n1 +2');
    end;

    [Test]
    procedure Sheet_NoRows_Load3_Look_New_Look_Type_Look()
    begin
        Check('Sheet', '', 'Load=3 See New See Name=n1 See',
            'at=0/ at=0/ at=0/n1 | 50000:n1 +3');
    end;

    [Test]
    procedure Sheet_NoRows_Load3_Newx2_Type_Look()
    begin
        Check('Sheet', '', 'Load=3 New New Name=n1 See',
            'at=0/n1 | 60000:n1 +3');
    end;

    [Test]
    procedure Sheet_NoRows_Load3F_Look_New_Look_Type_Look()
    begin
        Check('Sheet', '', 'Load=3F See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 | 15000:n1 +3');
    end;

    [Test]
    procedure Sheet_NoRows_Load3F_Newx2_Type_Look()
    begin
        Check('Sheet', '', 'Load=3F New New Name=n1 See',
            'at=0/n1 | 16666:n1 +3');
    end;

    [Test]
    procedure Sheet_NoRows_Load3U_Look_New_Look_Type_Look()
    begin
        Check('Sheet', '', 'Load=3U See New See Name=n1 See',
            'at=0/ at=0/ at=0/n1 | 50000:n1 +3');
    end;

    [Test]
    procedure Sheet_NoRows_Load3U_Newx2_Type_Look()
    begin
        Check('Sheet', '', 'Load=3U New New Name=n1 See',
            'at=0/n1 | 60000:n1 +3');
    end;

    [Test]
    procedure Sheet_NoRows_Load3FU_Look_New_Look_Type_Look()
    begin
        Check('Sheet', '', 'Load=3FU See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 | 15000:n1 +3');
    end;

    [Test]
    procedure Sheet_NoRows_Load3FU_Newx2_Type_Look()
    begin
        Check('Sheet', '', 'Load=3FU New New Name=n1 See',
            'at=0/n1 | 16666:n1 +3');
    end;

    [Test]
    procedure Sheet_NoRows_Load60_Look_New_Look_Type_Look()
    begin
        Check('Sheet', '', 'Load=60 See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 | 15000:n1 +60');
    end;

    [Test]
    procedure Sheet_NoRows_Load60_Newx2_Type_Look()
    begin
        Check('Sheet', '', 'Load=60 New New Name=n1 See',
            'at=0/n1 | 16666:n1 +60');
    end;

    [Test]
    procedure Sheet_NoRows_Load60F_Look_New_Look_Type_Look()
    begin
        Check('Sheet', '', 'Load=60F See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 | 15000:n1 +60');
    end;

    [Test]
    procedure Sheet_NoRows_Load60F_Newx2_Type_Look()
    begin
        Check('Sheet', '', 'Load=60F New New Name=n1 See',
            'at=0/n1 | 16666:n1 +60');
    end;

    [Test]
    procedure DelayedSheet_NoRows_Load1_Look_New_Look_Type_Look()
    begin
        Check('DelayedSheet', '', 'Load=1 See New See Name=n1 See',
            'at=0/ at=0/ at=0/n1 | 30000:n1 +1');
    end;

    [Test]
    procedure DelayedSheet_NoRows_Load1_Newx2_Type_Look()
    begin
        Check('DelayedSheet', '', 'Load=1 New New Name=n1 See',
            'at=0/n1 | 40000:n1 +1');
    end;

    [Test]
    procedure DelayedSheet_NoRows_Load1F_Look_New_Look_Type_Look()
    begin
        Check('DelayedSheet', '', 'Load=1F See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 | 20000:n1 +1');
    end;

    [Test]
    procedure DelayedSheet_NoRows_Load1F_Newx2_Type_Look()
    begin
        Check('DelayedSheet', '', 'Load=1F New New Name=n1 See',
            'at=0/n1 | 30000:n1 +1');
    end;

    [Test]
    procedure DelayedSheet_NoRows_Load2_Look_New_Look_Type_Look()
    begin
        Check('DelayedSheet', '', 'Load=2 See New See Name=n1 See',
            'at=0/ at=0/ at=0/n1 | 40000:n1 +2');
    end;

    [Test]
    procedure DelayedSheet_NoRows_Load2_Newx2_Type_Look()
    begin
        Check('DelayedSheet', '', 'Load=2 New New Name=n1 See',
            'at=0/n1 | 50000:n1 +2');
    end;

    [Test]
    procedure DelayedSheet_NoRows_Load2F_Look_New_Look_Type_Look()
    begin
        Check('DelayedSheet', '', 'Load=2F See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 | 15000:n1 +2');
    end;

    [Test]
    procedure DelayedSheet_NoRows_Load2F_Newx2_Type_Look()
    begin
        Check('DelayedSheet', '', 'Load=2F New New Name=n1 See',
            'at=0/n1 | 16666:n1 +2');
    end;

    [Test]
    procedure DelayedSheet_NoRows_Load3_Look_New_Look_Type_Look()
    begin
        Check('DelayedSheet', '', 'Load=3 See New See Name=n1 See',
            'at=0/ at=0/ at=0/n1 | 50000:n1 +3');
    end;

    [Test]
    procedure DelayedSheet_NoRows_Load3_Newx2_Type_Look()
    begin
        Check('DelayedSheet', '', 'Load=3 New New Name=n1 See',
            'at=0/n1 | 60000:n1 +3');
    end;

    [Test]
    procedure DelayedSheet_NoRows_Load3F_Look_New_Look_Type_Look()
    begin
        Check('DelayedSheet', '', 'Load=3F See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 | 15000:n1 +3');
    end;

    [Test]
    procedure DelayedSheet_NoRows_Load3F_Newx2_Type_Look()
    begin
        Check('DelayedSheet', '', 'Load=3F New New Name=n1 See',
            'at=0/n1 | 16666:n1 +3');
    end;

    [Test]
    procedure DelayedSheet_NoRows_Load3U_Look_New_Look_Type_Look()
    begin
        Check('DelayedSheet', '', 'Load=3U See New See Name=n1 See',
            'at=0/ at=0/ at=0/n1 | 50000:n1 +3');
    end;

    [Test]
    procedure DelayedSheet_NoRows_Load3U_Newx2_Type_Look()
    begin
        Check('DelayedSheet', '', 'Load=3U New New Name=n1 See',
            'at=0/n1 | 60000:n1 +3');
    end;

    [Test]
    procedure DelayedSheet_NoRows_Load3FU_Look_New_Look_Type_Look()
    begin
        Check('DelayedSheet', '', 'Load=3FU See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 | 15000:n1 +3');
    end;

    [Test]
    procedure DelayedSheet_NoRows_Load3FU_Newx2_Type_Look()
    begin
        Check('DelayedSheet', '', 'Load=3FU New New Name=n1 See',
            'at=0/n1 | 16666:n1 +3');
    end;

    [Test]
    procedure DelayedSheet_NoRows_Load60_Look_New_Look_Type_Look()
    begin
        Check('DelayedSheet', '', 'Load=60 See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 | 15000:n1 +60');
    end;

    [Test]
    procedure DelayedSheet_NoRows_Load60_Newx2_Type_Look()
    begin
        Check('DelayedSheet', '', 'Load=60 New New Name=n1 See',
            'at=0/n1 | 16666:n1 +60');
    end;

    [Test]
    procedure DelayedSheet_NoRows_Load60F_Look_New_Look_Type_Look()
    begin
        Check('DelayedSheet', '', 'Load=60F See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 | 15000:n1 +60');
    end;

    [Test]
    procedure DelayedSheet_NoRows_Load60F_Newx2_Type_Look()
    begin
        Check('DelayedSheet', '', 'Load=60F New New Name=n1 See',
            'at=0/n1 | 16666:n1 +60');
    end;

    [Test]
    procedure FilterSheet_NoRows_Load1_Look_New_Look_Type_Look()
    begin
        Check('FilterSheet', '', 'Load=1 See New See Name=n1 See',
            'at=0/ at=0/ at=0/n1 | 30000:n1 +1');
    end;

    [Test]
    procedure FilterSheet_NoRows_Load1_Newx2_Type_Look()
    begin
        Check('FilterSheet', '', 'Load=1 New New Name=n1 See',
            'at=0/n1 | 40000:n1 +1');
    end;

    [Test]
    procedure FilterSheet_NoRows_Load1F_Look_New_Look_Type_Look()
    begin
        Check('FilterSheet', '', 'Load=1F See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 | 20000:n1 +1');
    end;

    [Test]
    procedure FilterSheet_NoRows_Load1F_Newx2_Type_Look()
    begin
        Check('FilterSheet', '', 'Load=1F New New Name=n1 See',
            'at=0/n1 | 30000:n1 +1');
    end;

    [Test]
    procedure FilterSheet_NoRows_Load2_Look_New_Look_Type_Look()
    begin
        Check('FilterSheet', '', 'Load=2 See New See Name=n1 See',
            'at=0/ at=0/ at=0/n1 | 40000:n1 +2');
    end;

    [Test]
    procedure FilterSheet_NoRows_Load2_Newx2_Type_Look()
    begin
        Check('FilterSheet', '', 'Load=2 New New Name=n1 See',
            'at=0/n1 | 50000:n1 +2');
    end;

    [Test]
    procedure FilterSheet_NoRows_Load2F_Look_New_Look_Type_Look()
    begin
        Check('FilterSheet', '', 'Load=2F See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 | 15000:n1 +2');
    end;

    [Test]
    procedure FilterSheet_NoRows_Load2F_Newx2_Type_Look()
    begin
        Check('FilterSheet', '', 'Load=2F New New Name=n1 See',
            'at=0/n1 | 16666:n1 +2');
    end;

    [Test]
    procedure FilterSheet_NoRows_Load3_Look_New_Look_Type_Look()
    begin
        Check('FilterSheet', '', 'Load=3 See New See Name=n1 See',
            'at=0/ at=0/ at=0/n1 | 50000:n1 +3');
    end;

    [Test]
    procedure FilterSheet_NoRows_Load3_Newx2_Type_Look()
    begin
        Check('FilterSheet', '', 'Load=3 New New Name=n1 See',
            'at=0/n1 | 60000:n1 +3');
    end;

    [Test]
    procedure FilterSheet_NoRows_Load3F_Look_New_Look_Type_Look()
    begin
        Check('FilterSheet', '', 'Load=3F See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 | 15000:n1 +3');
    end;

    [Test]
    procedure FilterSheet_NoRows_Load3F_Newx2_Type_Look()
    begin
        Check('FilterSheet', '', 'Load=3F New New Name=n1 See',
            'at=0/n1 | 16666:n1 +3');
    end;

    [Test]
    procedure FilterSheet_NoRows_Load60_Look_New_Look_Type_Look()
    begin
        Check('FilterSheet', '', 'Load=60 See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 | 15000:n1 +60');
    end;

    [Test]
    procedure FilterSheet_NoRows_Load60_Newx2_Type_Look()
    begin
        Check('FilterSheet', '', 'Load=60 New New Name=n1 See',
            'at=0/n1 | 16666:n1 +60');
    end;

    [Test]
    procedure FilterSheet_NoRows_Load60F_Look_New_Look_Type_Look()
    begin
        Check('FilterSheet', '', 'Load=60F See New See Name=n1 See',
            'at=10000/r at=0/ at=0/n1 | 15000:n1 +60');
    end;

    [Test]
    procedure FilterSheet_NoRows_Load60F_Newx2_Type_Look()
    begin
        Check('FilterSheet', '', 'Load=60F New New Name=n1 See',
            'at=0/n1 | 16666:n1 +60');
    end;

    [Test]
    procedure FilterSheet_RowsHidden15000_Load2_New_Type()
    begin
        Check('FilterSheet', '15000:h:Y', 'Load=2 New Name=n1',
            '| 15000:h 40000:n1 +2');
    end;

    [Test]
    procedure FilterSheet_RowsHidden15000_Load2F_New_Type()
    begin
        Check('FilterSheet', '15000:h:Y', 'Load=2F New Name=n1',
            '| 15000:h 17500:n1 +2');
    end;

    [Test]
    procedure FilterSheet_RowsHidden30000_Load2_New_Type()
    begin
        Check('FilterSheet', '30000:h:Y', 'Load=2 New Name=n1',
            '| 30000:h 40000:n1 +2');
    end;

    [Test]
    procedure FilterSheet_RowsHidden30000_Load2F_New_Type()
    begin
        Check('FilterSheet', '30000:h:Y', 'Load=2F New Name=n1',
            '| 15000:n1 30000:h +2');
    end;

    [Test]
    procedure FilterSheet_RowsHidden40000_Load2_New_Type()
    begin
        Check('FilterSheet', '40000:h:Y', 'Load=2 New Name=n1',
            '| 40000:h 50000:n1 +2');
    end;

    [Test]
    procedure FilterSheet_RowsHidden40000_Load2F_New_Type()
    begin
        Check('FilterSheet', '40000:h:Y', 'Load=2F New Name=n1',
            '| 15000:n1 40000:h +2');
    end;

    [Test]
    procedure Sheet_RowsHidden40000_Filter_Load2_New_Type()
    begin
        Check('Sheet', '40000:h:Y', 'Filter=X Load=2 New Name=n1',
            '| 40000:h 50000:n1 +2');
    end;

    [Test]
    procedure Sheet_RowsHidden40000_Filter_Load2F_New_Type()
    begin
        Check('Sheet', '40000:h:Y', 'Filter=X Load=2F New Name=n1',
            '| 15000:n1 40000:h +2');
    end;

    local procedure Check(Kind: Text; Seed: Text; Steps: Text; Expected: Text)
    var
        PageSteps: Codeunit "ASN Page Steps";
    begin
        Assert.AreEqual(Expected, PageSteps.Run(Kind, Seed, Steps), Steps);
    end;
}
