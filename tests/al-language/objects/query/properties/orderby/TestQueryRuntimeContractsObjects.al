// Split from TestQueryRuntimeContracts.al (corpus restructure): the tests of this file that belong to objects/query/properties/orderby.

codeunit 50106 "Probe Query Contracts Obj"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    local procedure Ins(EntryNo: Integer; TextValue: Text; IntegerValue: Integer; DecimalValue: Decimal)
    var
        ALTUniversal: Record "ALT Universal";
    begin
        ALTUniversal.Init();
        ALTUniversal."Entry No." := EntryNo;
        ALTUniversal."Text Field" := CopyStr(TextValue, 1, 100);
        ALTUniversal."Integer Field" := IntegerValue;
        ALTUniversal."Decimal Field" := DecimalValue;
        ALTUniversal.Insert();
    end;

    local procedure InsertMixedCaseTexts()
    begin
        Ins(1, 'b', 0, 0);
        Ins(2, 'B', 0, 0);
        Ins(3, 'a', 0, 0);
        Ins(4, 'A', 0, 0);
        Ins(5, '_x', 0, 0);
        Ins(6, '1', 0, 0);
        Ins(7, 'Z', 0, 0);
        Ins(8, 'a b', 0, 0);
        Ins(9, 'ab', 0, 0);
        Ins(10, 'ä', 0, 0);
        Ins(11, 'a', 0, 0);
    end;

    [Test]
    procedure Query_OrderByText_UsesTheDatabaseCollation_NotOrdinalOrder()
    // CLAIM: text sorts by the database collation: punctuation, then digits, then letters with lower case before upper case and accents after the plain letter.
    var
        Q: Query "Probe Q Text";
        Rows: Text;
    begin
        Initialize();
        InsertMixedCaseTexts();

        Q.Open();
        while Q.Read() do
            Rows += Format(Q.Entry) + ':' + Q.Txt + ' ';
        Q.Close();

        Assert.AreEqual('5:_x 6:1 3:a 11:a 4:A 10:ä 8:a b 9:ab 1:b 2:B 7:Z ', Rows, 'row order for Text Field ascending');
    end;
}
