// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autosplitkey-property
// Scope: in-scope
// Fixtures used: ASN Sorted Row, ASN Sorted Line, their pages, ASN Page Steps; shared Assert (60021)
// local object: the pages set AutoSplitKey and the step runner commits.
// BC versions: 27.5+
// Probe: written against BC 28.5.
// A page sorted by another order than the primary key numbers with the listed neighbors: lower = the row above, upper = the
// row below. An upper number not above the lower one raises; a number a stored row has moves to the next free place in
// primary key order.
// Each test runs one list of steps through "ASN Page Steps" (see its summary for the notation) and asserts what BC noted
// and the rows stored at the end.

codeunit 94405 "ASN Numbering Other Order"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure SeqAscList_Rows10000s1_First_New_Type()
    begin
        Check('SeqAscList', '10000:a:1', 'First New Name=n1',
            '| 10000:a 20000:n1');
    end;

    [Test]
    procedure SeqAscList_Rows10000s1_First_Newx2_Type()
    begin
        Check('SeqAscList', '10000:a:1', 'First New New Name=n1',
            '| 10000:a 30000:n1');
    end;

    [Test]
    procedure SeqAscList_Rows10000s1_First_Next_New_Type()
    begin
        Check('SeqAscList', '10000:a:1', 'First Next New Name=n1',
            '| 10000:a 30000:n1');
    end;

    [Test]
    procedure SeqAscList_Rows10000s1_First_Next_Newx2_Type()
    begin
        Check('SeqAscList', '10000:a:1', 'First Next New New Name=n1',
            '| 10000:a 40000:n1');
    end;

    [Test]
    procedure SeqAscList_Rows10000s1_First_Next_Type()
    begin
        Check('SeqAscList', '10000:a:1', 'First Next Name=n1',
            '| 10000:a 20000:n1');
    end;

    [Test]
    procedure SeqAscList_Rows10000s1_Last_New_Type()
    begin
        Check('SeqAscList', '10000:a:1', 'Last New Name=n1',
            '| 10000:a 20000:n1');
    end;

    [Test]
    procedure SeqAscList_Rows10000s1_New_Type()
    begin
        Check('SeqAscList', '10000:a:1', 'New Name=n1',
            '| 10000:a 20000:n1');
    end;

    [Test]
    procedure SeqAscList_Rows10000s1_Newx2_Type()
    begin
        Check('SeqAscList', '10000:a:1', 'New New Name=n1',
            '| 10000:a 30000:n1');
    end;

    [Test]
    procedure SeqAscList_Rows10000s1_Type()
    begin
        Check('SeqAscList', '10000:a:1', 'Name=n1',
            '| 10000:n1');
    end;

    [Test]
    procedure SeqAscList_Rows10000s1_First_New_Type_New_TypeAgain()
    begin
        Check('SeqAscList', '10000:a:1', 'First New Name=n1 New Name=n2',
            '| 10000:a 20000:n1 30000:n2');
    end;

    [Test]
    procedure SeqDescList_Rows10000s1_First_New_Type()
    begin
        Check('SeqDescList', '10000:a:1', 'First New Name=n1',
            '| 10000:a 20000:n1');
    end;

    [Test]
    procedure SeqDescList_Rows10000s1_First_Newx2_Type()
    begin
        Check('SeqDescList', '10000:a:1', 'First New New Name=n1',
            '| 10000:a 30000:n1');
    end;

    [Test]
    procedure SeqDescList_Rows10000s1_First_Next_New_Type()
    begin
        Check('SeqDescList', '10000:a:1', 'First Next New Name=n1',
            '| 10000:a 30000:n1');
    end;

    [Test]
    procedure SeqDescList_Rows10000s1_First_Next_Newx2_Type()
    begin
        Check('SeqDescList', '10000:a:1', 'First Next New New Name=n1',
            '| 10000:a 40000:n1');
    end;

    [Test]
    procedure SeqDescList_Rows10000s1_First_Next_Type()
    begin
        Check('SeqDescList', '10000:a:1', 'First Next Name=n1',
            '| 10000:a 20000:n1');
    end;

    [Test]
    procedure SeqDescList_Rows10000s1_Last_New_Type()
    begin
        Check('SeqDescList', '10000:a:1', 'Last New Name=n1',
            '| 10000:a 20000:n1');
    end;

    [Test]
    procedure SeqDescList_Rows10000s1_New_Type()
    begin
        Check('SeqDescList', '10000:a:1', 'New Name=n1',
            '| 10000:a 20000:n1');
    end;

    [Test]
    procedure SeqDescList_Rows10000s1_Newx2_Type()
    begin
        Check('SeqDescList', '10000:a:1', 'New New Name=n1',
            '| 10000:a 30000:n1');
    end;

    [Test]
    procedure SeqDescList_Rows10000s1_Type()
    begin
        Check('SeqDescList', '10000:a:1', 'Name=n1',
            '| 10000:n1');
    end;

    [Test]
    procedure SeqDescList_Rows10000s1_First_New_Type_New_TypeAgain()
    begin
        Check('SeqDescList', '10000:a:1', 'First New Name=n1 New Name=n2',
            '| 10000:a 20000:n1 30000:n2');
    end;

    [Test]
    procedure KeyDescList_Rows10000s1_First_New_Type()
    begin
        Check('KeyDescList', '10000:a:1', 'First New Name=n1',
            '| 10000:a 20000:n1');
    end;

    [Test]
    procedure KeyDescList_Rows10000s1_First_Newx2_Type()
    begin
        Check('KeyDescList', '10000:a:1', 'First New New Name=n1',
            '| 10000:a 30000:n1');
    end;

    [Test]
    procedure KeyDescList_Rows10000s1_First_Next_New_Type()
    begin
        Check('KeyDescList', '10000:a:1', 'First Next New Name=n1',
            '| 10000:a 30000:n1');
    end;

    [Test]
    procedure KeyDescList_Rows10000s1_First_Next_Newx2_Type()
    begin
        Check('KeyDescList', '10000:a:1', 'First Next New New Name=n1',
            '| 10000:a 40000:n1');
    end;

    [Test]
    procedure KeyDescList_Rows10000s1_First_Next_Type()
    begin
        Check('KeyDescList', '10000:a:1', 'First Next Name=n1',
            '| 10000:a 20000:n1');
    end;

    [Test]
    procedure KeyDescList_Rows10000s1_Last_New_Type()
    begin
        Check('KeyDescList', '10000:a:1', 'Last New Name=n1',
            '| 10000:a 20000:n1');
    end;

    [Test]
    procedure KeyDescList_Rows10000s1_New_Type()
    begin
        Check('KeyDescList', '10000:a:1', 'New Name=n1',
            '| 10000:a 20000:n1');
    end;

    [Test]
    procedure KeyDescList_Rows10000s1_Newx2_Type()
    begin
        Check('KeyDescList', '10000:a:1', 'New New Name=n1',
            '| 10000:a 30000:n1');
    end;

    [Test]
    procedure KeyDescList_Rows10000s1_Type()
    begin
        Check('KeyDescList', '10000:a:1', 'Name=n1',
            '| 10000:n1');
    end;

    [Test]
    procedure KeyDescList_Rows10000s1_First_New_Type_New_TypeAgain()
    begin
        Check('KeyDescList', '10000:a:1', 'First New Name=n1 New Name=n2',
            '| 10000:a 20000:n1 30000:n2');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s1_First_New_Type()
    begin
        Check('SeqAscPart', '10000:a:1', 'First New Name=n1',
            '| H1/10000:a H1/20000:n1');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s1_First_Newx2_Type()
    begin
        Check('SeqAscPart', '10000:a:1', 'First New New Name=n1',
            '| H1/10000:a H1/30000:n1');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s1_First_Next_New_Type()
    begin
        Check('SeqAscPart', '10000:a:1', 'First Next New Name=n1',
            '| H1/10000:a H1/30000:n1');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s1_First_Next_Newx2_Type()
    begin
        Check('SeqAscPart', '10000:a:1', 'First Next New New Name=n1',
            '| H1/10000:a H1/40000:n1');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s1_First_Next_Type()
    begin
        Check('SeqAscPart', '10000:a:1', 'First Next Name=n1',
            '| H1/10000:a H1/20000:n1');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s1_Last_New_Type()
    begin
        Check('SeqAscPart', '10000:a:1', 'Last New Name=n1',
            '| H1/10000:a H1/20000:n1');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s1_New_Type()
    begin
        Check('SeqAscPart', '10000:a:1', 'New Name=n1',
            '| H1/10000:a H1/20000:n1');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s1_Newx2_Type()
    begin
        Check('SeqAscPart', '10000:a:1', 'New New Name=n1',
            '| H1/10000:a H1/30000:n1');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s1_Type()
    begin
        Check('SeqAscPart', '10000:a:1', 'Name=n1',
            '| H1/10000:n1');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s1_First_New_Type_New_TypeAgain()
    begin
        Check('SeqAscPart', '10000:a:1', 'First New Name=n1 New Name=n2',
            '| H1/10000:a H1/20000:n1 H1/30000:n2');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s1_First_New_Type()
    begin
        Check('SeqDescPart', '10000:a:1', 'First New Name=n1',
            '| H1/10000:a H1/20000:n1');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s1_First_Newx2_Type()
    begin
        Check('SeqDescPart', '10000:a:1', 'First New New Name=n1',
            '| H1/10000:a H1/30000:n1');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s1_First_Next_New_Type()
    begin
        Check('SeqDescPart', '10000:a:1', 'First Next New Name=n1',
            '| H1/10000:a H1/30000:n1');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s1_First_Next_Newx2_Type()
    begin
        Check('SeqDescPart', '10000:a:1', 'First Next New New Name=n1',
            '| H1/10000:a H1/40000:n1');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s1_First_Next_Type()
    begin
        Check('SeqDescPart', '10000:a:1', 'First Next Name=n1',
            '| H1/10000:a H1/20000:n1');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s1_Last_New_Type()
    begin
        Check('SeqDescPart', '10000:a:1', 'Last New Name=n1',
            '| H1/10000:a H1/20000:n1');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s1_New_Type()
    begin
        Check('SeqDescPart', '10000:a:1', 'New Name=n1',
            '| H1/10000:a H1/20000:n1');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s1_Newx2_Type()
    begin
        Check('SeqDescPart', '10000:a:1', 'New New Name=n1',
            '| H1/10000:a H1/30000:n1');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s1_Type()
    begin
        Check('SeqDescPart', '10000:a:1', 'Name=n1',
            '| H1/10000:n1');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s1_First_New_Type_New_TypeAgain()
    begin
        Check('SeqDescPart', '10000:a:1', 'First New Name=n1 New Name=n2',
            '| H1/10000:a H1/20000:n1 H1/30000:n2');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s1_First_New_Type()
    begin
        Check('KeyDescPart', '10000:a:1', 'First New Name=n1',
            '| H1/10000:a H1/20000:n1');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s1_First_Newx2_Type()
    begin
        Check('KeyDescPart', '10000:a:1', 'First New New Name=n1',
            '| H1/10000:a H1/30000:n1');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s1_First_Next_New_Type()
    begin
        Check('KeyDescPart', '10000:a:1', 'First Next New Name=n1',
            '| H1/10000:a H1/30000:n1');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s1_First_Next_Newx2_Type()
    begin
        Check('KeyDescPart', '10000:a:1', 'First Next New New Name=n1',
            '| H1/10000:a H1/40000:n1');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s1_First_Next_Type()
    begin
        Check('KeyDescPart', '10000:a:1', 'First Next Name=n1',
            '| H1/10000:a H1/20000:n1');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s1_Last_New_Type()
    begin
        Check('KeyDescPart', '10000:a:1', 'Last New Name=n1',
            '| H1/10000:a H1/20000:n1');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s1_New_Type()
    begin
        Check('KeyDescPart', '10000:a:1', 'New Name=n1',
            '| H1/10000:a H1/20000:n1');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s1_Newx2_Type()
    begin
        Check('KeyDescPart', '10000:a:1', 'New New Name=n1',
            '| H1/10000:a H1/30000:n1');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s1_Type()
    begin
        Check('KeyDescPart', '10000:a:1', 'Name=n1',
            '| H1/10000:n1');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s1_First_New_Type_New_TypeAgain()
    begin
        Check('KeyDescPart', '10000:a:1', 'First New Name=n1 New Name=n2',
            '| H1/10000:a H1/20000:n1 H1/30000:n2');
    end;

    [Test]
    procedure SeqAscList_Rows10000s2_20000s1_First_New_Type()
    begin
        Check('SeqAscList', '10000:a:2 20000:b:1', 'First New Name=n1',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b');
    end;

    [Test]
    procedure SeqAscList_Rows10000s2_20000s1_First_Newx2_Type()
    begin
        Check('SeqAscList', '10000:a:2 20000:b:1', 'First New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b');
    end;

    [Test]
    procedure SeqAscList_Rows10000s2_20000s1_First_Next_New_Type()
    begin
        Check('SeqAscList', '10000:a:2 20000:b:1', 'First Next New Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure SeqAscList_Rows10000s2_20000s1_First_Next_Newx2_Type()
    begin
        Check('SeqAscList', '10000:a:2 20000:b:1', 'First Next New New Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure SeqAscList_Rows10000s2_20000s1_First_Nextx2_New_Type()
    begin
        Check('SeqAscList', '10000:a:2 20000:b:1', 'First Next Next New Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure SeqAscList_Rows10000s2_20000s1_First_Nextx2_Newx2_Type()
    begin
        Check('SeqAscList', '10000:a:2 20000:b:1', 'First Next Next New New Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure SeqAscList_Rows10000s1_20000s2_First_New_Type()
    begin
        Check('SeqAscList', '10000:a:1 20000:b:2', 'First New Name=n1',
            '| 10000:a 15000:n1 20000:b');
    end;

    [Test]
    procedure SeqAscList_Rows10000s1_20000s2_First_Newx2_Type()
    begin
        Check('SeqAscList', '10000:a:1 20000:b:2', 'First New New Name=n1',
            '| 10000:a 16666:n1 20000:b');
    end;

    [Test]
    procedure SeqAscList_Rows10000s1_20000s2_First_Next_New_Type()
    begin
        Check('SeqAscList', '10000:a:1 20000:b:2', 'First Next New Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure SeqAscList_Rows10000s1_20000s2_First_Next_Newx2_Type()
    begin
        Check('SeqAscList', '10000:a:1 20000:b:2', 'First Next New New Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure SeqAscList_Rows10000s1_20000s2_First_Nextx2_New_Type()
    begin
        Check('SeqAscList', '10000:a:1 20000:b:2', 'First Next Next New Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure SeqAscList_Rows10000s1_20000s2_First_Nextx2_Newx2_Type()
    begin
        Check('SeqAscList', '10000:a:1 20000:b:2', 'First Next Next New New Name=n1',
            '| 10000:a 20000:b 50000:n1');
    end;

    [Test]
    procedure SeqDescList_Rows10000s2_20000s1_First_New_Type()
    begin
        Check('SeqDescList', '10000:a:2 20000:b:1', 'First New Name=n1',
            '| 10000:a 15000:n1 20000:b');
    end;

    [Test]
    procedure SeqDescList_Rows10000s2_20000s1_First_Newx2_Type()
    begin
        Check('SeqDescList', '10000:a:2 20000:b:1', 'First New New Name=n1',
            '| 10000:a 16666:n1 20000:b');
    end;

    [Test]
    procedure SeqDescList_Rows10000s2_20000s1_First_Next_New_Type()
    begin
        Check('SeqDescList', '10000:a:2 20000:b:1', 'First Next New Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure SeqDescList_Rows10000s2_20000s1_First_Next_Newx2_Type()
    begin
        Check('SeqDescList', '10000:a:2 20000:b:1', 'First Next New New Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure SeqDescList_Rows10000s2_20000s1_First_Nextx2_New_Type()
    begin
        Check('SeqDescList', '10000:a:2 20000:b:1', 'First Next Next New Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure SeqDescList_Rows10000s2_20000s1_First_Nextx2_Newx2_Type()
    begin
        Check('SeqDescList', '10000:a:2 20000:b:1', 'First Next Next New New Name=n1',
            '| 10000:a 20000:b 50000:n1');
    end;

    [Test]
    procedure SeqDescList_Rows10000s1_20000s2_First_New_Type()
    begin
        Check('SeqDescList', '10000:a:1 20000:b:2', 'First New Name=n1',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b');
    end;

    [Test]
    procedure SeqDescList_Rows10000s1_20000s2_First_Newx2_Type()
    begin
        Check('SeqDescList', '10000:a:1 20000:b:2', 'First New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b');
    end;

    [Test]
    procedure SeqDescList_Rows10000s1_20000s2_First_Next_New_Type()
    begin
        Check('SeqDescList', '10000:a:1 20000:b:2', 'First Next New Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure SeqDescList_Rows10000s1_20000s2_First_Next_Newx2_Type()
    begin
        Check('SeqDescList', '10000:a:1 20000:b:2', 'First Next New New Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure SeqDescList_Rows10000s1_20000s2_First_Nextx2_New_Type()
    begin
        Check('SeqDescList', '10000:a:1 20000:b:2', 'First Next Next New Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure SeqDescList_Rows10000s1_20000s2_First_Nextx2_Newx2_Type()
    begin
        Check('SeqDescList', '10000:a:1 20000:b:2', 'First Next Next New New Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure KeyDescList_Rows10000s2_20000s1_First_New_Type()
    begin
        Check('KeyDescList', '10000:a:2 20000:b:1', 'First New Name=n1',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b');
    end;

    [Test]
    procedure KeyDescList_Rows10000s2_20000s1_First_Newx2_Type()
    begin
        Check('KeyDescList', '10000:a:2 20000:b:1', 'First New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b');
    end;

    [Test]
    procedure KeyDescList_Rows10000s2_20000s1_First_Next_New_Type()
    begin
        Check('KeyDescList', '10000:a:2 20000:b:1', 'First Next New Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure KeyDescList_Rows10000s2_20000s1_First_Next_Newx2_Type()
    begin
        Check('KeyDescList', '10000:a:2 20000:b:1', 'First Next New New Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure KeyDescList_Rows10000s2_20000s1_First_Nextx2_New_Type()
    begin
        Check('KeyDescList', '10000:a:2 20000:b:1', 'First Next Next New Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure KeyDescList_Rows10000s2_20000s1_First_Nextx2_Newx2_Type()
    begin
        Check('KeyDescList', '10000:a:2 20000:b:1', 'First Next Next New New Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure KeyDescList_Rows10000s1_20000s2_First_New_Type()
    begin
        Check('KeyDescList', '10000:a:1 20000:b:2', 'First New Name=n1',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b');
    end;

    [Test]
    procedure KeyDescList_Rows10000s1_20000s2_First_Newx2_Type()
    begin
        Check('KeyDescList', '10000:a:1 20000:b:2', 'First New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b');
    end;

    [Test]
    procedure KeyDescList_Rows10000s1_20000s2_First_Next_New_Type()
    begin
        Check('KeyDescList', '10000:a:1 20000:b:2', 'First Next New Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure KeyDescList_Rows10000s1_20000s2_First_Next_Newx2_Type()
    begin
        Check('KeyDescList', '10000:a:1 20000:b:2', 'First Next New New Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure KeyDescList_Rows10000s1_20000s2_First_Nextx2_New_Type()
    begin
        Check('KeyDescList', '10000:a:1 20000:b:2', 'First Next Next New Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure KeyDescList_Rows10000s1_20000s2_First_Nextx2_Newx2_Type()
    begin
        Check('KeyDescList', '10000:a:1 20000:b:2', 'First Next Next New New Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s2_20000s1_First_New_Type()
    begin
        Check('SeqAscPart', '10000:a:2 20000:b:1', 'First New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s2_20000s1_First_Newx2_Type()
    begin
        Check('SeqAscPart', '10000:a:2 20000:b:1', 'First New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s2_20000s1_First_Next_New_Type()
    begin
        Check('SeqAscPart', '10000:a:2 20000:b:1', 'First Next New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s2_20000s1_First_Next_Newx2_Type()
    begin
        Check('SeqAscPart', '10000:a:2 20000:b:1', 'First Next New New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s2_20000s1_First_Nextx2_New_Type()
    begin
        Check('SeqAscPart', '10000:a:2 20000:b:1', 'First Next Next New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s2_20000s1_First_Nextx2_Newx2_Type()
    begin
        Check('SeqAscPart', '10000:a:2 20000:b:1', 'First Next Next New New Name=n1',
            '| H1/10000:a H1/20000:b H1/40000:n1');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s1_20000s2_First_New_Type()
    begin
        Check('SeqAscPart', '10000:a:1 20000:b:2', 'First New Name=n1',
            '| H1/10000:a H1/15000:n1 H1/20000:b');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s1_20000s2_First_Newx2_Type()
    begin
        Check('SeqAscPart', '10000:a:1 20000:b:2', 'First New New Name=n1',
            '| H1/10000:a H1/16666:n1 H1/20000:b');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s1_20000s2_First_Next_New_Type()
    begin
        Check('SeqAscPart', '10000:a:1 20000:b:2', 'First Next New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s1_20000s2_First_Next_Newx2_Type()
    begin
        Check('SeqAscPart', '10000:a:1 20000:b:2', 'First Next New New Name=n1',
            '| H1/10000:a H1/20000:b H1/40000:n1');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s1_20000s2_First_Nextx2_New_Type()
    begin
        Check('SeqAscPart', '10000:a:1 20000:b:2', 'First Next Next New Name=n1',
            '| H1/10000:a H1/20000:b H1/40000:n1');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s1_20000s2_First_Nextx2_Newx2_Type()
    begin
        Check('SeqAscPart', '10000:a:1 20000:b:2', 'First Next Next New New Name=n1',
            '| H1/10000:a H1/20000:b H1/50000:n1');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s2_20000s1_First_New_Type()
    begin
        Check('SeqDescPart', '10000:a:2 20000:b:1', 'First New Name=n1',
            '| H1/10000:a H1/15000:n1 H1/20000:b');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s2_20000s1_First_Newx2_Type()
    begin
        Check('SeqDescPart', '10000:a:2 20000:b:1', 'First New New Name=n1',
            '| H1/10000:a H1/16666:n1 H1/20000:b');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s2_20000s1_First_Next_New_Type()
    begin
        Check('SeqDescPart', '10000:a:2 20000:b:1', 'First Next New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s2_20000s1_First_Next_Newx2_Type()
    begin
        Check('SeqDescPart', '10000:a:2 20000:b:1', 'First Next New New Name=n1',
            '| H1/10000:a H1/20000:b H1/40000:n1');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s2_20000s1_First_Nextx2_New_Type()
    begin
        Check('SeqDescPart', '10000:a:2 20000:b:1', 'First Next Next New Name=n1',
            '| H1/10000:a H1/20000:b H1/40000:n1');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s2_20000s1_First_Nextx2_Newx2_Type()
    begin
        Check('SeqDescPart', '10000:a:2 20000:b:1', 'First Next Next New New Name=n1',
            '| H1/10000:a H1/20000:b H1/50000:n1');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s1_20000s2_First_New_Type()
    begin
        Check('SeqDescPart', '10000:a:1 20000:b:2', 'First New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s1_20000s2_First_Newx2_Type()
    begin
        Check('SeqDescPart', '10000:a:1 20000:b:2', 'First New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s1_20000s2_First_Next_New_Type()
    begin
        Check('SeqDescPart', '10000:a:1 20000:b:2', 'First Next New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s1_20000s2_First_Next_Newx2_Type()
    begin
        Check('SeqDescPart', '10000:a:1 20000:b:2', 'First Next New New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s1_20000s2_First_Nextx2_New_Type()
    begin
        Check('SeqDescPart', '10000:a:1 20000:b:2', 'First Next Next New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s1_20000s2_First_Nextx2_Newx2_Type()
    begin
        Check('SeqDescPart', '10000:a:1 20000:b:2', 'First Next Next New New Name=n1',
            '| H1/10000:a H1/20000:b H1/40000:n1');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s2_20000s1_First_New_Type()
    begin
        Check('KeyDescPart', '10000:a:2 20000:b:1', 'First New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s2_20000s1_First_Newx2_Type()
    begin
        Check('KeyDescPart', '10000:a:2 20000:b:1', 'First New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s2_20000s1_First_Next_New_Type()
    begin
        Check('KeyDescPart', '10000:a:2 20000:b:1', 'First Next New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s2_20000s1_First_Next_Newx2_Type()
    begin
        Check('KeyDescPart', '10000:a:2 20000:b:1', 'First Next New New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s2_20000s1_First_Nextx2_New_Type()
    begin
        Check('KeyDescPart', '10000:a:2 20000:b:1', 'First Next Next New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s2_20000s1_First_Nextx2_Newx2_Type()
    begin
        Check('KeyDescPart', '10000:a:2 20000:b:1', 'First Next Next New New Name=n1',
            '| H1/10000:a H1/20000:b H1/40000:n1');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s1_20000s2_First_New_Type()
    begin
        Check('KeyDescPart', '10000:a:1 20000:b:2', 'First New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s1_20000s2_First_Newx2_Type()
    begin
        Check('KeyDescPart', '10000:a:1 20000:b:2', 'First New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s1_20000s2_First_Next_New_Type()
    begin
        Check('KeyDescPart', '10000:a:1 20000:b:2', 'First Next New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s1_20000s2_First_Next_Newx2_Type()
    begin
        Check('KeyDescPart', '10000:a:1 20000:b:2', 'First Next New New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s1_20000s2_First_Nextx2_New_Type()
    begin
        Check('KeyDescPart', '10000:a:1 20000:b:2', 'First Next Next New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s1_20000s2_First_Nextx2_Newx2_Type()
    begin
        Check('KeyDescPart', '10000:a:1 20000:b:2', 'First Next Next New New Name=n1',
            '| H1/10000:a H1/20000:b H1/40000:n1');
    end;

    [Test]
    procedure SeqAscList_Rows10000s3_20000s1_30000s2_First_New_Type()
    begin
        Check('SeqAscList', '10000:a:3 20000:b:1 30000:c:2', 'First New Name=n1',
            '| 10000:a 20000:b 25000:n1 30000:c');
    end;

    [Test]
    procedure SeqAscList_Rows10000s3_20000s1_30000s2_First_Newx2_Type()
    begin
        Check('SeqAscList', '10000:a:3 20000:b:1 30000:c:2', 'First New New Name=n1',
            '| 10000:a 20000:b 26666:n1 30000:c');
    end;

    [Test]
    procedure SeqAscList_Rows10000s3_20000s1_30000s2_First_Newx3_Type()
    begin
        Check('SeqAscList', '10000:a:3 20000:b:1 30000:c:2', 'First New New New Name=n1',
            '| 10000:a 20000:b 27500:n1 30000:c');
    end;

    [Test]
    procedure SeqAscList_Rows10000s3_20000s1_30000s2_First_Next_New_Type()
    begin
        Check('SeqAscList', '10000:a:3 20000:b:1 30000:c:2', 'First Next New Name=n1',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b 30000:c');
    end;

    [Test]
    procedure SeqAscList_Rows10000s3_20000s1_30000s2_First_Next_Newx2_Type()
    begin
        Check('SeqAscList', '10000:a:3 20000:b:1 30000:c:2', 'First Next New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b 30000:c');
    end;

    [Test]
    procedure SeqAscList_Rows10000s3_20000s1_30000s2_First_Nextx2_New_Type()
    begin
        Check('SeqAscList', '10000:a:3 20000:b:1 30000:c:2', 'First Next Next New Name=n1',
            '| 10000:a 20000:b 25000:n1 30000:c');
    end;

    [Test]
    procedure SeqAscList_Rows10000s3_20000s1_30000s2_First_Nextx3_New_Type()
    begin
        Check('SeqAscList', '10000:a:3 20000:b:1 30000:c:2', 'First Next Next Next New Name=n1',
            '| 10000:a 20000:b 30000:c 40000:n1');
    end;

    [Test]
    procedure SeqAscList_Rows10000s3_20000s1_30000s2_First_Nextx3_Newx2_Type()
    begin
        Check('SeqAscList', '10000:a:3 20000:b:1 30000:c:2', 'First Next Next Next New New Name=n1',
            '| 10000:a 20000:b 30000:c 40000:n1');
    end;

    [Test]
    procedure SeqAscList_Rows10000s3_20000s1_30000s2_New_Type()
    begin
        Check('SeqAscList', '10000:a:3 20000:b:1 30000:c:2', 'New Name=n1',
            '| 10000:a 20000:b 25000:n1 30000:c');
    end;

    [Test]
    procedure SeqAscList_Rows10000s3_20000s1_30000s2_Newx2_Type()
    begin
        Check('SeqAscList', '10000:a:3 20000:b:1 30000:c:2', 'New New Name=n1',
            '| 10000:a 20000:b 26666:n1 30000:c');
    end;

    [Test]
    procedure SeqAscList_Rows10000s3_20000s1_30000s2_First_New_Type_New_TypeAgain()
    begin
        Check('SeqAscList', '10000:a:3 20000:b:1 30000:c:2', 'First New Name=n1 New Name=n2',
            '| 10000:a 20000:b 25000:n1 27500:n2 30000:c');
    end;

    [Test]
    procedure SeqAscList_Rows10000s3_20000s1_30000s2_First_Next_New_Type_New_TypeAgain()
    begin
        Check('SeqAscList', '10000:a:3 20000:b:1 30000:c:2', 'First Next New Name=n1 New Name=n2',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b 30000:c');
    end;

    [Test]
    procedure SeqDescList_Rows10000s3_20000s1_30000s2_First_New_Type()
    begin
        Check('SeqDescList', '10000:a:3 20000:b:1 30000:c:2', 'First New Name=n1',
            '| 10000:a 20000:b 25000:n1 30000:c');
    end;

    [Test]
    procedure SeqDescList_Rows10000s3_20000s1_30000s2_First_Newx2_Type()
    begin
        Check('SeqDescList', '10000:a:3 20000:b:1 30000:c:2', 'First New New Name=n1',
            '| 10000:a 20000:b 23332:n1 30000:c');
    end;

    [Test]
    procedure SeqDescList_Rows10000s3_20000s1_30000s2_First_Newx3_Type()
    begin
        Check('SeqDescList', '10000:a:3 20000:b:1 30000:c:2', 'First New New New Name=n1',
            '| 10000:a 20000:b 25000:n1 30000:c');
    end;

    [Test]
    procedure SeqDescList_Rows10000s3_20000s1_30000s2_First_Next_New_Type()
    begin
        Check('SeqDescList', '10000:a:3 20000:b:1 30000:c:2', 'First Next New Name=n1',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b 30000:c');
    end;

    [Test]
    procedure SeqDescList_Rows10000s3_20000s1_30000s2_First_Next_Newx2_Type()
    begin
        Check('SeqDescList', '10000:a:3 20000:b:1 30000:c:2', 'First Next New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b 30000:c');
    end;

    [Test]
    procedure SeqDescList_Rows10000s3_20000s1_30000s2_First_Nextx2_New_Type()
    begin
        Check('SeqDescList', '10000:a:3 20000:b:1 30000:c:2', 'First Next Next New Name=n1',
            '| 10000:a 20000:b 30000:c 40000:n1');
    end;

    [Test]
    procedure SeqDescList_Rows10000s3_20000s1_30000s2_First_Nextx3_New_Type()
    begin
        Check('SeqDescList', '10000:a:3 20000:b:1 30000:c:2', 'First Next Next Next New Name=n1',
            '| 10000:a 20000:b 30000:c 40000:n1');
    end;

    [Test]
    procedure SeqDescList_Rows10000s3_20000s1_30000s2_First_Nextx3_Newx2_Type()
    begin
        Check('SeqDescList', '10000:a:3 20000:b:1 30000:c:2', 'First Next Next Next New New Name=n1',
            '| 10000:a 20000:b 30000:c 50000:n1');
    end;

    [Test]
    procedure SeqDescList_Rows10000s3_20000s1_30000s2_New_Type()
    begin
        Check('SeqDescList', '10000:a:3 20000:b:1 30000:c:2', 'New Name=n1',
            '| 10000:a 20000:b 25000:n1 30000:c');
    end;

    [Test]
    procedure SeqDescList_Rows10000s3_20000s1_30000s2_Newx2_Type()
    begin
        Check('SeqDescList', '10000:a:3 20000:b:1 30000:c:2', 'New New Name=n1',
            '| 10000:a 20000:b 23332:n1 30000:c');
    end;

    [Test]
    procedure SeqDescList_Rows10000s3_20000s1_30000s2_First_New_Type_New_TypeAgain()
    begin
        Check('SeqDescList', '10000:a:3 20000:b:1 30000:c:2', 'First New Name=n1 New Name=n2',
            '| 10000:a 20000:b 25000:n1 27500:n2 30000:c');
    end;

    [Test]
    procedure SeqDescList_Rows10000s3_20000s1_30000s2_First_Next_New_Type_New_TypeAgain()
    begin
        Check('SeqDescList', '10000:a:3 20000:b:1 30000:c:2', 'First Next New Name=n1 New Name=n2',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b 30000:c');
    end;

    [Test]
    procedure KeyDescList_Rows10000s3_20000s1_30000s2_First_New_Type()
    begin
        Check('KeyDescList', '10000:a:3 20000:b:1 30000:c:2', 'First New Name=n1',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b 30000:c');
    end;

    [Test]
    procedure KeyDescList_Rows10000s3_20000s1_30000s2_First_Newx2_Type()
    begin
        Check('KeyDescList', '10000:a:3 20000:b:1 30000:c:2', 'First New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b 30000:c');
    end;

    [Test]
    procedure KeyDescList_Rows10000s3_20000s1_30000s2_First_Newx3_Type()
    begin
        Check('KeyDescList', '10000:a:3 20000:b:1 30000:c:2', 'First New New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b 30000:c');
    end;

    [Test]
    procedure KeyDescList_Rows10000s3_20000s1_30000s2_First_Next_New_Type()
    begin
        Check('KeyDescList', '10000:a:3 20000:b:1 30000:c:2', 'First Next New Name=n1',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b 30000:c');
    end;

    [Test]
    procedure KeyDescList_Rows10000s3_20000s1_30000s2_First_Next_Newx2_Type()
    begin
        Check('KeyDescList', '10000:a:3 20000:b:1 30000:c:2', 'First Next New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b 30000:c');
    end;

    [Test]
    procedure KeyDescList_Rows10000s3_20000s1_30000s2_First_Nextx2_New_Type()
    begin
        Check('KeyDescList', '10000:a:3 20000:b:1 30000:c:2', 'First Next Next New Name=n1',
            '| 10000:a 20000:b 25000:n1 30000:c');
    end;

    [Test]
    procedure KeyDescList_Rows10000s3_20000s1_30000s2_First_Nextx3_New_Type()
    begin
        Check('KeyDescList', '10000:a:3 20000:b:1 30000:c:2', 'First Next Next Next New Name=n1',
            '| 10000:a 20000:b 30000:c 40000:n1');
    end;

    [Test]
    procedure KeyDescList_Rows10000s3_20000s1_30000s2_First_Nextx3_Newx2_Type()
    begin
        Check('KeyDescList', '10000:a:3 20000:b:1 30000:c:2', 'First Next Next Next New New Name=n1',
            '| 10000:a 20000:b 30000:c 40000:n1');
    end;

    [Test]
    procedure KeyDescList_Rows10000s3_20000s1_30000s2_New_Type()
    begin
        Check('KeyDescList', '10000:a:3 20000:b:1 30000:c:2', 'New Name=n1',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b 30000:c');
    end;

    [Test]
    procedure KeyDescList_Rows10000s3_20000s1_30000s2_Newx2_Type()
    begin
        Check('KeyDescList', '10000:a:3 20000:b:1 30000:c:2', 'New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b 30000:c');
    end;

    [Test]
    procedure KeyDescList_Rows10000s3_20000s1_30000s2_First_New_Type_New_TypeAgain()
    begin
        Check('KeyDescList', '10000:a:3 20000:b:1 30000:c:2', 'First New Name=n1 New Name=n2',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b 30000:c');
    end;

    [Test]
    procedure KeyDescList_Rows10000s3_20000s1_30000s2_First_Next_New_Type_New_TypeAgain()
    begin
        Check('KeyDescList', '10000:a:3 20000:b:1 30000:c:2', 'First Next New Name=n1 New Name=n2',
            '!New The line cannot be split. [TestWrapped] | 10000:a 20000:b 30000:c');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s3_20000s1_30000s2_First_New_Type()
    begin
        Check('SeqAscPart', '10000:a:3 20000:b:1 30000:c:2', 'First New Name=n1',
            '| H1/10000:a H1/20000:b H1/25000:n1 H1/30000:c');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s3_20000s1_30000s2_First_Newx2_Type()
    begin
        Check('SeqAscPart', '10000:a:3 20000:b:1 30000:c:2', 'First New New Name=n1',
            '| H1/10000:a H1/20000:b H1/26666:n1 H1/30000:c');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s3_20000s1_30000s2_First_Newx3_Type()
    begin
        Check('SeqAscPart', '10000:a:3 20000:b:1 30000:c:2', 'First New New New Name=n1',
            '| H1/10000:a H1/20000:b H1/27500:n1 H1/30000:c');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s3_20000s1_30000s2_First_Next_New_Type()
    begin
        Check('SeqAscPart', '10000:a:3 20000:b:1 30000:c:2', 'First Next New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b H1/30000:c');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s3_20000s1_30000s2_First_Next_Newx2_Type()
    begin
        Check('SeqAscPart', '10000:a:3 20000:b:1 30000:c:2', 'First Next New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b H1/30000:c');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s3_20000s1_30000s2_First_Nextx2_New_Type()
    begin
        Check('SeqAscPart', '10000:a:3 20000:b:1 30000:c:2', 'First Next Next New Name=n1',
            '| H1/10000:a H1/20000:b H1/25000:n1 H1/30000:c');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s3_20000s1_30000s2_First_Nextx3_New_Type()
    begin
        Check('SeqAscPart', '10000:a:3 20000:b:1 30000:c:2', 'First Next Next Next New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:c H1/40000:n1');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s3_20000s1_30000s2_First_Nextx3_Newx2_Type()
    begin
        Check('SeqAscPart', '10000:a:3 20000:b:1 30000:c:2', 'First Next Next Next New New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:c H1/40000:n1');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s3_20000s1_30000s2_New_Type()
    begin
        Check('SeqAscPart', '10000:a:3 20000:b:1 30000:c:2', 'New Name=n1',
            '| H1/10000:a H1/20000:b H1/25000:n1 H1/30000:c');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s3_20000s1_30000s2_Newx2_Type()
    begin
        Check('SeqAscPart', '10000:a:3 20000:b:1 30000:c:2', 'New New Name=n1',
            '| H1/10000:a H1/20000:b H1/26666:n1 H1/30000:c');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s3_20000s1_30000s2_First_New_Type_New_TypeAgain()
    begin
        Check('SeqAscPart', '10000:a:3 20000:b:1 30000:c:2', 'First New Name=n1 New Name=n2',
            '| H1/10000:a H1/20000:b H1/25000:n1 H1/27500:n2 H1/30000:c');
    end;

    [Test]
    procedure SeqAscPart_Rows10000s3_20000s1_30000s2_First_Next_New_Type_New_TypeAgain()
    begin
        Check('SeqAscPart', '10000:a:3 20000:b:1 30000:c:2', 'First Next New Name=n1 New Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b H1/30000:c');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s3_20000s1_30000s2_First_New_Type()
    begin
        Check('SeqDescPart', '10000:a:3 20000:b:1 30000:c:2', 'First New Name=n1',
            '| H1/10000:a H1/20000:b H1/25000:n1 H1/30000:c');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s3_20000s1_30000s2_First_Newx2_Type()
    begin
        Check('SeqDescPart', '10000:a:3 20000:b:1 30000:c:2', 'First New New Name=n1',
            '| H1/10000:a H1/20000:b H1/23332:n1 H1/30000:c');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s3_20000s1_30000s2_First_Newx3_Type()
    begin
        Check('SeqDescPart', '10000:a:3 20000:b:1 30000:c:2', 'First New New New Name=n1',
            '| H1/10000:a H1/20000:b H1/25000:n1 H1/30000:c');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s3_20000s1_30000s2_First_Next_New_Type()
    begin
        Check('SeqDescPart', '10000:a:3 20000:b:1 30000:c:2', 'First Next New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b H1/30000:c');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s3_20000s1_30000s2_First_Next_Newx2_Type()
    begin
        Check('SeqDescPart', '10000:a:3 20000:b:1 30000:c:2', 'First Next New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b H1/30000:c');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s3_20000s1_30000s2_First_Nextx2_New_Type()
    begin
        Check('SeqDescPart', '10000:a:3 20000:b:1 30000:c:2', 'First Next Next New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:c H1/40000:n1');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s3_20000s1_30000s2_First_Nextx3_New_Type()
    begin
        Check('SeqDescPart', '10000:a:3 20000:b:1 30000:c:2', 'First Next Next Next New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:c H1/40000:n1');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s3_20000s1_30000s2_First_Nextx3_Newx2_Type()
    begin
        Check('SeqDescPart', '10000:a:3 20000:b:1 30000:c:2', 'First Next Next Next New New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:c H1/50000:n1');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s3_20000s1_30000s2_New_Type()
    begin
        Check('SeqDescPart', '10000:a:3 20000:b:1 30000:c:2', 'New Name=n1',
            '| H1/10000:a H1/20000:b H1/25000:n1 H1/30000:c');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s3_20000s1_30000s2_Newx2_Type()
    begin
        Check('SeqDescPart', '10000:a:3 20000:b:1 30000:c:2', 'New New Name=n1',
            '| H1/10000:a H1/20000:b H1/23332:n1 H1/30000:c');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s3_20000s1_30000s2_First_New_Type_New_TypeAgain()
    begin
        Check('SeqDescPart', '10000:a:3 20000:b:1 30000:c:2', 'First New Name=n1 New Name=n2',
            '| H1/10000:a H1/20000:b H1/25000:n1 H1/27500:n2 H1/30000:c');
    end;

    [Test]
    procedure SeqDescPart_Rows10000s3_20000s1_30000s2_First_Next_New_Type_New_TypeAgain()
    begin
        Check('SeqDescPart', '10000:a:3 20000:b:1 30000:c:2', 'First Next New Name=n1 New Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b H1/30000:c');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s3_20000s1_30000s2_First_New_Type()
    begin
        Check('KeyDescPart', '10000:a:3 20000:b:1 30000:c:2', 'First New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b H1/30000:c');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s3_20000s1_30000s2_First_Newx2_Type()
    begin
        Check('KeyDescPart', '10000:a:3 20000:b:1 30000:c:2', 'First New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b H1/30000:c');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s3_20000s1_30000s2_First_Newx3_Type()
    begin
        Check('KeyDescPart', '10000:a:3 20000:b:1 30000:c:2', 'First New New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b H1/30000:c');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s3_20000s1_30000s2_First_Next_New_Type()
    begin
        Check('KeyDescPart', '10000:a:3 20000:b:1 30000:c:2', 'First Next New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b H1/30000:c');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s3_20000s1_30000s2_First_Next_Newx2_Type()
    begin
        Check('KeyDescPart', '10000:a:3 20000:b:1 30000:c:2', 'First Next New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b H1/30000:c');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s3_20000s1_30000s2_First_Nextx2_New_Type()
    begin
        Check('KeyDescPart', '10000:a:3 20000:b:1 30000:c:2', 'First Next Next New Name=n1',
            '| H1/10000:a H1/20000:b H1/25000:n1 H1/30000:c');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s3_20000s1_30000s2_First_Nextx3_New_Type()
    begin
        Check('KeyDescPart', '10000:a:3 20000:b:1 30000:c:2', 'First Next Next Next New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:c H1/40000:n1');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s3_20000s1_30000s2_First_Nextx3_Newx2_Type()
    begin
        Check('KeyDescPart', '10000:a:3 20000:b:1 30000:c:2', 'First Next Next Next New New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:c H1/40000:n1');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s3_20000s1_30000s2_New_Type()
    begin
        Check('KeyDescPart', '10000:a:3 20000:b:1 30000:c:2', 'New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b H1/30000:c');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s3_20000s1_30000s2_Newx2_Type()
    begin
        Check('KeyDescPart', '10000:a:3 20000:b:1 30000:c:2', 'New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b H1/30000:c');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s3_20000s1_30000s2_First_New_Type_New_TypeAgain()
    begin
        Check('KeyDescPart', '10000:a:3 20000:b:1 30000:c:2', 'First New Name=n1 New Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b H1/30000:c');
    end;

    [Test]
    procedure KeyDescPart_Rows10000s3_20000s1_30000s2_First_Next_New_Type_New_TypeAgain()
    begin
        Check('KeyDescPart', '10000:a:3 20000:b:1 30000:c:2', 'First Next New Name=n1 New Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H1/20000:b H1/30000:c');
    end;

    [Test]
    procedure SeqAscList_Rows10s1_11s2_First_TryNewLookx2()
    begin
        Check('SeqAscList', '10:a:1 11:b:2', 'First New? See New? See',
            'New?The line cannot be split. [TestWrapped] at=11/b New?fine at=0/ | 10:a 11:b');
    end;

    [Test]
    procedure SeqAscList_Rows10s1_11s2_First_Next_TryNewLookx2()
    begin
        Check('SeqAscList', '10:a:1 11:b:2', 'First Next New? See New? See',
            'New?fine at=0/ New?fine at=0/ | 10:a 11:b');
    end;

    [Test]
    procedure SeqDescList_Rows10s1_11s2_First_TryNewLookx2()
    begin
        Check('SeqDescList', '10:a:1 11:b:2', 'First New? See New? See',
            'New?The line cannot be split. [TestWrapped] at=10/a New?fine at=0/ | 10:a 11:b');
    end;

    [Test]
    procedure SeqDescList_Rows10s1_11s2_First_Next_TryNewLookx2()
    begin
        Check('SeqDescList', '10:a:1 11:b:2', 'First Next New? See New? See',
            'New?fine at=0/ New?fine at=0/ | 10:a 11:b');
    end;

    [Test]
    procedure KeyDescList_Rows10s1_11s2_First_TryNewLookx2()
    begin
        Check('KeyDescList', '10:a:1 11:b:2', 'First New? See New? See',
            'New?The line cannot be split. [TestWrapped] at=10/a New?fine at=0/ | 10:a 11:b');
    end;

    [Test]
    procedure KeyDescList_Rows10s1_11s2_First_Next_TryNewLookx2()
    begin
        Check('KeyDescList', '10:a:1 11:b:2', 'First Next New? See New? See',
            'New?fine at=0/ New?fine at=0/ | 10:a 11:b');
    end;

    [Test]
    procedure SeqAscPart_Rows10s1_11s2_First_TryNewLookx2()
    begin
        Check('SeqAscPart', '10:a:1 11:b:2', 'First New? See New? See',
            'New?The line cannot be split. [TestWrapped] at=11/b New?fine at=0/ | H1/10:a H1/11:b');
    end;

    [Test]
    procedure SeqAscPart_Rows10s1_11s2_First_Next_TryNewLookx2()
    begin
        Check('SeqAscPart', '10:a:1 11:b:2', 'First Next New? See New? See',
            'New?fine at=0/ New?fine at=0/ | H1/10:a H1/11:b');
    end;

    [Test]
    procedure SeqDescPart_Rows10s1_11s2_First_TryNewLookx2()
    begin
        Check('SeqDescPart', '10:a:1 11:b:2', 'First New? See New? See',
            'New?The line cannot be split. [TestWrapped] at=10/a New?fine at=0/ | H1/10:a H1/11:b');
    end;

    [Test]
    procedure SeqDescPart_Rows10s1_11s2_First_Next_TryNewLookx2()
    begin
        Check('SeqDescPart', '10:a:1 11:b:2', 'First Next New? See New? See',
            'New?fine at=0/ New?fine at=0/ | H1/10:a H1/11:b');
    end;

    [Test]
    procedure KeyDescPart_Rows10s1_11s2_First_TryNewLookx2()
    begin
        Check('KeyDescPart', '10:a:1 11:b:2', 'First New? See New? See',
            'New?The line cannot be split. [TestWrapped] at=10/a New?fine at=0/ | H1/10:a H1/11:b');
    end;

    [Test]
    procedure KeyDescPart_Rows10s1_11s2_First_Next_TryNewLookx2()
    begin
        Check('KeyDescPart', '10:a:1 11:b:2', 'First Next New? See New? See',
            'New?fine at=0/ New?fine at=0/ | H1/10:a H1/11:b');
    end;

    local procedure Check(Kind: Text; Seed: Text; Steps: Text; Expected: Text)
    var
        PageSteps: Codeunit "ASN Page Steps";
    begin
        Assert.AreEqual(Expected, PageSteps.Run(Kind, Seed, Steps), Steps);
    end;
}
