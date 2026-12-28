codeunit 99799 "Repro Orders Test 1228"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure GoToRecordFindsTheSecondRowOfAFilteredTemporaryList()
    var
        TempRow: Record "Repro Order Row 1228" temporary;
        Orders: TestPage "Repro Orders 1228";
    begin
        Orders.OpenView();
        Orders.Filter.SetFilter("Item No.", 'BIKE');

        TempRow."Order No." := 'O109';
        TempRow."Line No." := 10000;
        Orders.GoToRecord(TempRow);
        Assert.AreEqual('No', Format(Orders.Flag.AsBoolean()), 'O2');

        TempRow."Order No." := 'O110';
        Orders.GoToRecord(TempRow);
        Assert.AreEqual('Yes', Format(Orders.Flag.AsBoolean()), 'O3');
        Orders.Close();
    end;
}
