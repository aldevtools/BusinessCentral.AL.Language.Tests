// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autosplitkey-property
// Scope: in-scope
// Fixtures used: ASN Row, ASN Line, ASN Head, ASN List, ASN Card, ASN Page Steps; shared Assert (60021)
// local object: the pages set AutoSplitKey and the step runner commits.
// BC versions: 27.5+
// Probe: written against BC 28.5.
// New() itself raises "The line cannot be split." (TestWrapped) once the blank line has no whole number left between
// its neighbors; the page is then on the row below and closing raises nothing. A row at 2147483640 makes New() straight after
// open and Last() raise too.
// Each test runs one list of steps through "ASN Page Steps" (see its summary for the notation) and asserts what BC noted
// and the rows stored at the end.

codeunit 94402 "ASN Numbering Raising New"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure List_Rows10_11_First_TryNewLookx3()
    begin
        Check('List', '10:a:X 11:b:X', 'First New? See New? See New? See',
            'New?The line cannot be split. [TestWrapped] at=11/b New?fine at=0/ New?fine at=0/ | 10:a 11:b');
    end;

    [Test]
    procedure List_Rows10_11_First_NewNewx2()
    begin
        Check('List', '10:a:X 11:b:X', 'First New New New New',
            '!New The line cannot be split. [TestWrapped] | 10:a 11:b');
    end;

    [Test]
    procedure List_Rows10_11_First_New_Type_Commit_TryNewLookx2()
    begin
        Check('List', '10:a:X 11:b:X', 'First New Name=n1 Commit New? See New? See',
            '!New The line cannot be split. [TestWrapped] | 10:a 11:b');
    end;

    [Test]
    procedure List_Rows10_11_First_New_Type_New_TypeAgain_New()
    begin
        Check('List', '10:a:X 11:b:X', 'First New Name=n1 New Name=n2 New',
            '!New The line cannot be split. [TestWrapped] | 10:a 11:b');
    end;

    [Test]
    procedure List_Rows10_11_First_Newx2_Type_New()
    begin
        Check('List', '10:a:X 11:b:X', 'First New New Name=n1 New',
            '!New The line cannot be split. [TestWrapped] | 10:a 11:b');
    end;

    [Test]
    procedure List_Rows10_12_First_TryNewLookx3()
    begin
        Check('List', '10:a:X 12:b:X', 'First New? See New? See New? See',
            'New?fine at=0/ New?The line cannot be split. [TestWrapped] at=12/b New?fine at=0/ | 10:a 12:b');
    end;

    [Test]
    procedure List_Rows10_12_First_NewNewx2()
    begin
        Check('List', '10:a:X 12:b:X', 'First New New New New',
            '!New The line cannot be split. [TestWrapped] | 10:a 12:b');
    end;

    [Test]
    procedure List_Rows10_12_First_New_Type_Commit_TryNewLookx2()
    begin
        Check('List', '10:a:X 12:b:X', 'First New Name=n1 Commit New? See New? See',
            'New?The line cannot be split. [TestWrapped] at=12/b New?fine at=0/ | 10:a 12:b');
    end;

    [Test]
    procedure List_Rows10_12_First_New_Type_New_TypeAgain_New()
    begin
        Check('List', '10:a:X 12:b:X', 'First New Name=n1 New Name=n2 New',
            '!New The line cannot be split. [TestWrapped] | 10:a 12:b');
    end;

    [Test]
    procedure List_Rows10_12_First_Newx2_Type_New()
    begin
        Check('List', '10:a:X 12:b:X', 'First New New Name=n1 New',
            '!New The line cannot be split. [TestWrapped] | 10:a 12:b');
    end;

    [Test]
    procedure List_Rows10_13_First_TryNewLookx3()
    begin
        Check('List', '10:a:X 13:b:X', 'First New? See New? See New? See',
            'New?fine at=0/ New?fine at=0/ New?The line cannot be split. [TestWrapped] at=13/b | 10:a 13:b');
    end;

    [Test]
    procedure List_Rows10_13_First_NewNewx2()
    begin
        Check('List', '10:a:X 13:b:X', 'First New New New New',
            '!New The line cannot be split. [TestWrapped] | 10:a 13:b');
    end;

    [Test]
    procedure List_Rows10_13_First_New_Type_Commit_TryNewLookx2()
    begin
        Check('List', '10:a:X 13:b:X', 'First New Name=n1 Commit New? See New? See',
            'New?fine at=0/ New?The line cannot be split. [TestWrapped] at=13/b | 10:a 13:b');
    end;

    [Test]
    procedure List_Rows10_13_First_New_Type_New_TypeAgain_New()
    begin
        Check('List', '10:a:X 13:b:X', 'First New Name=n1 New Name=n2 New',
            '!New The line cannot be split. [TestWrapped] | 10:a 13:b');
    end;

    [Test]
    procedure List_Rows10_13_First_Newx2_Type_New()
    begin
        Check('List', '10:a:X 13:b:X', 'First New New Name=n1 New',
            '!New The line cannot be split. [TestWrapped] | 10:a 13:b');
    end;

    [Test]
    procedure Card_Rows10_11_First_TryNewLookx3()
    begin
        Check('Card', '10:a:X 11:b:X', 'First New? See New? See New? See',
            'New?The line cannot be split. [TestWrapped] at=11/b New?fine at=0/ New?fine at=0/ | H1/10:a H1/11:b');
    end;

    [Test]
    procedure Card_Rows10_11_First_NewNewx2()
    begin
        Check('Card', '10:a:X 11:b:X', 'First New New New New',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/11:b');
    end;

    [Test]
    procedure Card_Rows10_11_First_New_Type_Commit_TryNewLookx2()
    begin
        Check('Card', '10:a:X 11:b:X', 'First New Name=n1 Commit New? See New? See',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/11:b');
    end;

    [Test]
    procedure Card_Rows10_11_First_New_Type_New_TypeAgain_New()
    begin
        Check('Card', '10:a:X 11:b:X', 'First New Name=n1 New Name=n2 New',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/11:b');
    end;

    [Test]
    procedure Card_Rows10_11_First_Newx2_Type_New()
    begin
        Check('Card', '10:a:X 11:b:X', 'First New New Name=n1 New',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/11:b');
    end;

    [Test]
    procedure Card_Rows10_12_First_TryNewLookx3()
    begin
        Check('Card', '10:a:X 12:b:X', 'First New? See New? See New? See',
            'New?fine at=0/ New?The line cannot be split. [TestWrapped] at=12/b New?fine at=0/ | H1/10:a H1/12:b');
    end;

    [Test]
    procedure Card_Rows10_12_First_NewNewx2()
    begin
        Check('Card', '10:a:X 12:b:X', 'First New New New New',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/12:b');
    end;

    [Test]
    procedure Card_Rows10_12_First_New_Type_Commit_TryNewLookx2()
    begin
        Check('Card', '10:a:X 12:b:X', 'First New Name=n1 Commit New? See New? See',
            'New?The line cannot be split. [TestWrapped] at=12/b New?fine at=0/ | H1/10:a H1/12:b');
    end;

    [Test]
    procedure Card_Rows10_12_First_New_Type_New_TypeAgain_New()
    begin
        Check('Card', '10:a:X 12:b:X', 'First New Name=n1 New Name=n2 New',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/12:b');
    end;

    [Test]
    procedure Card_Rows10_12_First_Newx2_Type_New()
    begin
        Check('Card', '10:a:X 12:b:X', 'First New New Name=n1 New',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/12:b');
    end;

    [Test]
    procedure Card_Rows10_13_First_TryNewLookx3()
    begin
        Check('Card', '10:a:X 13:b:X', 'First New? See New? See New? See',
            'New?fine at=0/ New?fine at=0/ New?The line cannot be split. [TestWrapped] at=13/b | H1/10:a H1/13:b');
    end;

    [Test]
    procedure Card_Rows10_13_First_NewNewx2()
    begin
        Check('Card', '10:a:X 13:b:X', 'First New New New New',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/13:b');
    end;

    [Test]
    procedure Card_Rows10_13_First_New_Type_Commit_TryNewLookx2()
    begin
        Check('Card', '10:a:X 13:b:X', 'First New Name=n1 Commit New? See New? See',
            'New?fine at=0/ New?The line cannot be split. [TestWrapped] at=13/b | H1/10:a H1/13:b');
    end;

    [Test]
    procedure Card_Rows10_13_First_New_Type_New_TypeAgain_New()
    begin
        Check('Card', '10:a:X 13:b:X', 'First New Name=n1 New Name=n2 New',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/13:b');
    end;

    [Test]
    procedure Card_Rows10_13_First_Newx2_Type_New()
    begin
        Check('Card', '10:a:X 13:b:X', 'First New New Name=n1 New',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/13:b');
    end;

    [Test]
    procedure Card_Rows10_11_First_TryNew_HostNothing_Look()
    begin
        Check('Card', '10:a:X 11:b:X', 'First New? Host=Nothing See',
            'New?The line cannot be split. [TestWrapped] at=11/b | H1/10:a H1/11:b');
    end;

    [Test]
    procedure Card_Rows10_11_First_TryNew_HostUpdate_Look()
    begin
        Check('Card', '10:a:X 11:b:X', 'First New? Host=Update See',
            'New?The line cannot be split. [TestWrapped] at=11/b | H1/10:a H1/11:b');
    end;

    [Test]
    procedure Card_Rows10_11_First_TryNew_HeadH2_HeadH1_Look()
    begin
        Check('Card', '10:a:X 11:b:X', 'First New? Head=H2 Head=H1 See',
            'New?The line cannot be split. [TestWrapped] at=11/b | H1/10:a H1/11:b');
    end;

    [Test]
    procedure Card_Rows10_11_FirstTryNewx2_First_Look()
    begin
        Check('Card', '10:a:X 11:b:X', 'First New? First New? First See',
            'New?The line cannot be split. [TestWrapped] New?The line cannot be split. [TestWrapped] at=10/a | H1/10:a H1/11:b');
    end;

    [Test]
    procedure Card_Rows10_11_First_TryNew_Last_New_Type()
    begin
        Check('Card', '10:a:X 11:b:X', 'First New? Last New Name=n1',
            'New?The line cannot be split. [TestWrapped] | H1/10:a H1/11:b H1/10011:n1');
    end;

    [Test]
    procedure List_Rows1_TryNewLookx3()
    begin
        Check('List', '1:a:X', 'New? See New? See New? See',
            'New?fine at=0/ New?fine at=0/ New?fine at=0/ | 1:a');
    end;

    [Test]
    procedure List_Rows1_New_Type_Commit_TryNew_Look()
    begin
        Check('List', '1:a:X', 'New Name=n1 Commit New? See',
            'New?fine at=0/ | 1:a');
    end;

    [Test]
    procedure List_Rows1_Last_TryNewLookx2_Type()
    begin
        Check('List', '1:a:X', 'Last New? See New? See Name=n1',
            'New?fine at=0/ New?fine at=0/ | 1:a 20001:n1');
    end;

    [Test]
    procedure List_Rows2_TryNewLookx3()
    begin
        Check('List', '2:a:X', 'New? See New? See New? See',
            'New?fine at=0/ New?fine at=0/ New?fine at=0/ | 2:a');
    end;

    [Test]
    procedure List_Rows2_New_Type_Commit_TryNew_Look()
    begin
        Check('List', '2:a:X', 'New Name=n1 Commit New? See',
            'New?fine at=0/ | 2:a');
    end;

    [Test]
    procedure List_Rows2_Last_TryNewLookx2_Type()
    begin
        Check('List', '2:a:X', 'Last New? See New? See Name=n1',
            'New?fine at=0/ New?fine at=0/ | 2:a 20002:n1');
    end;

    [Test]
    procedure List_Rows3_TryNewLookx3()
    begin
        Check('List', '3:a:X', 'New? See New? See New? See',
            'New?fine at=0/ New?fine at=0/ New?fine at=0/ | 3:a');
    end;

    [Test]
    procedure List_Rows3_New_Type_Commit_TryNew_Look()
    begin
        Check('List', '3:a:X', 'New Name=n1 Commit New? See',
            'New?fine at=0/ | 3:a');
    end;

    [Test]
    procedure List_Rows3_Last_TryNewLookx2_Type()
    begin
        Check('List', '3:a:X', 'Last New? See New? See Name=n1',
            'New?fine at=0/ New?fine at=0/ | 3:a 20003:n1');
    end;

    [Test]
    procedure List_Rows2147483640_TryNewLookx3()
    begin
        Check('List', '2147483640:a:X', 'New? See New? See New? See',
            'New?The line cannot be split. [TestWrapped] at=2147483640/a New?The line cannot be split. [TestWrapped] at=2147483640/a New?The line cannot be split. [TestWrapped] at=2147483640/a | 2147483640:a');
    end;

    [Test]
    procedure List_Rows2147483640_New_Type_Commit_TryNew_Look()
    begin
        Check('List', '2147483640:a:X', 'New Name=n1 Commit New? See',
            '!New The line cannot be split. [TestWrapped] | 2147483640:a');
    end;

    [Test]
    procedure List_Rows2147483640_Last_TryNewLookx2_Type()
    begin
        Check('List', '2147483640:a:X', 'Last New? See New? See Name=n1',
            '!Last The line cannot be split. [TestWrapped] | 2147483640:a');
    end;

    [Test]
    procedure Card_Rows1_TryNewLookx3()
    begin
        Check('Card', '1:a:X', 'New? See New? See New? See',
            'New?fine at=0/ New?fine at=0/ New?fine at=0/ | H1/1:a');
    end;

    [Test]
    procedure Card_Rows1_New_Type_Commit_TryNew_Look()
    begin
        Check('Card', '1:a:X', 'New Name=n1 Commit New? See',
            'New?fine at=0/ | H1/1:a');
    end;

    [Test]
    procedure Card_Rows1_Last_TryNewLookx2_Type()
    begin
        Check('Card', '1:a:X', 'Last New? See New? See Name=n1',
            'New?fine at=0/ New?fine at=0/ | H1/1:a H1/20001:n1');
    end;

    [Test]
    procedure Card_Rows2_TryNewLookx3()
    begin
        Check('Card', '2:a:X', 'New? See New? See New? See',
            'New?fine at=0/ New?fine at=0/ New?fine at=0/ | H1/2:a');
    end;

    [Test]
    procedure Card_Rows2_New_Type_Commit_TryNew_Look()
    begin
        Check('Card', '2:a:X', 'New Name=n1 Commit New? See',
            'New?fine at=0/ | H1/2:a');
    end;

    [Test]
    procedure Card_Rows2_Last_TryNewLookx2_Type()
    begin
        Check('Card', '2:a:X', 'Last New? See New? See Name=n1',
            'New?fine at=0/ New?fine at=0/ | H1/2:a H1/20002:n1');
    end;

    [Test]
    procedure Card_Rows3_TryNewLookx3()
    begin
        Check('Card', '3:a:X', 'New? See New? See New? See',
            'New?fine at=0/ New?fine at=0/ New?fine at=0/ | H1/3:a');
    end;

    [Test]
    procedure Card_Rows3_New_Type_Commit_TryNew_Look()
    begin
        Check('Card', '3:a:X', 'New Name=n1 Commit New? See',
            'New?fine at=0/ | H1/3:a');
    end;

    [Test]
    procedure Card_Rows3_Last_TryNewLookx2_Type()
    begin
        Check('Card', '3:a:X', 'Last New? See New? See Name=n1',
            'New?fine at=0/ New?fine at=0/ | H1/3:a H1/20003:n1');
    end;

    [Test]
    procedure Card_Rows2147483640_TryNewLookx3()
    begin
        Check('Card', '2147483640:a:X', 'New? See New? See New? See',
            'New?The line cannot be split. [TestWrapped] at=2147483640/a New?The line cannot be split. [TestWrapped] at=2147483640/a New?The line cannot be split. [TestWrapped] at=2147483640/a | H1/2147483640:a');
    end;

    [Test]
    procedure Card_Rows2147483640_New_Type_Commit_TryNew_Look()
    begin
        Check('Card', '2147483640:a:X', 'New Name=n1 Commit New? See',
            '!New The line cannot be split. [TestWrapped] | H1/2147483640:a');
    end;

    [Test]
    procedure Card_Rows2147483640_Last_TryNewLookx2_Type()
    begin
        Check('Card', '2147483640:a:X', 'Last New? See New? See Name=n1',
            '!Last The line cannot be split. [TestWrapped] | H1/2147483640:a');
    end;

    local procedure Check(Kind: Text; Seed: Text; Steps: Text; Expected: Text)
    var
        PageSteps: Codeunit "ASN Page Steps";
    begin
        Assert.AreEqual(Expected, PageSteps.Run(Kind, Seed, Steps), Steps);
    end;
}
