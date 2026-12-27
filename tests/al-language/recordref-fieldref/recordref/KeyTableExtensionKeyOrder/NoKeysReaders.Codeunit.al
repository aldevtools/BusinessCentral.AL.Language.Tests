// Probe (AL Runner issue 10802). A table without a keys section whose extension declares a key: what the record and
// RecordRef statements that use the primary key or the key order do.
codeunit 74761 "LT KEO No Keys Readers"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Get_FindsByTheFirstField()
    var
        Row: Record "LT KEO NK Get";
    begin
        Row.Id := 1;
        Row.ELive := 5;
        Row.Insert();
        Assert.IsTrue(Row.Get(1), 'Get by the first field');
    end;

    [Test]
    procedure Insert_SecondRowOfOneIdIsADuplicate()
    var
        Row: Record "LT KEO NK Dup";
    begin
        Row.Id := 1;
        Row.ELive := 5;
        Row.Insert();
        Row.ELive := 6;
        Assert.IsFalse(Row.Insert(), 'a second row of Id 1');
    end;

    [Test]
    procedure DefaultOrder_IsByTheFirstField()
    var
        Row: Record "LT KEO NK Order";
    begin
        Row.Id := 2;
        Row.ELive := 1;
        Row.Insert();
        Row.Id := 1;
        Row.ELive := 2;
        Row.Insert();
        Row.FindFirst();
        Assert.AreEqual(1, Row.Id, 'Id of the first row');
    end;

    [Test]
    procedure SetCurrentKey_OnTheExtensionField()
    var
        Row: Record "LT KEO NK SetKey";
    begin
        Row.Id := 1;
        Row.ELive := 2;
        Row.Insert();
        Row.Id := 2;
        Row.ELive := 1;
        Row.Insert();
        Row.SetCurrentKey(ELive);
        Row.FindFirst();
        Assert.AreEqual(2, Row.Id, 'Id of the first row');
    end;

    [Test]
    procedure CurrentKeyIndex_OfTheExtensionKeyIsTwo()
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(Database::"LT KEO NK KeyNo");
        RecRef.CurrentKeyIndex(2);
        Assert.AreEqual(2, RecRef.CurrentKeyIndex(), 'CurrentKeyIndex');
    end;

    [Test]
    procedure SetView_SortingOnTheExtensionField()
    var
        Row: Record "LT KEO NK View";
    begin
        Row.SetView('SORTING(ELive)');
        Assert.AreEqual('ELive', Row.CurrentKey(), 'CurrentKey');
    end;

    [Test]
    procedure RecordRefCurrentKey_IsTheFirstField()
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(Database::"LT KEO NK RefKey");
        Assert.AreEqual('Id', RecRef.CurrentKey(), 'CurrentKey');
    end;

    [Test]
    procedure DisabledSumKey_MaintainSIFTIndexIsNo()
    var
        KeyRow: Record "Key";
    begin
        KeyRow.Get(Database::"LT KEO NK Sift", 2);
        Assert.IsFalse(KeyRow.MaintainSIFTIndex, 'MaintainSIFTIndex of the disabled key');
    end;
}
