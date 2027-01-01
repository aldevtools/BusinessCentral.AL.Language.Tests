// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autosplitkey-property
// Scope: in-scope
// Fixtures used: ASN Big Row, ASN Big Line, ASN Decimal Row, ASN Decimal Line, their pages, ASN Page Steps; shared Assert (60021)
// local object: the pages set AutoSplitKey and the step runner commits.
// BC versions: 27.5+
// Probe: written against BC 28.5.
// A BigInteger and a Decimal line number follow the Integer rules; Decimal keeps the fraction.
// Each test runs one list of steps through "ASN Page Steps" (see its summary for the notation) and asserts what BC noted
// and the rows stored at the end.

codeunit 94406 "ASN Numbering Key Type"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure BigList_Rows10000_20000_Last_New_Type()
    begin
        Check('BigList', '10000:a:X 20000:b:X', 'Last New Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_20000_Last_Newx2_Type()
    begin
        Check('BigList', '10000:a:X 20000:b:X', 'Last New New Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_20000_Last_Newx3_Type()
    begin
        Check('BigList', '10000:a:X 20000:b:X', 'Last New New New Name=n1',
            '| 10000:a 20000:b 50000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_20000_First_New_Type()
    begin
        Check('BigList', '10000:a:X 20000:b:X', 'First New Name=n1',
            '| 10000:a 15000:n1 20000:b');
    end;

    [Test]
    procedure BigList_Rows10000_20000_First_Newx2_Type()
    begin
        Check('BigList', '10000:a:X 20000:b:X', 'First New New Name=n1',
            '| 10000:a 16666:n1 20000:b');
    end;

    [Test]
    procedure BigList_Rows10000_20000_First_Newx3_Type()
    begin
        Check('BigList', '10000:a:X 20000:b:X', 'First New New New Name=n1',
            '| 10000:a 17500:n1 20000:b');
    end;

    [Test]
    procedure BigList_Rows10000_20000_New_Type()
    begin
        Check('BigList', '10000:a:X 20000:b:X', 'New Name=n1',
            '| 10000:a 15000:n1 20000:b');
    end;

    [Test]
    procedure BigList_Rows10000_20000_Newx2_Type()
    begin
        Check('BigList', '10000:a:X 20000:b:X', 'New New Name=n1',
            '| 10000:a 16666:n1 20000:b');
    end;

    [Test]
    procedure DecList_Rows10000_20000_Last_New_Type()
    begin
        Check('DecList', '10000:a:X 20000:b:X', 'Last New Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure DecList_Rows10000_20000_Last_Newx2_Type()
    begin
        Check('DecList', '10000:a:X 20000:b:X', 'Last New New Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure DecList_Rows10000_20000_Last_Newx3_Type()
    begin
        Check('DecList', '10000:a:X 20000:b:X', 'Last New New New Name=n1',
            '| 10000:a 20000:b 50000:n1');
    end;

    [Test]
    procedure DecList_Rows10000_20000_First_New_Type()
    begin
        Check('DecList', '10000:a:X 20000:b:X', 'First New Name=n1',
            '| 10000:a 15000:n1 20000:b');
    end;

    [Test]
    procedure DecList_Rows10000_20000_First_Newx2_Type()
    begin
        Check('DecList', '10000:a:X 20000:b:X', 'First New New Name=n1',
            '| 10000:a 16666.6666666666667:n1 20000:b');
    end;

    [Test]
    procedure DecList_Rows10000_20000_First_Newx3_Type()
    begin
        Check('DecList', '10000:a:X 20000:b:X', 'First New New New Name=n1',
            '| 10000:a 17500:n1 20000:b');
    end;

    [Test]
    procedure DecList_Rows10000_20000_New_Type()
    begin
        Check('DecList', '10000:a:X 20000:b:X', 'New Name=n1',
            '| 10000:a 15000:n1 20000:b');
    end;

    [Test]
    procedure DecList_Rows10000_20000_Newx2_Type()
    begin
        Check('DecList', '10000:a:X 20000:b:X', 'New New Name=n1',
            '| 10000:a 16666.6666666666667:n1 20000:b');
    end;

    [Test]
    procedure BigPart_Rows10000_20000_Last_New_Type()
    begin
        Check('BigPart', '10000:a:X 20000:b:X', 'Last New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure BigPart_Rows10000_20000_Last_Newx2_Type()
    begin
        Check('BigPart', '10000:a:X 20000:b:X', 'Last New New Name=n1',
            '| H1/10000:a H1/20000:b H1/40000:n1');
    end;

    [Test]
    procedure BigPart_Rows10000_20000_Last_Newx3_Type()
    begin
        Check('BigPart', '10000:a:X 20000:b:X', 'Last New New New Name=n1',
            '| H1/10000:a H1/20000:b H1/50000:n1');
    end;

    [Test]
    procedure BigPart_Rows10000_20000_First_New_Type()
    begin
        Check('BigPart', '10000:a:X 20000:b:X', 'First New Name=n1',
            '| H1/10000:a H1/15000:n1 H1/20000:b');
    end;

    [Test]
    procedure BigPart_Rows10000_20000_First_Newx2_Type()
    begin
        Check('BigPart', '10000:a:X 20000:b:X', 'First New New Name=n1',
            '| H1/10000:a H1/16666:n1 H1/20000:b');
    end;

    [Test]
    procedure BigPart_Rows10000_20000_First_Newx3_Type()
    begin
        Check('BigPart', '10000:a:X 20000:b:X', 'First New New New Name=n1',
            '| H1/10000:a H1/17500:n1 H1/20000:b');
    end;

    [Test]
    procedure BigPart_Rows10000_20000_New_Type()
    begin
        Check('BigPart', '10000:a:X 20000:b:X', 'New Name=n1',
            '| H1/10000:a H1/15000:n1 H1/20000:b');
    end;

    [Test]
    procedure BigPart_Rows10000_20000_Newx2_Type()
    begin
        Check('BigPart', '10000:a:X 20000:b:X', 'New New Name=n1',
            '| H1/10000:a H1/16666:n1 H1/20000:b');
    end;

    [Test]
    procedure DecPart_Rows10000_20000_Last_New_Type()
    begin
        Check('DecPart', '10000:a:X 20000:b:X', 'Last New Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure DecPart_Rows10000_20000_Last_Newx2_Type()
    begin
        Check('DecPart', '10000:a:X 20000:b:X', 'Last New New Name=n1',
            '| H1/10000:a H1/20000:b H1/40000:n1');
    end;

    [Test]
    procedure DecPart_Rows10000_20000_Last_Newx3_Type()
    begin
        Check('DecPart', '10000:a:X 20000:b:X', 'Last New New New Name=n1',
            '| H1/10000:a H1/20000:b H1/50000:n1');
    end;

    [Test]
    procedure DecPart_Rows10000_20000_First_New_Type()
    begin
        Check('DecPart', '10000:a:X 20000:b:X', 'First New Name=n1',
            '| H1/10000:a H1/15000:n1 H1/20000:b');
    end;

    [Test]
    procedure DecPart_Rows10000_20000_First_Newx2_Type()
    begin
        Check('DecPart', '10000:a:X 20000:b:X', 'First New New Name=n1',
            '| H1/10000:a H1/16666.6666666666667:n1 H1/20000:b');
    end;

    [Test]
    procedure DecPart_Rows10000_20000_First_Newx3_Type()
    begin
        Check('DecPart', '10000:a:X 20000:b:X', 'First New New New Name=n1',
            '| H1/10000:a H1/17500:n1 H1/20000:b');
    end;

    [Test]
    procedure DecPart_Rows10000_20000_New_Type()
    begin
        Check('DecPart', '10000:a:X 20000:b:X', 'New Name=n1',
            '| H1/10000:a H1/15000:n1 H1/20000:b');
    end;

    [Test]
    procedure DecPart_Rows10000_20000_Newx2_Type()
    begin
        Check('DecPart', '10000:a:X 20000:b:X', 'New New Name=n1',
            '| H1/10000:a H1/16666.6666666666667:n1 H1/20000:b');
    end;

    [Test]
    procedure BigKeysList_Rows10000_20000_Last_New_Type()
    begin
        Check('BigKeysList', '10000:a:X 20000:b:X', 'Last New Name=n1',
            '| /30000:n1 H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure BigKeysList_Rows10000_20000_Last_Newx2_Type()
    begin
        Check('BigKeysList', '10000:a:X 20000:b:X', 'Last New New Name=n1',
            '| /40000:n1 H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure BigKeysList_Rows10000_20000_Last_Newx3_Type()
    begin
        Check('BigKeysList', '10000:a:X 20000:b:X', 'Last New New New Name=n1',
            '| /50000:n1 H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure BigKeysList_Rows10000_20000_First_New_Type()
    begin
        Check('BigKeysList', '10000:a:X 20000:b:X', 'First New Name=n1',
            '| /15000:n1 H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure BigKeysList_Rows10000_20000_First_Newx2_Type()
    begin
        Check('BigKeysList', '10000:a:X 20000:b:X', 'First New New Name=n1',
            '| /16666:n1 H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure BigKeysList_Rows10000_20000_First_Newx3_Type()
    begin
        Check('BigKeysList', '10000:a:X 20000:b:X', 'First New New New Name=n1',
            '| /17500:n1 H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure BigKeysList_Rows10000_20000_New_Type()
    begin
        Check('BigKeysList', '10000:a:X 20000:b:X', 'New Name=n1',
            '| /15000:n1 H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure BigKeysList_Rows10000_20000_Newx2_Type()
    begin
        Check('BigKeysList', '10000:a:X 20000:b:X', 'New New Name=n1',
            '| /16666:n1 H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_20000_Last_New_Type()
    begin
        Check('DecKeysList', '10000:a:X 20000:b:X', 'Last New Name=n1',
            '| /30000:n1 H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_20000_Last_Newx2_Type()
    begin
        Check('DecKeysList', '10000:a:X 20000:b:X', 'Last New New Name=n1',
            '| /40000:n1 H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_20000_Last_Newx3_Type()
    begin
        Check('DecKeysList', '10000:a:X 20000:b:X', 'Last New New New Name=n1',
            '| /50000:n1 H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_20000_First_New_Type()
    begin
        Check('DecKeysList', '10000:a:X 20000:b:X', 'First New Name=n1',
            '| /15000:n1 H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_20000_First_Newx2_Type()
    begin
        Check('DecKeysList', '10000:a:X 20000:b:X', 'First New New Name=n1',
            '| /16666.6666666666667:n1 H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_20000_First_Newx3_Type()
    begin
        Check('DecKeysList', '10000:a:X 20000:b:X', 'First New New New Name=n1',
            '| /17500:n1 H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_20000_New_Type()
    begin
        Check('DecKeysList', '10000:a:X 20000:b:X', 'New Name=n1',
            '| /15000:n1 H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_20000_Newx2_Type()
    begin
        Check('DecKeysList', '10000:a:X 20000:b:X', 'New New Name=n1',
            '| /16666.6666666666667:n1 H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure BigList_NoRows_Type()
    begin
        Check('BigList', '', 'Name=n1',
            '| 10000:n1');
    end;

    [Test]
    procedure BigList_NoRows_New_Type()
    begin
        Check('BigList', '', 'New Name=n1',
            '| 20000:n1');
    end;

    [Test]
    procedure BigList_NoRows_Newx2_Type()
    begin
        Check('BigList', '', 'New New Name=n1',
            '| 30000:n1');
    end;

    [Test]
    procedure BigList_NoRows_New_Type_New_TypeAgain()
    begin
        Check('BigList', '', 'New Name=n1 New Name=n2',
            '| 20000:n1 30000:n2');
    end;

    [Test]
    procedure DecList_NoRows_Type()
    begin
        Check('DecList', '', 'Name=n1',
            '| 10000:n1');
    end;

    [Test]
    procedure DecList_NoRows_New_Type()
    begin
        Check('DecList', '', 'New Name=n1',
            '| 20000:n1');
    end;

    [Test]
    procedure DecList_NoRows_Newx2_Type()
    begin
        Check('DecList', '', 'New New Name=n1',
            '| 30000:n1');
    end;

    [Test]
    procedure DecList_NoRows_New_Type_New_TypeAgain()
    begin
        Check('DecList', '', 'New Name=n1 New Name=n2',
            '| 20000:n1 30000:n2');
    end;

    [Test]
    procedure BigPart_NoRows_Type()
    begin
        Check('BigPart', '', 'Name=n1',
            '| H1/10000:n1');
    end;

    [Test]
    procedure BigPart_NoRows_New_Type()
    begin
        Check('BigPart', '', 'New Name=n1',
            '| H1/20000:n1');
    end;

    [Test]
    procedure BigPart_NoRows_Newx2_Type()
    begin
        Check('BigPart', '', 'New New Name=n1',
            '| H1/30000:n1');
    end;

    [Test]
    procedure BigPart_NoRows_New_Type_New_TypeAgain()
    begin
        Check('BigPart', '', 'New Name=n1 New Name=n2',
            '| H1/20000:n1 H1/30000:n2');
    end;

    [Test]
    procedure DecPart_NoRows_Type()
    begin
        Check('DecPart', '', 'Name=n1',
            '| H1/10000:n1');
    end;

    [Test]
    procedure DecPart_NoRows_New_Type()
    begin
        Check('DecPart', '', 'New Name=n1',
            '| H1/20000:n1');
    end;

    [Test]
    procedure DecPart_NoRows_Newx2_Type()
    begin
        Check('DecPart', '', 'New New Name=n1',
            '| H1/30000:n1');
    end;

    [Test]
    procedure DecPart_NoRows_New_Type_New_TypeAgain()
    begin
        Check('DecPart', '', 'New Name=n1 New Name=n2',
            '| H1/20000:n1 H1/30000:n2');
    end;

    [Test]
    procedure BigKeysList_NoRows_Type()
    begin
        Check('BigKeysList', '', 'Name=n1',
            '| /10000:n1');
    end;

    [Test]
    procedure BigKeysList_NoRows_New_Type()
    begin
        Check('BigKeysList', '', 'New Name=n1',
            '| /20000:n1');
    end;

    [Test]
    procedure BigKeysList_NoRows_Newx2_Type()
    begin
        Check('BigKeysList', '', 'New New Name=n1',
            '| /30000:n1');
    end;

    [Test]
    procedure BigKeysList_NoRows_New_Type_New_TypeAgain()
    begin
        Check('BigKeysList', '', 'New Name=n1 New Name=n2',
            '| /20000:n1 /30000:n2');
    end;

    [Test]
    procedure DecKeysList_NoRows_Type()
    begin
        Check('DecKeysList', '', 'Name=n1',
            '| /10000:n1');
    end;

    [Test]
    procedure DecKeysList_NoRows_New_Type()
    begin
        Check('DecKeysList', '', 'New Name=n1',
            '| /20000:n1');
    end;

    [Test]
    procedure DecKeysList_NoRows_Newx2_Type()
    begin
        Check('DecKeysList', '', 'New New Name=n1',
            '| /30000:n1');
    end;

    [Test]
    procedure DecKeysList_NoRows_New_Type_New_TypeAgain()
    begin
        Check('DecKeysList', '', 'New Name=n1 New Name=n2',
            '| /20000:n1 /30000:n2');
    end;

    [Test]
    procedure BigList_Rows10000_Hidden15000_20000_Hidden30000_Filter_Last_New_Type()
    begin
        Check('BigList', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X Last New Name=n1',
            '| 10000:a 15000:h 20000:b 30000:i 40000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_Hidden15000_20000_Hidden30000_Filter_First_New_Type()
    begin
        Check('BigList', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X First New Name=n1',
            '| 10000:a 15000:h 17500:n1 20000:b 30000:i');
    end;

    [Test]
    procedure BigList_Rows10000_Hidden15000_20000_Hidden30000_Filter_Last_Newx2_Type()
    begin
        Check('BigList', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X Last New New Name=n1',
            '| 10000:a 15000:h 20000:b 30000:i 40000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_Hidden15000_20000_Hidden30000_Filter_First_Newx2_Type()
    begin
        Check('BigList', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X First New New Name=n1',
            '| 10000:a 15000:h 16666:n1 20000:b 30000:i');
    end;

    [Test]
    procedure DecList_Rows10000_Hidden15000_20000_Hidden30000_Filter_Last_New_Type()
    begin
        Check('DecList', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X Last New Name=n1',
            '| 10000:a 15000:h 20000:b 30000:i 40000:n1');
    end;

    [Test]
    procedure DecList_Rows10000_Hidden15000_20000_Hidden30000_Filter_First_New_Type()
    begin
        Check('DecList', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X First New Name=n1',
            '| 10000:a 15000:h 17500:n1 20000:b 30000:i');
    end;

    [Test]
    procedure DecList_Rows10000_Hidden15000_20000_Hidden30000_Filter_Last_Newx2_Type()
    begin
        Check('DecList', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X Last New New Name=n1',
            '| 10000:a 15000:h 20000:b 30000:i 40000:n1');
    end;

    [Test]
    procedure DecList_Rows10000_Hidden15000_20000_Hidden30000_Filter_First_Newx2_Type()
    begin
        Check('DecList', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X First New New Name=n1',
            '| 10000:a 15000:h 16666.6666666666667:n1 20000:b 30000:i');
    end;

    [Test]
    procedure BigPart_Rows10000_Hidden15000_20000_Hidden30000_Filter_Last_New_Type()
    begin
        Check('BigPart', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X Last New Name=n1',
            '| H1/10000:a H1/15000:h H1/20000:b H1/30000:i H1/40000:n1');
    end;

    [Test]
    procedure BigPart_Rows10000_Hidden15000_20000_Hidden30000_Filter_First_New_Type()
    begin
        Check('BigPart', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X First New Name=n1',
            '| H1/10000:a H1/15000:h H1/17500:n1 H1/20000:b H1/30000:i');
    end;

    [Test]
    procedure BigPart_Rows10000_Hidden15000_20000_Hidden30000_Filter_Last_Newx2_Type()
    begin
        Check('BigPart', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X Last New New Name=n1',
            '| H1/10000:a H1/15000:h H1/20000:b H1/30000:i H1/40000:n1');
    end;

    [Test]
    procedure BigPart_Rows10000_Hidden15000_20000_Hidden30000_Filter_First_Newx2_Type()
    begin
        Check('BigPart', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X First New New Name=n1',
            '| H1/10000:a H1/15000:h H1/16666:n1 H1/20000:b H1/30000:i');
    end;

    [Test]
    procedure DecPart_Rows10000_Hidden15000_20000_Hidden30000_Filter_Last_New_Type()
    begin
        Check('DecPart', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X Last New Name=n1',
            '| H1/10000:a H1/15000:h H1/20000:b H1/30000:i H1/40000:n1');
    end;

    [Test]
    procedure DecPart_Rows10000_Hidden15000_20000_Hidden30000_Filter_First_New_Type()
    begin
        Check('DecPart', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X First New Name=n1',
            '| H1/10000:a H1/15000:h H1/17500:n1 H1/20000:b H1/30000:i');
    end;

    [Test]
    procedure DecPart_Rows10000_Hidden15000_20000_Hidden30000_Filter_Last_Newx2_Type()
    begin
        Check('DecPart', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X Last New New Name=n1',
            '| H1/10000:a H1/15000:h H1/20000:b H1/30000:i H1/40000:n1');
    end;

    [Test]
    procedure DecPart_Rows10000_Hidden15000_20000_Hidden30000_Filter_First_Newx2_Type()
    begin
        Check('DecPart', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X First New New Name=n1',
            '| H1/10000:a H1/15000:h H1/16666.6666666666667:n1 H1/20000:b H1/30000:i');
    end;

    [Test]
    procedure BigKeysList_Rows10000_Hidden15000_20000_Hidden30000_Filter_Last_New_Type()
    begin
        Check('BigKeysList', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X Last New Name=n1',
            '| /30000:n1 H1/10000:a H1/15000:h H1/20000:b H1/30000:i');
    end;

    [Test]
    procedure BigKeysList_Rows10000_Hidden15000_20000_Hidden30000_Filter_First_New_Type()
    begin
        Check('BigKeysList', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X First New Name=n1',
            '| /15000:n1 H1/10000:a H1/15000:h H1/20000:b H1/30000:i');
    end;

    [Test]
    procedure BigKeysList_Rows10000_Hidden15000_20000_Hidden30000_Filter_Last_Newx2_Type()
    begin
        Check('BigKeysList', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X Last New New Name=n1',
            '| /40000:n1 H1/10000:a H1/15000:h H1/20000:b H1/30000:i');
    end;

    [Test]
    procedure BigKeysList_Rows10000_Hidden15000_20000_Hidden30000_Filter_First_Newx2_Type()
    begin
        Check('BigKeysList', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X First New New Name=n1',
            '| /16666:n1 H1/10000:a H1/15000:h H1/20000:b H1/30000:i');
    end;

    [Test]
    procedure DecKeysList_Rows10000_Hidden15000_20000_Hidden30000_Filter_Last_New_Type()
    begin
        Check('DecKeysList', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X Last New Name=n1',
            '| /30000:n1 H1/10000:a H1/15000:h H1/20000:b H1/30000:i');
    end;

    [Test]
    procedure DecKeysList_Rows10000_Hidden15000_20000_Hidden30000_Filter_First_New_Type()
    begin
        Check('DecKeysList', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X First New Name=n1',
            '| /15000:n1 H1/10000:a H1/15000:h H1/20000:b H1/30000:i');
    end;

    [Test]
    procedure DecKeysList_Rows10000_Hidden15000_20000_Hidden30000_Filter_Last_Newx2_Type()
    begin
        Check('DecKeysList', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X Last New New Name=n1',
            '| /40000:n1 H1/10000:a H1/15000:h H1/20000:b H1/30000:i');
    end;

    [Test]
    procedure DecKeysList_Rows10000_Hidden15000_20000_Hidden30000_Filter_First_Newx2_Type()
    begin
        Check('DecKeysList', '10000:a:X 15000:h:Y 20000:b:X 30000:i:Y', 'Filter=X First New New Name=n1',
            '| /16666.6666666666667:n1 H1/10000:a H1/15000:h H1/20000:b H1/30000:i');
    end;

    [Test]
    procedure BigList_Rows10_11_First_TryNewLookx3()
    begin
        Check('BigList', '10:a:X 11:b:X', 'First New? See New? See New? See',
            'New?The line cannot be split. [TestWrapped] at=11/b New?fine at=0/ New?fine at=0/ | 10:a 11:b');
    end;

    [Test]
    procedure BigList_Rows10_11_First_TryNewx2_Type()
    begin
        Check('BigList', '10:a:X 11:b:X', 'First New? New? Name=n1',
            'New?The line cannot be split. [TestWrapped] New?fine | 10:a 11:b 10011:n1');
    end;

    [Test]
    procedure BigList_Rows10_11_First_New_Type_Tag_New_TypeAgain()
    begin
        Check('BigList', '10:a:X 11:b:X', 'First New Name=n1 Tag=X New Name=n2',
            '!New The line cannot be split. [TestWrapped] | 10:a 11:b');
    end;

    [Test]
    procedure BigList_Rows10_12_First_TryNewLookx3()
    begin
        Check('BigList', '10:a:X 12:b:X', 'First New? See New? See New? See',
            'New?fine at=0/ New?The line cannot be split. [TestWrapped] at=12/b New?fine at=0/ | 10:a 12:b');
    end;

    [Test]
    procedure BigList_Rows10_12_First_TryNewx2_Type()
    begin
        Check('BigList', '10:a:X 12:b:X', 'First New? New? Name=n1',
            'New?fine New?The line cannot be split. [TestWrapped] | 10:a 12:n1');
    end;

    [Test]
    procedure BigList_Rows10_12_First_New_Type_Tag_New_TypeAgain()
    begin
        Check('BigList', '10:a:X 12:b:X', 'First New Name=n1 Tag=X New Name=n2',
            '!New The line cannot be split. [TestWrapped] | 10:a 12:b');
    end;

    [Test]
    procedure DecList_Rows10_11_First_TryNewLookx3()
    begin
        Check('DecList', '10:a:X 11:b:X', 'First New? See New? See New? See',
            'New?fine at=0.00/ New?fine at=0.00/ New?fine at=0.00/ | 10:a 11:b');
    end;

    [Test]
    procedure DecList_Rows10_11_First_TryNewx2_Type()
    begin
        Check('DecList', '10:a:X 11:b:X', 'First New? New? Name=n1',
            'New?fine New?fine | 10:a 10.6666666666666667:n1 11:b');
    end;

    [Test]
    procedure DecList_Rows10_11_First_New_Type_Tag_New_TypeAgain()
    begin
        Check('DecList', '10:a:X 11:b:X', 'First New Name=n1 Tag=X New Name=n2',
            '| 10:a 10.5:n1 10.75:n2 11:b');
    end;

    [Test]
    procedure DecList_Rows10_12_First_TryNewLookx3()
    begin
        Check('DecList', '10:a:X 12:b:X', 'First New? See New? See New? See',
            'New?fine at=0.00/ New?fine at=0.00/ New?fine at=0.00/ | 10:a 12:b');
    end;

    [Test]
    procedure DecList_Rows10_12_First_TryNewx2_Type()
    begin
        Check('DecList', '10:a:X 12:b:X', 'First New? New? Name=n1',
            'New?fine New?fine | 10:a 11.3333333333333333:n1 12:b');
    end;

    [Test]
    procedure DecList_Rows10_12_First_New_Type_Tag_New_TypeAgain()
    begin
        Check('DecList', '10:a:X 12:b:X', 'First New Name=n1 Tag=X New Name=n2',
            '| 10:a 11:n1 11.5:n2 12:b');
    end;

    [Test]
    procedure BigPart_Rows10_11_First_TryNewLookx3()
    begin
        Check('BigPart', '10:a:X 11:b:X', 'First New? See New? See New? See',
            'New?The line cannot be split. [TestWrapped] at=11/b New?fine at=0/ New?fine at=0/ | H1/10:a H1/11:b');
    end;

    [Test]
    procedure BigPart_Rows10_11_First_TryNewx2_Type()
    begin
        Check('BigPart', '10:a:X 11:b:X', 'First New? New? Name=n1',
            'New?The line cannot be split. [TestWrapped] New?fine | H1/10:a H1/11:b H1/10011:n1');
    end;

    [Test]
    procedure BigPart_Rows10_11_First_New_Type_Tag_New_TypeAgain()
    begin
        Check('BigPart', '10:a:X 11:b:X', 'First New Name=n1 Tag=X New Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/11:b');
    end;

    [Test]
    procedure BigPart_Rows10_12_First_TryNewLookx3()
    begin
        Check('BigPart', '10:a:X 12:b:X', 'First New? See New? See New? See',
            'New?fine at=0/ New?The line cannot be split. [TestWrapped] at=12/b New?fine at=0/ | H1/10:a H1/12:b');
    end;

    [Test]
    procedure BigPart_Rows10_12_First_TryNewx2_Type()
    begin
        Check('BigPart', '10:a:X 12:b:X', 'First New? New? Name=n1',
            'New?fine New?The line cannot be split. [TestWrapped] | H1/10:a H1/12:n1');
    end;

    [Test]
    procedure BigPart_Rows10_12_First_New_Type_Tag_New_TypeAgain()
    begin
        Check('BigPart', '10:a:X 12:b:X', 'First New Name=n1 Tag=X New Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/12:b');
    end;

    [Test]
    procedure DecPart_Rows10_11_First_TryNewLookx3()
    begin
        Check('DecPart', '10:a:X 11:b:X', 'First New? See New? See New? See',
            'New?fine at=0.00/ New?fine at=0.00/ New?fine at=0.00/ | H1/10:a H1/11:b');
    end;

    [Test]
    procedure DecPart_Rows10_11_First_TryNewx2_Type()
    begin
        Check('DecPart', '10:a:X 11:b:X', 'First New? New? Name=n1',
            'New?fine New?fine | H1/10:a H1/10.6666666666666667:n1 H1/11:b');
    end;

    [Test]
    procedure DecPart_Rows10_11_First_New_Type_Tag_New_TypeAgain()
    begin
        Check('DecPart', '10:a:X 11:b:X', 'First New Name=n1 Tag=X New Name=n2',
            '| H1/10:a H1/10.5:n1 H1/10.75:n2 H1/11:b');
    end;

    [Test]
    procedure DecPart_Rows10_12_First_TryNewLookx3()
    begin
        Check('DecPart', '10:a:X 12:b:X', 'First New? See New? See New? See',
            'New?fine at=0.00/ New?fine at=0.00/ New?fine at=0.00/ | H1/10:a H1/12:b');
    end;

    [Test]
    procedure DecPart_Rows10_12_First_TryNewx2_Type()
    begin
        Check('DecPart', '10:a:X 12:b:X', 'First New? New? Name=n1',
            'New?fine New?fine | H1/10:a H1/11.3333333333333333:n1 H1/12:b');
    end;

    [Test]
    procedure DecPart_Rows10_12_First_New_Type_Tag_New_TypeAgain()
    begin
        Check('DecPart', '10:a:X 12:b:X', 'First New Name=n1 Tag=X New Name=n2',
            '| H1/10:a H1/11:n1 H1/11.5:n2 H1/12:b');
    end;

    [Test]
    procedure BigKeysList_Rows10_11_First_TryNewLookx3()
    begin
        Check('BigKeysList', '10:a:X 11:b:X', 'First New? See New? See New? See',
            'New?The line cannot be split. [TestWrapped] at=11/b New?fine at=0/ New?fine at=0/ | H1/10:a H1/11:b');
    end;

    [Test]
    procedure BigKeysList_Rows10_11_First_TryNewx2_Type()
    begin
        Check('BigKeysList', '10:a:X 11:b:X', 'First New? New? Name=n1',
            'New?The line cannot be split. [TestWrapped] New?fine | /10011:n1 H1/10:a H1/11:b');
    end;

    [Test]
    procedure BigKeysList_Rows10_11_First_New_Type_Tag_New_TypeAgain()
    begin
        Check('BigKeysList', '10:a:X 11:b:X', 'First New Name=n1 Tag=X New Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/11:b');
    end;

    [Test]
    procedure BigKeysList_Rows10_12_First_TryNewLookx3()
    begin
        Check('BigKeysList', '10:a:X 12:b:X', 'First New? See New? See New? See',
            'New?fine at=0/ New?The line cannot be split. [TestWrapped] at=12/b New?fine at=0/ | H1/10:a H1/12:b');
    end;

    [Test]
    procedure BigKeysList_Rows10_12_First_TryNewx2_Type()
    begin
        Check('BigKeysList', '10:a:X 12:b:X', 'First New? New? Name=n1',
            'New?fine New?The line cannot be split. [TestWrapped] | H1/10:a H1/12:n1');
    end;

    [Test]
    procedure BigKeysList_Rows10_12_First_New_Type_Tag_New_TypeAgain()
    begin
        Check('BigKeysList', '10:a:X 12:b:X', 'First New Name=n1 Tag=X New Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/12:b');
    end;

    [Test]
    procedure DecKeysList_Rows10_11_First_TryNewLookx3()
    begin
        Check('DecKeysList', '10:a:X 11:b:X', 'First New? See New? See New? See',
            'New?fine at=0.00/ New?fine at=0.00/ New?fine at=0.00/ | H1/10:a H1/11:b');
    end;

    [Test]
    procedure DecKeysList_Rows10_11_First_TryNewx2_Type()
    begin
        Check('DecKeysList', '10:a:X 11:b:X', 'First New? New? Name=n1',
            'New?fine New?fine | /10.6666666666666667:n1 H1/10:a H1/11:b');
    end;

    [Test]
    procedure DecKeysList_Rows10_11_First_New_Type_Tag_New_TypeAgain()
    begin
        Check('DecKeysList', '10:a:X 11:b:X', 'First New Name=n1 Tag=X New Name=n2',
            '| /10.5:n1 /10.75:n2 H1/10:a H1/11:b');
    end;

    [Test]
    procedure DecKeysList_Rows10_12_First_TryNewLookx3()
    begin
        Check('DecKeysList', '10:a:X 12:b:X', 'First New? See New? See New? See',
            'New?fine at=0.00/ New?fine at=0.00/ New?fine at=0.00/ | H1/10:a H1/12:b');
    end;

    [Test]
    procedure DecKeysList_Rows10_12_First_TryNewx2_Type()
    begin
        Check('DecKeysList', '10:a:X 12:b:X', 'First New? New? Name=n1',
            'New?fine New?fine | /11.3333333333333333:n1 H1/10:a H1/12:b');
    end;

    [Test]
    procedure DecKeysList_Rows10_12_First_New_Type_Tag_New_TypeAgain()
    begin
        Check('DecKeysList', '10:a:X 12:b:X', 'First New Name=n1 Tag=X New Name=n2',
            '| /11:n1 /11.5:n2 H1/10:a H1/12:b');
    end;

    [Test]
    procedure BigList_Rows9000000000_9000000001_Last_New_Type()
    begin
        Check('BigList', '9000000000:a:X 9000000001:b:X', 'Last New Name=n1',
            '| 9000000000:a 9000000001:b 9000010001:n1');
    end;

    [Test]
    procedure BigList_Rows9000000000_9000000001_Last_Newx2_Type()
    begin
        Check('BigList', '9000000000:a:X 9000000001:b:X', 'Last New New Name=n1',
            '| 9000000000:a 9000000001:b 9000020001:n1');
    end;

    [Test]
    procedure BigList_Rows9000000000_9000000001_First_TryNew_Look()
    begin
        Check('BigList', '9000000000:a:X 9000000001:b:X', 'First New? See',
            'New?The line cannot be split. [TestWrapped] at=9000000001/b | 9000000000:a 9000000001:b');
    end;

    [Test]
    procedure BigList_Rows9000000000_9000000001_New_Type()
    begin
        Check('BigList', '9000000000:a:X 9000000001:b:X', 'New Name=n1',
            '!New The line cannot be split. [TestWrapped] | 9000000000:a 9000000001:b');
    end;

    [Test]
    procedure BigPart_Rows9000000000_9000000001_Last_New_Type()
    begin
        Check('BigPart', '9000000000:a:X 9000000001:b:X', 'Last New Name=n1',
            '| H1/9000000000:a H1/9000000001:b H1/9000010001:n1');
    end;

    [Test]
    procedure BigPart_Rows9000000000_9000000001_Last_Newx2_Type()
    begin
        Check('BigPart', '9000000000:a:X 9000000001:b:X', 'Last New New Name=n1',
            '| H1/9000000000:a H1/9000000001:b H1/9000020001:n1');
    end;

    [Test]
    procedure BigPart_Rows9000000000_9000000001_First_TryNew_Look()
    begin
        Check('BigPart', '9000000000:a:X 9000000001:b:X', 'First New? See',
            'New?The line cannot be split. [TestWrapped] at=9000000001/b | H1/9000000000:a H1/9000000001:b');
    end;

    [Test]
    procedure BigPart_Rows9000000000_9000000001_New_Type()
    begin
        Check('BigPart', '9000000000:a:X 9000000001:b:X', 'New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/9000000000:a H1/9000000001:b');
    end;

    [Test]
    procedure DecList_Rows1p5_2_Last_New_Type()
    begin
        Check('DecList', '1.5:a:X 2:b:X', 'Last New Name=n1',
            '| 1.5:a 2:b 10002:n1');
    end;

    [Test]
    procedure DecList_Rows1p5_2_First_New_Type()
    begin
        Check('DecList', '1.5:a:X 2:b:X', 'First New Name=n1',
            '| 1.5:a 1.75:n1 2:b');
    end;

    [Test]
    procedure DecList_Rows1p5_2_First_Newx2_Type()
    begin
        Check('DecList', '1.5:a:X 2:b:X', 'First New New Name=n1',
            '| 1.5:a 1.83333333333333333:n1 2:b');
    end;

    [Test]
    procedure DecList_Rows1p5_2_New_Type()
    begin
        Check('DecList', '1.5:a:X 2:b:X', 'New Name=n1',
            '| 1.5:a 1.75:n1 2:b');
    end;

    [Test]
    procedure DecList_Rows0p00001_0p00002_Last_New_Type()
    begin
        Check('DecList', '0.00001:a:X 0.00002:b:X', 'Last New Name=n1',
            '| 0.00001:a 0.00002:b 10000.00002:n1');
    end;

    [Test]
    procedure DecList_Rows0p00001_0p00002_First_New_Type()
    begin
        Check('DecList', '0.00001:a:X 0.00002:b:X', 'First New Name=n1',
            '| 0.00001:a 0.000015:n1 0.00002:b');
    end;

    [Test]
    procedure DecList_Rows0p00001_0p00002_First_Newx2_Type()
    begin
        Check('DecList', '0.00001:a:X 0.00002:b:X', 'First New New Name=n1',
            '| 0.00001:a 0.000016666666666667:n1 0.00002:b');
    end;

    [Test]
    procedure DecList_Rows0p00001_0p00002_New_Type()
    begin
        Check('DecList', '0.00001:a:X 0.00002:b:X', 'New Name=n1',
            '| 0.00001:a 0.000015:n1 0.00002:b');
    end;

    [Test]
    procedure DecPart_Rows1p5_2_Last_New_Type()
    begin
        Check('DecPart', '1.5:a:X 2:b:X', 'Last New Name=n1',
            '| H1/1.5:a H1/2:b H1/10002:n1');
    end;

    [Test]
    procedure DecPart_Rows1p5_2_First_New_Type()
    begin
        Check('DecPart', '1.5:a:X 2:b:X', 'First New Name=n1',
            '| H1/1.5:a H1/1.75:n1 H1/2:b');
    end;

    [Test]
    procedure DecPart_Rows1p5_2_First_Newx2_Type()
    begin
        Check('DecPart', '1.5:a:X 2:b:X', 'First New New Name=n1',
            '| H1/1.5:a H1/1.83333333333333333:n1 H1/2:b');
    end;

    [Test]
    procedure DecPart_Rows1p5_2_New_Type()
    begin
        Check('DecPart', '1.5:a:X 2:b:X', 'New Name=n1',
            '| H1/1.5:a H1/1.75:n1 H1/2:b');
    end;

    [Test]
    procedure DecPart_Rows0p00001_0p00002_Last_New_Type()
    begin
        Check('DecPart', '0.00001:a:X 0.00002:b:X', 'Last New Name=n1',
            '| H1/0.00001:a H1/0.00002:b H1/10000.00002:n1');
    end;

    [Test]
    procedure DecPart_Rows0p00001_0p00002_First_New_Type()
    begin
        Check('DecPart', '0.00001:a:X 0.00002:b:X', 'First New Name=n1',
            '| H1/0.00001:a H1/0.000015:n1 H1/0.00002:b');
    end;

    [Test]
    procedure DecPart_Rows0p00001_0p00002_First_Newx2_Type()
    begin
        Check('DecPart', '0.00001:a:X 0.00002:b:X', 'First New New Name=n1',
            '| H1/0.00001:a H1/0.000016666666666667:n1 H1/0.00002:b');
    end;

    [Test]
    procedure DecPart_Rows0p00001_0p00002_New_Type()
    begin
        Check('DecPart', '0.00001:a:X 0.00002:b:X', 'New Name=n1',
            '| H1/0.00001:a H1/0.000015:n1 H1/0.00002:b');
    end;

    [Test]
    procedure BigKeysList_Rows10000_H25000_First_New_Type()
    begin
        Check('BigKeysList', '10000:a:X H2/5000:b:X', 'First New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H2/5000:b');
    end;

    [Test]
    procedure BigKeysList_Rows10000_H25000_First_Newx2_Type()
    begin
        Check('BigKeysList', '10000:a:X H2/5000:b:X', 'First New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H2/5000:b');
    end;

    [Test]
    procedure BigKeysList_Rows10000_H25000_Last_New_Type()
    begin
        Check('BigKeysList', '10000:a:X H2/5000:b:X', 'Last New Name=n1',
            '| /15000:n1 H1/10000:a H2/5000:b');
    end;

    [Test]
    procedure BigKeysList_Rows10000_H25000_First_New_Type_New_TypeAgain()
    begin
        Check('BigKeysList', '10000:a:X H2/5000:b:X', 'First New Name=n1 New Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H2/5000:b');
    end;

    [Test]
    procedure BigKeysList_Rows10000_H210000_First_New_Type()
    begin
        Check('BigKeysList', '10000:a:X H2/10000:b:X', 'First New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H2/10000:b');
    end;

    [Test]
    procedure BigKeysList_Rows10000_H210000_First_Newx2_Type()
    begin
        Check('BigKeysList', '10000:a:X H2/10000:b:X', 'First New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H2/10000:b');
    end;

    [Test]
    procedure BigKeysList_Rows10000_H210000_Last_New_Type()
    begin
        Check('BigKeysList', '10000:a:X H2/10000:b:X', 'Last New Name=n1',
            '| /20000:n1 H1/10000:a H2/10000:b');
    end;

    [Test]
    procedure BigKeysList_Rows10000_H210000_First_New_Type_New_TypeAgain()
    begin
        Check('BigKeysList', '10000:a:X H2/10000:b:X', 'First New Name=n1 New Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H2/10000:b');
    end;

    [Test]
    procedure BigKeysList_Rows10000_H230000_First_New_Type()
    begin
        Check('BigKeysList', '10000:a:X H2/30000:b:X', 'First New Name=n1',
            '| /20000:n1 H1/10000:a H2/30000:b');
    end;

    [Test]
    procedure BigKeysList_Rows10000_H230000_First_Newx2_Type()
    begin
        Check('BigKeysList', '10000:a:X H2/30000:b:X', 'First New New Name=n1',
            '| /23332:n1 H1/10000:a H2/30000:b');
    end;

    [Test]
    procedure BigKeysList_Rows10000_H230000_Last_New_Type()
    begin
        Check('BigKeysList', '10000:a:X H2/30000:b:X', 'Last New Name=n1',
            '| /40000:n1 H1/10000:a H2/30000:b');
    end;

    [Test]
    procedure BigKeysList_Rows10000_H230000_First_New_Type_New_TypeAgain()
    begin
        Check('BigKeysList', '10000:a:X H2/30000:b:X', 'First New Name=n1 New Name=n2',
            '| /20000:n1 /25000:n2 H1/10000:a H2/30000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_H25000_First_New_Type()
    begin
        Check('DecKeysList', '10000:a:X H2/5000:b:X', 'First New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H2/5000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_H25000_First_Newx2_Type()
    begin
        Check('DecKeysList', '10000:a:X H2/5000:b:X', 'First New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H2/5000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_H25000_Last_New_Type()
    begin
        Check('DecKeysList', '10000:a:X H2/5000:b:X', 'Last New Name=n1',
            '| /15000:n1 H1/10000:a H2/5000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_H25000_First_New_Type_New_TypeAgain()
    begin
        Check('DecKeysList', '10000:a:X H2/5000:b:X', 'First New Name=n1 New Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H2/5000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_H210000_First_New_Type()
    begin
        Check('DecKeysList', '10000:a:X H2/10000:b:X', 'First New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H2/10000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_H210000_First_Newx2_Type()
    begin
        Check('DecKeysList', '10000:a:X H2/10000:b:X', 'First New New Name=n1',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H2/10000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_H210000_Last_New_Type()
    begin
        Check('DecKeysList', '10000:a:X H2/10000:b:X', 'Last New Name=n1',
            '| /20000:n1 H1/10000:a H2/10000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_H210000_First_New_Type_New_TypeAgain()
    begin
        Check('DecKeysList', '10000:a:X H2/10000:b:X', 'First New Name=n1 New Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10000:a H2/10000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_H230000_First_New_Type()
    begin
        Check('DecKeysList', '10000:a:X H2/30000:b:X', 'First New Name=n1',
            '| /20000:n1 H1/10000:a H2/30000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_H230000_First_Newx2_Type()
    begin
        Check('DecKeysList', '10000:a:X H2/30000:b:X', 'First New New Name=n1',
            '| /23333.3333333333333:n1 H1/10000:a H2/30000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_H230000_Last_New_Type()
    begin
        Check('DecKeysList', '10000:a:X H2/30000:b:X', 'Last New Name=n1',
            '| /40000:n1 H1/10000:a H2/30000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_H230000_First_New_Type_New_TypeAgain()
    begin
        Check('DecKeysList', '10000:a:X H2/30000:b:X', 'First New Name=n1 New Name=n2',
            '| /20000:n1 /25000:n2 H1/10000:a H2/30000:b');
    end;

    local procedure Check(Kind: Text; Seed: Text; Steps: Text; Expected: Text)
    var
        PageSteps: Codeunit "ASN Page Steps";
    begin
        Assert.AreEqual(Expected, PageSteps.Run(Kind, Seed, Steps), Steps);
    end;
}
