// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autosplitkey-property
// Scope: in-scope
// Fixtures used: ASN Row, ASN Line, ASN Head, ASN List, ASN Card, ASN Page Steps and the BigInteger and Decimal tables
// and pages; shared Assert (60021)
// local object: the pages set AutoSplitKey and the step runner commits.
// BC versions: 27.5+
// Probe: written against BC 28.5.
// Test code deletes rows while the new line is still blank. Observed on BC 28.5:
// - Integer line number (list page and ListPart): after Delete of one row, on a Record or a RecordRef, the page no longer
//   counts that row when it numbers the new line. After DeleteAll, on either, it still counts the row.
// - BigInteger list: after RecordRef.Delete the page still counts the row, as after DeleteAll.
// - Commit after the deletion, and an asserterror around the steps, do not change the number.
// Steps of "ASN Page Steps": Drop = Record.Delete per row, DropAll = Record.DeleteAll, RefDel = RecordRef.Delete per row,
// DelAll = RecordRef.DeleteAll, Del = RecordRef.DeleteAll followed by Commit.
// Each test runs one list of steps and asserts what BC noted and the rows stored at the end. A test named *_NoAsserterror
// runs its steps without the outer asserterror that the others use to roll back.

codeunit 94410 "ASN Numbering Deleted Row"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure BigList_Rows10000_20000_30000_Last_New_Del30000_Type()
    begin
        Check('BigList', '10000:a:X 20000:b:X 30000:c:X', 'Last New Del=30000 Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_20000_30000_First_Next_New_Del20000_Type()
    begin
        Check('BigList', '10000:a:X 20000:b:X 30000:c:X', 'First Next New Del=20000 Name=n1',
            '| 10000:a 25000:n1 30000:c');
    end;

    [Test]
    procedure BigList_Rows10000_20000_30000_Last_New_Del20000To30000_Type()
    begin
        Check('BigList', '10000:a:X 20000:b:X 30000:c:X', 'Last New Del=20000..30000 Name=n1',
            '| 10000:a 40000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_20000_30000_Last_Newx2_Del30000_Type()
    begin
        Check('BigList', '10000:a:X 20000:b:X 30000:c:X', 'Last New New Del=30000 Name=n1',
            '| 10000:a 20000:b 50000:n1');
    end;

    [Test]
    procedure DecList_Rows10000_20000_30000_Last_New_Del30000_Type()
    begin
        Check('DecList', '10000:a:X 20000:b:X 30000:c:X', 'Last New Del=30000 Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure DecList_Rows10000_20000_30000_First_Next_New_Del20000_Type()
    begin
        Check('DecList', '10000:a:X 20000:b:X 30000:c:X', 'First Next New Del=20000 Name=n1',
            '| 10000:a 25000:n1 30000:c');
    end;

    [Test]
    procedure DecList_Rows10000_20000_30000_Last_New_Del20000To30000_Type()
    begin
        Check('DecList', '10000:a:X 20000:b:X 30000:c:X', 'Last New Del=20000..30000 Name=n1',
            '| 10000:a 40000:n1');
    end;

    [Test]
    procedure DecList_Rows10000_20000_30000_Last_Newx2_Del30000_Type()
    begin
        Check('DecList', '10000:a:X 20000:b:X 30000:c:X', 'Last New New Del=30000 Name=n1',
            '| 10000:a 20000:b 50000:n1');
    end;

    [Test]
    procedure BigPart_Rows10000_20000_30000_Last_New_Del30000_Type()
    begin
        Check('BigPart', '10000:a:X 20000:b:X 30000:c:X', 'Last New Del=30000 Name=n1',
            '| H1/10000:a H1/20000:b H1/40000:n1');
    end;

    [Test]
    procedure BigPart_Rows10000_20000_30000_First_Next_New_Del20000_Type()
    begin
        Check('BigPart', '10000:a:X 20000:b:X 30000:c:X', 'First Next New Del=20000 Name=n1',
            '| H1/10000:a H1/25000:n1 H1/30000:c');
    end;

    [Test]
    procedure BigPart_Rows10000_20000_30000_Last_New_Del20000To30000_Type()
    begin
        Check('BigPart', '10000:a:X 20000:b:X 30000:c:X', 'Last New Del=20000..30000 Name=n1',
            '| H1/10000:a H1/40000:n1');
    end;

    [Test]
    procedure BigPart_Rows10000_20000_30000_Last_Newx2_Del30000_Type()
    begin
        Check('BigPart', '10000:a:X 20000:b:X 30000:c:X', 'Last New New Del=30000 Name=n1',
            '| H1/10000:a H1/20000:b H1/50000:n1');
    end;

    [Test]
    procedure DecPart_Rows10000_20000_30000_Last_New_Del30000_Type()
    begin
        Check('DecPart', '10000:a:X 20000:b:X 30000:c:X', 'Last New Del=30000 Name=n1',
            '| H1/10000:a H1/20000:b H1/40000:n1');
    end;

    [Test]
    procedure DecPart_Rows10000_20000_30000_First_Next_New_Del20000_Type()
    begin
        Check('DecPart', '10000:a:X 20000:b:X 30000:c:X', 'First Next New Del=20000 Name=n1',
            '| H1/10000:a H1/25000:n1 H1/30000:c');
    end;

    [Test]
    procedure DecPart_Rows10000_20000_30000_Last_New_Del20000To30000_Type()
    begin
        Check('DecPart', '10000:a:X 20000:b:X 30000:c:X', 'Last New Del=20000..30000 Name=n1',
            '| H1/10000:a H1/40000:n1');
    end;

    [Test]
    procedure DecPart_Rows10000_20000_30000_Last_Newx2_Del30000_Type()
    begin
        Check('DecPart', '10000:a:X 20000:b:X 30000:c:X', 'Last New New Del=30000 Name=n1',
            '| H1/10000:a H1/20000:b H1/50000:n1');
    end;

    [Test]
    procedure BigKeysList_Rows10000_20000_30000_Last_New_Del30000_Type()
    begin
        Check('BigKeysList', '10000:a:X 20000:b:X 30000:c:X', 'Last New Del=30000 Name=n1',
            '| /40000:n1 H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure BigKeysList_Rows10000_20000_30000_First_Next_New_Del20000_Type()
    begin
        Check('BigKeysList', '10000:a:X 20000:b:X 30000:c:X', 'First Next New Del=20000 Name=n1',
            '| /25000:n1 H1/10000:a H1/30000:c');
    end;

    [Test]
    procedure BigKeysList_Rows10000_20000_30000_Last_New_Del20000To30000_Type()
    begin
        Check('BigKeysList', '10000:a:X 20000:b:X 30000:c:X', 'Last New Del=20000..30000 Name=n1',
            '| /40000:n1 H1/10000:a');
    end;

    [Test]
    procedure BigKeysList_Rows10000_20000_30000_Last_Newx2_Del30000_Type()
    begin
        Check('BigKeysList', '10000:a:X 20000:b:X 30000:c:X', 'Last New New Del=30000 Name=n1',
            '| /50000:n1 H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_20000_30000_Last_New_Del30000_Type()
    begin
        Check('DecKeysList', '10000:a:X 20000:b:X 30000:c:X', 'Last New Del=30000 Name=n1',
            '| /40000:n1 H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure DecKeysList_Rows10000_20000_30000_First_Next_New_Del20000_Type()
    begin
        Check('DecKeysList', '10000:a:X 20000:b:X 30000:c:X', 'First Next New Del=20000 Name=n1',
            '| /25000:n1 H1/10000:a H1/30000:c');
    end;

    [Test]
    procedure DecKeysList_Rows10000_20000_30000_Last_New_Del20000To30000_Type()
    begin
        Check('DecKeysList', '10000:a:X 20000:b:X 30000:c:X', 'Last New Del=20000..30000 Name=n1',
            '| /40000:n1 H1/10000:a');
    end;

    [Test]
    procedure DecKeysList_Rows10000_20000_30000_Last_Newx2_Del30000_Type()
    begin
        Check('DecKeysList', '10000:a:X 20000:b:X 30000:c:X', 'Last New New Del=30000 Name=n1',
            '| /50000:n1 H1/10000:a H1/20000:b');
    end;

    [Test]
    procedure List_Stored150_Last_New_Del1500000On_Type()
    begin
        Check('List', '#150', 'Last New Del=1500000.. Name=n1',
            '| 1510000:n1 +149');
    end;

    [Test]
    procedure List_Stored150_Last_New_Del1460000On_Type()
    begin
        Check('List', '#150', 'Last New Del=1460000.. Name=n1',
            '| 1510000:n1 +145');
    end;

    [Test]
    procedure List_Stored150_Last_New_Del1410000On_Type()
    begin
        Check('List', '#150', 'Last New Del=1410000.. Name=n1',
            '| 1510000:n1 +140');
    end;

    [Test]
    procedure List_Stored150_Last_New_Del1400000On_Type()
    begin
        Check('List', '#150', 'Last New Del=1400000.. Name=n1',
            '| 1510000:n1 +139');
    end;

    [Test]
    procedure List_Stored150_Last_New_Del1320000On_Type()
    begin
        Check('List', '#150', 'Last New Del=1320000.. Name=n1',
            '| 1510000:n1 +131');
    end;

    [Test]
    procedure List_Stored150_Last_New_Del1310000On_Type()
    begin
        Check('List', '#150', 'Last New Del=1310000.. Name=n1',
            '| 1510000:n1 +130');
    end;

    [Test]
    procedure List_Stored150_Last_New_Del1300000On_Type()
    begin
        Check('List', '#150', 'Last New Del=1300000.. Name=n1',
            '| 1510000:n1 +129');
    end;

    [Test]
    procedure List_Stored150_Last_New_Del1210000On_Type()
    begin
        Check('List', '#150', 'Last New Del=1210000.. Name=n1',
            '| 1510000:n1 +120');
    end;

    [Test]
    procedure List_Stored150_Last_New_Del1200000On_Type()
    begin
        Check('List', '#150', 'Last New Del=1200000.. Name=n1',
            '| 1510000:n1 +119');
    end;

    [Test]
    procedure List_Stored150_Last_New_Del1110000On_Type()
    begin
        Check('List', '#150', 'Last New Del=1110000.. Name=n1',
            '| 1510000:n1 +110');
    end;

    [Test]
    procedure List_Stored150_Last_New_Del1100000On_Type()
    begin
        Check('List', '#150', 'Last New Del=1100000.. Name=n1',
            '| 1510000:n1 +109');
    end;

    [Test]
    procedure List_Stored150_Last_New_Del1090000On_Type()
    begin
        Check('List', '#150', 'Last New Del=1090000.. Name=n1',
            '| 1510000:n1 +108');
    end;

    [Test]
    procedure List_Stored150_Last_New_Del1010000On_Type()
    begin
        Check('List', '#150', 'Last New Del=1010000.. Name=n1',
            '| 1510000:n1 +100');
    end;

    [Test]
    procedure List_Stored150_Last_New_Del1000000On_Type()
    begin
        Check('List', '#150', 'Last New Del=1000000.. Name=n1',
            '| 1510000:n1 +99');
    end;

    [Test]
    procedure List_Stored150_Last_New_Del990000On_Type()
    begin
        Check('List', '#150', 'Last New Del=990000.. Name=n1',
            '| 1510000:n1 +98');
    end;

    [Test]
    procedure List_Stored150_Last_New_Del510000On_Type()
    begin
        Check('List', '#150', 'Last New Del=510000.. Name=n1',
            '| 1510000:n1 +50');
    end;

    [Test]
    procedure List_Stored150_Last_New_Del500000On_Type()
    begin
        Check('List', '#150', 'Last New Del=500000.. Name=n1',
            '| 1510000:n1 +49');
    end;

    [Test]
    procedure List_Stored150_Last_New_Del20000On_Type()
    begin
        Check('List', '#150', 'Last New Del=20000.. Name=n1',
            '| 1510000:n1 +1');
    end;

    [Test]
    procedure List_Stored150_Last_New_Del10000On_Type()
    begin
        Check('List', '#150', 'Last New Del=10000.. Name=n1',
            '| 1510000:n1');
    end;

    [Test]
    procedure List_Stored150_Last_Newx2_Del1010000On_Type()
    begin
        Check('List', '#150', 'Last New New Del=1010000.. Name=n1',
            '| 1520000:n1 +100');
    end;

    [Test]
    procedure List_Stored150_Key800000_New_Del800000_Type()
    begin
        Check('List', '#150', 'Key=800000 New Del=800000 Name=n1',
            '| 805000:n1 +149');
    end;

    [Test]
    procedure List_Stored150_Key800000_New_Del700000To800000_Type()
    begin
        Check('List', '#150', 'Key=800000 New Del=700000..800000 Name=n1',
            '| 805000:n1 +139');
    end;

    [Test]
    procedure List_Stored150_Key800000_New_Del300000To800000_Type()
    begin
        Check('List', '#150', 'Key=800000 New Del=300000..800000 Name=n1',
            '| 805000:n1 +99');
    end;

    [Test]
    procedure List_Stored150_Key800000_New_Del10000To800000_Type()
    begin
        Check('List', '#150', 'Key=800000 New Del=10000..800000 Name=n1',
            '| 805000:n1 +70');
    end;

    [Test]
    procedure List_Stored150_First_New_Del10000_Type()
    begin
        Check('List', '#150', 'First New Del=10000 Name=n1',
            '| 15000:n1 +149');
    end;

    [Test]
    procedure Card_Stored150_Last_New_Del1500000On_Type()
    begin
        Check('Card', '#150', 'Last New Del=1500000.. Name=n1',
            '| H1/1510000:n1 +149');
    end;

    [Test]
    procedure Card_Stored150_Last_New_Del1460000On_Type()
    begin
        Check('Card', '#150', 'Last New Del=1460000.. Name=n1',
            '| H1/1510000:n1 +145');
    end;

    [Test]
    procedure Card_Stored150_Last_New_Del1410000On_Type()
    begin
        Check('Card', '#150', 'Last New Del=1410000.. Name=n1',
            '| H1/1510000:n1 +140');
    end;

    [Test]
    procedure Card_Stored150_Last_New_Del1400000On_Type()
    begin
        Check('Card', '#150', 'Last New Del=1400000.. Name=n1',
            '| H1/1510000:n1 +139');
    end;

    [Test]
    procedure Card_Stored150_Last_New_Del1320000On_Type()
    begin
        Check('Card', '#150', 'Last New Del=1320000.. Name=n1',
            '| H1/1510000:n1 +131');
    end;

    [Test]
    procedure Card_Stored150_Last_New_Del1310000On_Type()
    begin
        Check('Card', '#150', 'Last New Del=1310000.. Name=n1',
            '| H1/1510000:n1 +130');
    end;

    [Test]
    procedure Card_Stored150_Last_New_Del1300000On_Type()
    begin
        Check('Card', '#150', 'Last New Del=1300000.. Name=n1',
            '| H1/1510000:n1 +129');
    end;

    [Test]
    procedure Card_Stored150_Last_New_Del1210000On_Type()
    begin
        Check('Card', '#150', 'Last New Del=1210000.. Name=n1',
            '| H1/1510000:n1 +120');
    end;

    [Test]
    procedure Card_Stored150_Last_New_Del1200000On_Type()
    begin
        Check('Card', '#150', 'Last New Del=1200000.. Name=n1',
            '| H1/1510000:n1 +119');
    end;

    [Test]
    procedure Card_Stored150_Last_New_Del1110000On_Type()
    begin
        Check('Card', '#150', 'Last New Del=1110000.. Name=n1',
            '| H1/1510000:n1 +110');
    end;

    [Test]
    procedure Card_Stored150_Last_New_Del1100000On_Type()
    begin
        Check('Card', '#150', 'Last New Del=1100000.. Name=n1',
            '| H1/1510000:n1 +109');
    end;

    [Test]
    procedure Card_Stored150_Last_New_Del1090000On_Type()
    begin
        Check('Card', '#150', 'Last New Del=1090000.. Name=n1',
            '| H1/1510000:n1 +108');
    end;

    [Test]
    procedure Card_Stored150_Last_New_Del1010000On_Type()
    begin
        Check('Card', '#150', 'Last New Del=1010000.. Name=n1',
            '| H1/1510000:n1 +100');
    end;

    [Test]
    procedure Card_Stored150_Last_New_Del1000000On_Type()
    begin
        Check('Card', '#150', 'Last New Del=1000000.. Name=n1',
            '| H1/1510000:n1 +99');
    end;

    [Test]
    procedure Card_Stored150_Last_New_Del990000On_Type()
    begin
        Check('Card', '#150', 'Last New Del=990000.. Name=n1',
            '| H1/1510000:n1 +98');
    end;

    [Test]
    procedure Card_Stored150_Last_New_Del510000On_Type()
    begin
        Check('Card', '#150', 'Last New Del=510000.. Name=n1',
            '| H1/1510000:n1 +50');
    end;

    [Test]
    procedure Card_Stored150_Last_New_Del500000On_Type()
    begin
        Check('Card', '#150', 'Last New Del=500000.. Name=n1',
            '| H1/1510000:n1 +49');
    end;

    [Test]
    procedure Card_Stored150_Last_New_Del20000On_Type()
    begin
        Check('Card', '#150', 'Last New Del=20000.. Name=n1',
            '| H1/1510000:n1 +1');
    end;

    [Test]
    procedure Card_Stored150_Last_New_Del10000On_Type()
    begin
        Check('Card', '#150', 'Last New Del=10000.. Name=n1',
            '| H1/1510000:n1');
    end;

    [Test]
    procedure Card_Stored150_Last_Newx2_Del1010000On_Type()
    begin
        Check('Card', '#150', 'Last New New Del=1010000.. Name=n1',
            '| H1/1520000:n1 +100');
    end;

    [Test]
    procedure Card_Stored150_Key800000_New_Del800000_Type()
    begin
        Check('Card', '#150', 'Key=800000 New Del=800000 Name=n1',
            '| H1/805000:n1 +149');
    end;

    [Test]
    procedure Card_Stored150_Key800000_New_Del700000To800000_Type()
    begin
        Check('Card', '#150', 'Key=800000 New Del=700000..800000 Name=n1',
            '| H1/805000:n1 +139');
    end;

    [Test]
    procedure Card_Stored150_Key800000_New_Del300000To800000_Type()
    begin
        Check('Card', '#150', 'Key=800000 New Del=300000..800000 Name=n1',
            '| H1/805000:n1 +99');
    end;

    [Test]
    procedure Card_Stored150_Key800000_New_Del10000To800000_Type()
    begin
        Check('Card', '#150', 'Key=800000 New Del=10000..800000 Name=n1',
            '| H1/805000:n1 +70');
    end;

    [Test]
    procedure Card_Stored150_First_New_Del10000_Type()
    begin
        Check('Card', '#150', 'First New Del=10000 Name=n1',
            '| H1/15000:n1 +149');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_Last_New_Drop30000_Type()
    begin
        Check('List', '10000:a:X 14000:b: 30000:c:X', 'Last New Drop=30000 Name=n1',
            '| 10000:a 14000:b 24000:n1');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_Last_New_Drop30000_Commit_Type()
    begin
        Check('List', '10000:a:X 14000:b: 30000:c:X', 'Last New Drop=30000 Commit Name=n1',
            '| 10000:a 14000:b 24000:n1');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_Last_New_DropAll30000_Type()
    begin
        Check('List', '10000:a:X 14000:b: 30000:c:X', 'Last New DropAll=30000 Name=n1',
            '| 10000:a 14000:b 40000:n1');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_Last_New_DropAll30000_Commit_Type()
    begin
        Check('List', '10000:a:X 14000:b: 30000:c:X', 'Last New DropAll=30000 Commit Name=n1',
            '| 10000:a 14000:b 40000:n1');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_Last_New_RefDel30000_Type()
    begin
        Check('List', '10000:a:X 14000:b: 30000:c:X', 'Last New RefDel=30000 Name=n1',
            '| 10000:a 14000:b 24000:n1');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_Last_New_RefDel30000_Commit_Type()
    begin
        Check('List', '10000:a:X 14000:b: 30000:c:X', 'Last New RefDel=30000 Commit Name=n1',
            '| 10000:a 14000:b 24000:n1');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_Last_New_DelAll30000_Type()
    begin
        Check('List', '10000:a:X 14000:b: 30000:c:X', 'Last New DelAll=30000 Name=n1',
            '| 10000:a 14000:b 40000:n1');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_Last_New_DelAll30000_Commit_Type()
    begin
        Check('List', '10000:a:X 14000:b: 30000:c:X', 'Last New DelAll=30000 Commit Name=n1',
            '| 10000:a 14000:b 40000:n1');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_First_Next_New_Drop14000_Type()
    begin
        Check('List', '10000:a:X 14000:b: 30000:c:X', 'First Next New Drop=14000 Name=n1',
            '| 10000:a 20000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_First_Next_New_Drop14000_Commit_Type()
    begin
        Check('List', '10000:a:X 14000:b: 30000:c:X', 'First Next New Drop=14000 Commit Name=n1',
            '| 10000:a 20000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_First_Next_New_DropAll14000_Type()
    begin
        Check('List', '10000:a:X 14000:b: 30000:c:X', 'First Next New DropAll=14000 Name=n1',
            '| 10000:a 22000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_First_Next_New_DropAll14000_Commit_Type()
    begin
        Check('List', '10000:a:X 14000:b: 30000:c:X', 'First Next New DropAll=14000 Commit Name=n1',
            '| 10000:a 22000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_First_Next_New_RefDel14000_Type()
    begin
        Check('List', '10000:a:X 14000:b: 30000:c:X', 'First Next New RefDel=14000 Name=n1',
            '| 10000:a 20000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_First_Next_New_RefDel14000_Commit_Type()
    begin
        Check('List', '10000:a:X 14000:b: 30000:c:X', 'First Next New RefDel=14000 Commit Name=n1',
            '| 10000:a 20000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_First_Next_New_DelAll14000_Type()
    begin
        Check('List', '10000:a:X 14000:b: 30000:c:X', 'First Next New DelAll=14000 Name=n1',
            '| 10000:a 22000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_First_Next_New_DelAll14000_Commit_Type()
    begin
        Check('List', '10000:a:X 14000:b: 30000:c:X', 'First Next New DelAll=14000 Commit Name=n1',
            '| 10000:a 22000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_Last_New_Drop30000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 14000:b: 30000:c:X', 'Last New Drop=30000 Name=n1',
            '| 10000:a 14000:b 24000:n1');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_Last_New_Drop30000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 14000:b: 30000:c:X', 'Last New Drop=30000 Commit Name=n1',
            '| 10000:a 14000:b 24000:n1');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_Last_New_DropAll30000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 14000:b: 30000:c:X', 'Last New DropAll=30000 Name=n1',
            '| 10000:a 14000:b 40000:n1');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_Last_New_DropAll30000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 14000:b: 30000:c:X', 'Last New DropAll=30000 Commit Name=n1',
            '| 10000:a 14000:b 40000:n1');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_Last_New_RefDel30000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 14000:b: 30000:c:X', 'Last New RefDel=30000 Name=n1',
            '| 10000:a 14000:b 24000:n1');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_Last_New_RefDel30000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 14000:b: 30000:c:X', 'Last New RefDel=30000 Commit Name=n1',
            '| 10000:a 14000:b 24000:n1');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_Last_New_DelAll30000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 14000:b: 30000:c:X', 'Last New DelAll=30000 Name=n1',
            '| 10000:a 14000:b 40000:n1');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_Last_New_DelAll30000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 14000:b: 30000:c:X', 'Last New DelAll=30000 Commit Name=n1',
            '| 10000:a 14000:b 40000:n1');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_First_Next_New_Drop14000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 14000:b: 30000:c:X', 'First Next New Drop=14000 Name=n1',
            '| 10000:a 20000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_First_Next_New_Drop14000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 14000:b: 30000:c:X', 'First Next New Drop=14000 Commit Name=n1',
            '| 10000:a 20000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_First_Next_New_DropAll14000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 14000:b: 30000:c:X', 'First Next New DropAll=14000 Name=n1',
            '| 10000:a 22000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_First_Next_New_DropAll14000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 14000:b: 30000:c:X', 'First Next New DropAll=14000 Commit Name=n1',
            '| 10000:a 22000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_First_Next_New_RefDel14000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 14000:b: 30000:c:X', 'First Next New RefDel=14000 Name=n1',
            '| 10000:a 20000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_First_Next_New_RefDel14000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 14000:b: 30000:c:X', 'First Next New RefDel=14000 Commit Name=n1',
            '| 10000:a 20000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_First_Next_New_DelAll14000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 14000:b: 30000:c:X', 'First Next New DelAll=14000 Name=n1',
            '| 10000:a 22000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_14000_30000_First_Next_New_DelAll14000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 14000:b: 30000:c:X', 'First Next New DelAll=14000 Commit Name=n1',
            '| 10000:a 22000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_Last_New_Drop30000_Type()
    begin
        Check('List', '10000:a:X 20000:b:X 30000:c:X', 'Last New Drop=30000 Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_Last_New_Drop30000_Commit_Type()
    begin
        Check('List', '10000:a:X 20000:b:X 30000:c:X', 'Last New Drop=30000 Commit Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_Last_New_DropAll30000_Type()
    begin
        Check('List', '10000:a:X 20000:b:X 30000:c:X', 'Last New DropAll=30000 Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_Last_New_DropAll30000_Commit_Type()
    begin
        Check('List', '10000:a:X 20000:b:X 30000:c:X', 'Last New DropAll=30000 Commit Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_Last_New_RefDel30000_Type()
    begin
        Check('List', '10000:a:X 20000:b:X 30000:c:X', 'Last New RefDel=30000 Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_Last_New_RefDel30000_Commit_Type()
    begin
        Check('List', '10000:a:X 20000:b:X 30000:c:X', 'Last New RefDel=30000 Commit Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_Last_New_DelAll30000_Type()
    begin
        Check('List', '10000:a:X 20000:b:X 30000:c:X', 'Last New DelAll=30000 Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_Last_New_DelAll30000_Commit_Type()
    begin
        Check('List', '10000:a:X 20000:b:X 30000:c:X', 'Last New DelAll=30000 Commit Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_First_Next_New_Drop20000_Type()
    begin
        Check('List', '10000:a:X 20000:b:X 30000:c:X', 'First Next New Drop=20000 Name=n1',
            '| 10000:a 20000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_First_Next_New_Drop20000_Commit_Type()
    begin
        Check('List', '10000:a:X 20000:b:X 30000:c:X', 'First Next New Drop=20000 Commit Name=n1',
            '| 10000:a 20000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_First_Next_New_DropAll20000_Type()
    begin
        Check('List', '10000:a:X 20000:b:X 30000:c:X', 'First Next New DropAll=20000 Name=n1',
            '| 10000:a 25000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_First_Next_New_DropAll20000_Commit_Type()
    begin
        Check('List', '10000:a:X 20000:b:X 30000:c:X', 'First Next New DropAll=20000 Commit Name=n1',
            '| 10000:a 25000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_First_Next_New_RefDel20000_Type()
    begin
        Check('List', '10000:a:X 20000:b:X 30000:c:X', 'First Next New RefDel=20000 Name=n1',
            '| 10000:a 20000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_First_Next_New_RefDel20000_Commit_Type()
    begin
        Check('List', '10000:a:X 20000:b:X 30000:c:X', 'First Next New RefDel=20000 Commit Name=n1',
            '| 10000:a 20000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_First_Next_New_DelAll20000_Type()
    begin
        Check('List', '10000:a:X 20000:b:X 30000:c:X', 'First Next New DelAll=20000 Name=n1',
            '| 10000:a 25000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_First_Next_New_DelAll20000_Commit_Type()
    begin
        Check('List', '10000:a:X 20000:b:X 30000:c:X', 'First Next New DelAll=20000 Commit Name=n1',
            '| 10000:a 25000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_Last_New_Drop30000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 20000:b:X 30000:c:X', 'Last New Drop=30000 Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_Last_New_Drop30000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 20000:b:X 30000:c:X', 'Last New Drop=30000 Commit Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_Last_New_DropAll30000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 20000:b:X 30000:c:X', 'Last New DropAll=30000 Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_Last_New_DropAll30000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 20000:b:X 30000:c:X', 'Last New DropAll=30000 Commit Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_Last_New_RefDel30000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 20000:b:X 30000:c:X', 'Last New RefDel=30000 Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_Last_New_RefDel30000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 20000:b:X 30000:c:X', 'Last New RefDel=30000 Commit Name=n1',
            '| 10000:a 20000:b 30000:n1');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_Last_New_DelAll30000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 20000:b:X 30000:c:X', 'Last New DelAll=30000 Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_Last_New_DelAll30000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 20000:b:X 30000:c:X', 'Last New DelAll=30000 Commit Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_First_Next_New_Drop20000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 20000:b:X 30000:c:X', 'First Next New Drop=20000 Name=n1',
            '| 10000:a 20000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_First_Next_New_Drop20000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 20000:b:X 30000:c:X', 'First Next New Drop=20000 Commit Name=n1',
            '| 10000:a 20000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_First_Next_New_DropAll20000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 20000:b:X 30000:c:X', 'First Next New DropAll=20000 Name=n1',
            '| 10000:a 25000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_First_Next_New_DropAll20000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 20000:b:X 30000:c:X', 'First Next New DropAll=20000 Commit Name=n1',
            '| 10000:a 25000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_First_Next_New_RefDel20000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 20000:b:X 30000:c:X', 'First Next New RefDel=20000 Name=n1',
            '| 10000:a 20000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_First_Next_New_RefDel20000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 20000:b:X 30000:c:X', 'First Next New RefDel=20000 Commit Name=n1',
            '| 10000:a 20000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_First_Next_New_DelAll20000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 20000:b:X 30000:c:X', 'First Next New DelAll=20000 Name=n1',
            '| 10000:a 25000:n1 30000:c');
    end;

    [Test]
    procedure List_Rows10000_20000_30000_First_Next_New_DelAll20000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '10000:a:X 20000:b:X 30000:c:X', 'First Next New DelAll=20000 Commit Name=n1',
            '| 10000:a 25000:n1 30000:c');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_Last_New_Drop30000_Type()
    begin
        Check('Card', '10000:a:X 14000:b: 30000:c:X', 'Last New Drop=30000 Name=n1',
            '| H1/10000:a H1/14000:b H1/24000:n1');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_Last_New_Drop30000_Commit_Type()
    begin
        Check('Card', '10000:a:X 14000:b: 30000:c:X', 'Last New Drop=30000 Commit Name=n1',
            '| H1/10000:a H1/14000:b H1/24000:n1');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_Last_New_DropAll30000_Type()
    begin
        Check('Card', '10000:a:X 14000:b: 30000:c:X', 'Last New DropAll=30000 Name=n1',
            '| H1/10000:a H1/14000:b H1/40000:n1');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_Last_New_DropAll30000_Commit_Type()
    begin
        Check('Card', '10000:a:X 14000:b: 30000:c:X', 'Last New DropAll=30000 Commit Name=n1',
            '| H1/10000:a H1/14000:b H1/40000:n1');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_Last_New_RefDel30000_Type()
    begin
        Check('Card', '10000:a:X 14000:b: 30000:c:X', 'Last New RefDel=30000 Name=n1',
            '| H1/10000:a H1/14000:b H1/24000:n1');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_Last_New_RefDel30000_Commit_Type()
    begin
        Check('Card', '10000:a:X 14000:b: 30000:c:X', 'Last New RefDel=30000 Commit Name=n1',
            '| H1/10000:a H1/14000:b H1/24000:n1');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_Last_New_DelAll30000_Type()
    begin
        Check('Card', '10000:a:X 14000:b: 30000:c:X', 'Last New DelAll=30000 Name=n1',
            '| H1/10000:a H1/14000:b H1/40000:n1');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_Last_New_DelAll30000_Commit_Type()
    begin
        Check('Card', '10000:a:X 14000:b: 30000:c:X', 'Last New DelAll=30000 Commit Name=n1',
            '| H1/10000:a H1/14000:b H1/40000:n1');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_First_Next_New_Drop14000_Type()
    begin
        Check('Card', '10000:a:X 14000:b: 30000:c:X', 'First Next New Drop=14000 Name=n1',
            '| H1/10000:a H1/20000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_First_Next_New_Drop14000_Commit_Type()
    begin
        Check('Card', '10000:a:X 14000:b: 30000:c:X', 'First Next New Drop=14000 Commit Name=n1',
            '| H1/10000:a H1/20000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_First_Next_New_DropAll14000_Type()
    begin
        Check('Card', '10000:a:X 14000:b: 30000:c:X', 'First Next New DropAll=14000 Name=n1',
            '| H1/10000:a H1/22000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_First_Next_New_DropAll14000_Commit_Type()
    begin
        Check('Card', '10000:a:X 14000:b: 30000:c:X', 'First Next New DropAll=14000 Commit Name=n1',
            '| H1/10000:a H1/22000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_First_Next_New_RefDel14000_Type()
    begin
        Check('Card', '10000:a:X 14000:b: 30000:c:X', 'First Next New RefDel=14000 Name=n1',
            '| H1/10000:a H1/20000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_First_Next_New_RefDel14000_Commit_Type()
    begin
        Check('Card', '10000:a:X 14000:b: 30000:c:X', 'First Next New RefDel=14000 Commit Name=n1',
            '| H1/10000:a H1/20000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_First_Next_New_DelAll14000_Type()
    begin
        Check('Card', '10000:a:X 14000:b: 30000:c:X', 'First Next New DelAll=14000 Name=n1',
            '| H1/10000:a H1/22000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_First_Next_New_DelAll14000_Commit_Type()
    begin
        Check('Card', '10000:a:X 14000:b: 30000:c:X', 'First Next New DelAll=14000 Commit Name=n1',
            '| H1/10000:a H1/22000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_Last_New_Drop30000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 14000:b: 30000:c:X', 'Last New Drop=30000 Name=n1',
            '| H1/10000:a H1/14000:b H1/24000:n1');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_Last_New_Drop30000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 14000:b: 30000:c:X', 'Last New Drop=30000 Commit Name=n1',
            '| H1/10000:a H1/14000:b H1/24000:n1');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_Last_New_DropAll30000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 14000:b: 30000:c:X', 'Last New DropAll=30000 Name=n1',
            '| H1/10000:a H1/14000:b H1/40000:n1');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_Last_New_DropAll30000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 14000:b: 30000:c:X', 'Last New DropAll=30000 Commit Name=n1',
            '| H1/10000:a H1/14000:b H1/40000:n1');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_Last_New_RefDel30000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 14000:b: 30000:c:X', 'Last New RefDel=30000 Name=n1',
            '| H1/10000:a H1/14000:b H1/24000:n1');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_Last_New_RefDel30000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 14000:b: 30000:c:X', 'Last New RefDel=30000 Commit Name=n1',
            '| H1/10000:a H1/14000:b H1/24000:n1');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_Last_New_DelAll30000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 14000:b: 30000:c:X', 'Last New DelAll=30000 Name=n1',
            '| H1/10000:a H1/14000:b H1/40000:n1');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_Last_New_DelAll30000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 14000:b: 30000:c:X', 'Last New DelAll=30000 Commit Name=n1',
            '| H1/10000:a H1/14000:b H1/40000:n1');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_First_Next_New_Drop14000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 14000:b: 30000:c:X', 'First Next New Drop=14000 Name=n1',
            '| H1/10000:a H1/20000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_First_Next_New_Drop14000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 14000:b: 30000:c:X', 'First Next New Drop=14000 Commit Name=n1',
            '| H1/10000:a H1/20000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_First_Next_New_DropAll14000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 14000:b: 30000:c:X', 'First Next New DropAll=14000 Name=n1',
            '| H1/10000:a H1/22000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_First_Next_New_DropAll14000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 14000:b: 30000:c:X', 'First Next New DropAll=14000 Commit Name=n1',
            '| H1/10000:a H1/22000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_First_Next_New_RefDel14000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 14000:b: 30000:c:X', 'First Next New RefDel=14000 Name=n1',
            '| H1/10000:a H1/20000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_First_Next_New_RefDel14000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 14000:b: 30000:c:X', 'First Next New RefDel=14000 Commit Name=n1',
            '| H1/10000:a H1/20000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_First_Next_New_DelAll14000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 14000:b: 30000:c:X', 'First Next New DelAll=14000 Name=n1',
            '| H1/10000:a H1/22000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_14000_30000_First_Next_New_DelAll14000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 14000:b: 30000:c:X', 'First Next New DelAll=14000 Commit Name=n1',
            '| H1/10000:a H1/22000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_Last_New_Drop30000_Type()
    begin
        Check('Card', '10000:a:X 20000:b:X 30000:c:X', 'Last New Drop=30000 Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_Last_New_Drop30000_Commit_Type()
    begin
        Check('Card', '10000:a:X 20000:b:X 30000:c:X', 'Last New Drop=30000 Commit Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_Last_New_DropAll30000_Type()
    begin
        Check('Card', '10000:a:X 20000:b:X 30000:c:X', 'Last New DropAll=30000 Name=n1',
            '| H1/10000:a H1/20000:b H1/40000:n1');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_Last_New_DropAll30000_Commit_Type()
    begin
        Check('Card', '10000:a:X 20000:b:X 30000:c:X', 'Last New DropAll=30000 Commit Name=n1',
            '| H1/10000:a H1/20000:b H1/40000:n1');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_Last_New_RefDel30000_Type()
    begin
        Check('Card', '10000:a:X 20000:b:X 30000:c:X', 'Last New RefDel=30000 Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_Last_New_RefDel30000_Commit_Type()
    begin
        Check('Card', '10000:a:X 20000:b:X 30000:c:X', 'Last New RefDel=30000 Commit Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_Last_New_DelAll30000_Type()
    begin
        Check('Card', '10000:a:X 20000:b:X 30000:c:X', 'Last New DelAll=30000 Name=n1',
            '| H1/10000:a H1/20000:b H1/40000:n1');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_Last_New_DelAll30000_Commit_Type()
    begin
        Check('Card', '10000:a:X 20000:b:X 30000:c:X', 'Last New DelAll=30000 Commit Name=n1',
            '| H1/10000:a H1/20000:b H1/40000:n1');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_First_Next_New_Drop20000_Type()
    begin
        Check('Card', '10000:a:X 20000:b:X 30000:c:X', 'First Next New Drop=20000 Name=n1',
            '| H1/10000:a H1/20000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_First_Next_New_Drop20000_Commit_Type()
    begin
        Check('Card', '10000:a:X 20000:b:X 30000:c:X', 'First Next New Drop=20000 Commit Name=n1',
            '| H1/10000:a H1/20000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_First_Next_New_DropAll20000_Type()
    begin
        Check('Card', '10000:a:X 20000:b:X 30000:c:X', 'First Next New DropAll=20000 Name=n1',
            '| H1/10000:a H1/25000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_First_Next_New_DropAll20000_Commit_Type()
    begin
        Check('Card', '10000:a:X 20000:b:X 30000:c:X', 'First Next New DropAll=20000 Commit Name=n1',
            '| H1/10000:a H1/25000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_First_Next_New_RefDel20000_Type()
    begin
        Check('Card', '10000:a:X 20000:b:X 30000:c:X', 'First Next New RefDel=20000 Name=n1',
            '| H1/10000:a H1/20000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_First_Next_New_RefDel20000_Commit_Type()
    begin
        Check('Card', '10000:a:X 20000:b:X 30000:c:X', 'First Next New RefDel=20000 Commit Name=n1',
            '| H1/10000:a H1/20000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_First_Next_New_DelAll20000_Type()
    begin
        Check('Card', '10000:a:X 20000:b:X 30000:c:X', 'First Next New DelAll=20000 Name=n1',
            '| H1/10000:a H1/25000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_First_Next_New_DelAll20000_Commit_Type()
    begin
        Check('Card', '10000:a:X 20000:b:X 30000:c:X', 'First Next New DelAll=20000 Commit Name=n1',
            '| H1/10000:a H1/25000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_Last_New_Drop30000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 20000:b:X 30000:c:X', 'Last New Drop=30000 Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_Last_New_Drop30000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 20000:b:X 30000:c:X', 'Last New Drop=30000 Commit Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_Last_New_DropAll30000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 20000:b:X 30000:c:X', 'Last New DropAll=30000 Name=n1',
            '| H1/10000:a H1/20000:b H1/40000:n1');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_Last_New_DropAll30000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 20000:b:X 30000:c:X', 'Last New DropAll=30000 Commit Name=n1',
            '| H1/10000:a H1/20000:b H1/40000:n1');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_Last_New_RefDel30000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 20000:b:X 30000:c:X', 'Last New RefDel=30000 Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_Last_New_RefDel30000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 20000:b:X 30000:c:X', 'Last New RefDel=30000 Commit Name=n1',
            '| H1/10000:a H1/20000:b H1/30000:n1');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_Last_New_DelAll30000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 20000:b:X 30000:c:X', 'Last New DelAll=30000 Name=n1',
            '| H1/10000:a H1/20000:b H1/40000:n1');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_Last_New_DelAll30000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 20000:b:X 30000:c:X', 'Last New DelAll=30000 Commit Name=n1',
            '| H1/10000:a H1/20000:b H1/40000:n1');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_First_Next_New_Drop20000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 20000:b:X 30000:c:X', 'First Next New Drop=20000 Name=n1',
            '| H1/10000:a H1/20000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_First_Next_New_Drop20000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 20000:b:X 30000:c:X', 'First Next New Drop=20000 Commit Name=n1',
            '| H1/10000:a H1/20000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_First_Next_New_DropAll20000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 20000:b:X 30000:c:X', 'First Next New DropAll=20000 Name=n1',
            '| H1/10000:a H1/25000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_First_Next_New_DropAll20000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 20000:b:X 30000:c:X', 'First Next New DropAll=20000 Commit Name=n1',
            '| H1/10000:a H1/25000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_First_Next_New_RefDel20000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 20000:b:X 30000:c:X', 'First Next New RefDel=20000 Name=n1',
            '| H1/10000:a H1/20000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_First_Next_New_RefDel20000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 20000:b:X 30000:c:X', 'First Next New RefDel=20000 Commit Name=n1',
            '| H1/10000:a H1/20000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_First_Next_New_DelAll20000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 20000:b:X 30000:c:X', 'First Next New DelAll=20000 Name=n1',
            '| H1/10000:a H1/25000:n1 H1/30000:c');
    end;

    [Test]
    procedure Card_Rows10000_20000_30000_First_Next_New_DelAll20000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('Card', '10000:a:X 20000:b:X 30000:c:X', 'First Next New DelAll=20000 Commit Name=n1',
            '| H1/10000:a H1/25000:n1 H1/30000:c');
    end;

    [Test]
    procedure BigList_Rows10000_14000_30000_Last_New_RefDel30000_Type()
    begin
        Check('BigList', '10000:a:X 14000:b: 30000:c:X', 'Last New RefDel=30000 Name=n1',
            '| 10000:a 14000:b 40000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_14000_30000_Last_New_RefDel30000_Commit_Type()
    begin
        Check('BigList', '10000:a:X 14000:b: 30000:c:X', 'Last New RefDel=30000 Commit Name=n1',
            '| 10000:a 14000:b 40000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_14000_30000_Last_New_DelAll30000_Type()
    begin
        Check('BigList', '10000:a:X 14000:b: 30000:c:X', 'Last New DelAll=30000 Name=n1',
            '| 10000:a 14000:b 40000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_14000_30000_Last_New_DelAll30000_Commit_Type()
    begin
        Check('BigList', '10000:a:X 14000:b: 30000:c:X', 'Last New DelAll=30000 Commit Name=n1',
            '| 10000:a 14000:b 40000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_14000_30000_First_Next_New_RefDel14000_Type()
    begin
        Check('BigList', '10000:a:X 14000:b: 30000:c:X', 'First Next New RefDel=14000 Name=n1',
            '| 10000:a 22000:n1 30000:c');
    end;

    [Test]
    procedure BigList_Rows10000_14000_30000_First_Next_New_RefDel14000_Commit_Type()
    begin
        Check('BigList', '10000:a:X 14000:b: 30000:c:X', 'First Next New RefDel=14000 Commit Name=n1',
            '| 10000:a 22000:n1 30000:c');
    end;

    [Test]
    procedure BigList_Rows10000_14000_30000_First_Next_New_DelAll14000_Type()
    begin
        Check('BigList', '10000:a:X 14000:b: 30000:c:X', 'First Next New DelAll=14000 Name=n1',
            '| 10000:a 22000:n1 30000:c');
    end;

    [Test]
    procedure BigList_Rows10000_14000_30000_First_Next_New_DelAll14000_Commit_Type()
    begin
        Check('BigList', '10000:a:X 14000:b: 30000:c:X', 'First Next New DelAll=14000 Commit Name=n1',
            '| 10000:a 22000:n1 30000:c');
    end;

    [Test]
    procedure BigList_Rows10000_20000_30000_Last_New_RefDel30000_Type()
    begin
        Check('BigList', '10000:a:X 20000:b:X 30000:c:X', 'Last New RefDel=30000 Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_20000_30000_Last_New_RefDel30000_Commit_Type()
    begin
        Check('BigList', '10000:a:X 20000:b:X 30000:c:X', 'Last New RefDel=30000 Commit Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_20000_30000_Last_New_DelAll30000_Type()
    begin
        Check('BigList', '10000:a:X 20000:b:X 30000:c:X', 'Last New DelAll=30000 Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_20000_30000_Last_New_DelAll30000_Commit_Type()
    begin
        Check('BigList', '10000:a:X 20000:b:X 30000:c:X', 'Last New DelAll=30000 Commit Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_20000_30000_First_Next_New_RefDel20000_Type()
    begin
        Check('BigList', '10000:a:X 20000:b:X 30000:c:X', 'First Next New RefDel=20000 Name=n1',
            '| 10000:a 25000:n1 30000:c');
    end;

    [Test]
    procedure BigList_Rows10000_20000_30000_First_Next_New_RefDel20000_Commit_Type()
    begin
        Check('BigList', '10000:a:X 20000:b:X 30000:c:X', 'First Next New RefDel=20000 Commit Name=n1',
            '| 10000:a 25000:n1 30000:c');
    end;

    [Test]
    procedure BigList_Rows10000_20000_30000_First_Next_New_DelAll20000_Type()
    begin
        Check('BigList', '10000:a:X 20000:b:X 30000:c:X', 'First Next New DelAll=20000 Name=n1',
            '| 10000:a 25000:n1 30000:c');
    end;

    [Test]
    procedure BigList_Rows10000_20000_30000_First_Next_New_DelAll20000_Commit_Type()
    begin
        Check('BigList', '10000:a:X 20000:b:X 30000:c:X', 'First Next New DelAll=20000 Commit Name=n1',
            '| 10000:a 25000:n1 30000:c');
    end;

    [Test]
    procedure BigList_Rows10000_14000_30000_Last_New_RefDel30000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('BigList', '10000:a:X 14000:b: 30000:c:X', 'Last New RefDel=30000 Name=n1',
            '| 10000:a 14000:b 40000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_14000_30000_Last_New_RefDel30000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('BigList', '10000:a:X 14000:b: 30000:c:X', 'Last New RefDel=30000 Commit Name=n1',
            '| 10000:a 14000:b 40000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_14000_30000_Last_New_DelAll30000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('BigList', '10000:a:X 14000:b: 30000:c:X', 'Last New DelAll=30000 Name=n1',
            '| 10000:a 14000:b 40000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_14000_30000_Last_New_DelAll30000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('BigList', '10000:a:X 14000:b: 30000:c:X', 'Last New DelAll=30000 Commit Name=n1',
            '| 10000:a 14000:b 40000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_14000_30000_First_Next_New_RefDel14000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('BigList', '10000:a:X 14000:b: 30000:c:X', 'First Next New RefDel=14000 Name=n1',
            '| 10000:a 22000:n1 30000:c');
    end;

    [Test]
    procedure BigList_Rows10000_14000_30000_First_Next_New_RefDel14000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('BigList', '10000:a:X 14000:b: 30000:c:X', 'First Next New RefDel=14000 Commit Name=n1',
            '| 10000:a 22000:n1 30000:c');
    end;

    [Test]
    procedure BigList_Rows10000_14000_30000_First_Next_New_DelAll14000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('BigList', '10000:a:X 14000:b: 30000:c:X', 'First Next New DelAll=14000 Name=n1',
            '| 10000:a 22000:n1 30000:c');
    end;

    [Test]
    procedure BigList_Rows10000_14000_30000_First_Next_New_DelAll14000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('BigList', '10000:a:X 14000:b: 30000:c:X', 'First Next New DelAll=14000 Commit Name=n1',
            '| 10000:a 22000:n1 30000:c');
    end;

    [Test]
    procedure BigList_Rows10000_20000_30000_Last_New_RefDel30000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('BigList', '10000:a:X 20000:b:X 30000:c:X', 'Last New RefDel=30000 Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_20000_30000_Last_New_RefDel30000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('BigList', '10000:a:X 20000:b:X 30000:c:X', 'Last New RefDel=30000 Commit Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_20000_30000_Last_New_DelAll30000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('BigList', '10000:a:X 20000:b:X 30000:c:X', 'Last New DelAll=30000 Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_20000_30000_Last_New_DelAll30000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('BigList', '10000:a:X 20000:b:X 30000:c:X', 'Last New DelAll=30000 Commit Name=n1',
            '| 10000:a 20000:b 40000:n1');
    end;

    [Test]
    procedure BigList_Rows10000_20000_30000_First_Next_New_RefDel20000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('BigList', '10000:a:X 20000:b:X 30000:c:X', 'First Next New RefDel=20000 Name=n1',
            '| 10000:a 25000:n1 30000:c');
    end;

    [Test]
    procedure BigList_Rows10000_20000_30000_First_Next_New_RefDel20000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('BigList', '10000:a:X 20000:b:X 30000:c:X', 'First Next New RefDel=20000 Commit Name=n1',
            '| 10000:a 25000:n1 30000:c');
    end;

    [Test]
    procedure BigList_Rows10000_20000_30000_First_Next_New_DelAll20000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('BigList', '10000:a:X 20000:b:X 30000:c:X', 'First Next New DelAll=20000 Name=n1',
            '| 10000:a 25000:n1 30000:c');
    end;

    [Test]
    procedure BigList_Rows10000_20000_30000_First_Next_New_DelAll20000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('BigList', '10000:a:X 20000:b:X 30000:c:X', 'First Next New DelAll=20000 Commit Name=n1',
            '| 10000:a 25000:n1 30000:c');
    end;

    [Test]
    procedure List_Stored150_Last_New_Drop1500000On_Type()
    begin
        Check('List', '#150', 'Last New Drop=1500000.. Name=n1',
            '| 1500000:n1 +149');
    end;

    [Test]
    procedure List_Stored150_Last_New_Drop1500000On_Commit_Type()
    begin
        Check('List', '#150', 'Last New Drop=1500000.. Commit Name=n1',
            '| 1500000:n1 +149');
    end;

    [Test]
    procedure List_Stored150_Last_New_DelAll1500000On_Type()
    begin
        Check('List', '#150', 'Last New DelAll=1500000.. Name=n1',
            '| 1510000:n1 +149');
    end;

    [Test]
    procedure List_Stored150_Last_New_DelAll1500000On_Commit_Type()
    begin
        Check('List', '#150', 'Last New DelAll=1500000.. Commit Name=n1',
            '| 1510000:n1 +149');
    end;

    [Test]
    procedure List_Stored150_Key800000_New_Drop800000_Type()
    begin
        Check('List', '#150', 'Key=800000 New Drop=800000 Name=n1',
            '| 800000:n1 +149');
    end;

    [Test]
    procedure List_Stored150_Key800000_New_Drop800000_Commit_Type()
    begin
        Check('List', '#150', 'Key=800000 New Drop=800000 Commit Name=n1',
            '| 800000:n1 +149');
    end;

    [Test]
    procedure List_Stored150_Key800000_New_DelAll800000_Type()
    begin
        Check('List', '#150', 'Key=800000 New DelAll=800000 Name=n1',
            '| 805000:n1 +149');
    end;

    [Test]
    procedure List_Stored150_Key800000_New_DelAll800000_Commit_Type()
    begin
        Check('List', '#150', 'Key=800000 New DelAll=800000 Commit Name=n1',
            '| 805000:n1 +149');
    end;

    [Test]
    procedure List_Stored150_Last_New_Drop1500000On_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '#150', 'Last New Drop=1500000.. Name=n1',
            '| 1500000:n1 +149');
    end;

    [Test]
    procedure List_Stored150_Last_New_Drop1500000On_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '#150', 'Last New Drop=1500000.. Commit Name=n1',
            '| 1500000:n1 +149');
    end;

    [Test]
    procedure List_Stored150_Last_New_DelAll1500000On_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '#150', 'Last New DelAll=1500000.. Name=n1',
            '| 1510000:n1 +149');
    end;

    [Test]
    procedure List_Stored150_Last_New_DelAll1500000On_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '#150', 'Last New DelAll=1500000.. Commit Name=n1',
            '| 1510000:n1 +149');
    end;

    [Test]
    procedure List_Stored150_Key800000_New_Drop800000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '#150', 'Key=800000 New Drop=800000 Name=n1',
            '| 800000:n1 +149');
    end;

    [Test]
    procedure List_Stored150_Key800000_New_Drop800000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '#150', 'Key=800000 New Drop=800000 Commit Name=n1',
            '| 800000:n1 +149');
    end;

    [Test]
    procedure List_Stored150_Key800000_New_DelAll800000_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '#150', 'Key=800000 New DelAll=800000 Name=n1',
            '| 805000:n1 +149');
    end;

    [Test]
    procedure List_Stored150_Key800000_New_DelAll800000_Commit_Type_NoAsserterror()
    begin
        CheckNoAsserterror('List', '#150', 'Key=800000 New DelAll=800000 Commit Name=n1',
            '| 805000:n1 +149');
    end;

    local procedure Check(Kind: Text; Seed: Text; Steps: Text; Expected: Text)
    var
        PageSteps: Codeunit "ASN Page Steps";
    begin
        Assert.AreEqual(Expected, PageSteps.Run(Kind, Seed, Steps), Steps);
    end;

    local procedure CheckNoAsserterror(Kind: Text; Seed: Text; Steps: Text; Expected: Text)
    var
        PageSteps: Codeunit "ASN Page Steps";
    begin
        Assert.AreEqual(Expected, PageSteps.RunPlain(Kind, Seed, Steps), Steps);
    end;
}
