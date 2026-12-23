// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-obsoletestate-property
// Scope: in-scope
// Fixtures used: own tables 73820 to 73825, 73828 and 73833 to 73835, table extensions 73820 and 73833 to 73836 (folder
// KeyTableExtensionKeyOrder for the last ones); test codeunit 73826.
// local object: the keys of the tables are what the tests measure.
// Probe (AL Runner issue 10802): the rows of the Key virtual table for keys declared with ObsoleteState = Removed, beside live
//   keys with the same properties. Read: "No.", Key, Enabled, MaintainSIFTIndex, SumIndexFields, Unique, ObsoleteState of every
//   row, and Clustered of the Removed key that declares it.
// BC versions: 27, 28, 29 by CI
table 73820 "LT RKR Props"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F1; Integer) { }
        field(3; F2; Integer) { }
        field(4; F3; Integer) { }
        field(5; F4; Integer) { }
        field(6; F5; Integer) { }
        field(7; F6; Integer) { }
        field(8; F7; Integer) { }
        field(9; F8; Integer) { }
        field(10; Amt; Integer) { }
        field(11; Gone; Integer) { ObsoleteState = Removed; ObsoleteReason = 'gone'; }
    }
    keys
    {
        key(PK; Id) { }
        key(REn; F1) { ObsoleteState = Removed; ObsoleteReason = 'gone'; Enabled = false; }
        key(LEn; F2) { Enabled = false; }
        key(RSum; F3) { ObsoleteState = Removed; ObsoleteReason = 'gone'; SumIndexFields = Amt; }
        key(LSum; F4) { SumIndexFields = Amt; }
        key(RNoSift; F5) { ObsoleteState = Removed; ObsoleteReason = 'gone'; SumIndexFields = Amt; MaintainSIFTIndex = false; }
        key(RUni; F6) { ObsoleteState = Removed; ObsoleteReason = 'gone'; Unique = true; }
        key(LUni; F7) { Unique = true; }
        key(RCase; f8, ID) { ObsoleteState = Removed; ObsoleteReason = 'gone'; }
        key(RGoneFld; Gone) { ObsoleteState = Removed; ObsoleteReason = 'gone'; }
    }
}

table 73821 "LT RKR Clustered"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F1; Integer) { }
        field(3; F2; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = false; }
        key(RCl; F1) { ObsoleteState = Removed; ObsoleteReason = 'gone'; Clustered = true; }
        key(L; F2) { }
    }
}

table 73822 "LT RKR Three"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(4; C; Integer) { }
        field(5; D; Integer) { }
        field(6; E; Integer) { }
    }
    keys
    {
        key(PK; Id) { }
        key(R1; A) { ObsoleteState = Removed; ObsoleteReason = 'gone'; }
        key(R2; B) { ObsoleteState = Removed; ObsoleteReason = 'gone'; }
        key(R3; C) { ObsoleteState = Removed; ObsoleteReason = 'gone'; }
        key(L; D) { }
        key(R4; E) { ObsoleteState = Removed; ObsoleteReason = 'gone'; }
    }
}

table 73823 "LT RKR Temporary"
{
    TableType = Temporary;
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
    }
    keys
    {
        key(PK; Id) { }
        key(R1; A) { ObsoleteState = Removed; ObsoleteReason = 'gone'; }
        key(L; B) { }
    }
}

table 73824 "LT RKR Extended"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; B; Integer) { }
    }
    keys
    {
        key(PK; Id) { }
        key(L; B) { }
    }
}

tableextension 73820 "LT RKR Extension" extends "LT RKR Extended"
{
    fields
    {
        field(73820; X; Integer) { }
        field(73821; Y; Integer) { }
    }
    keys
    {
        key(RX; X) { ObsoleteState = Removed; ObsoleteReason = 'gone'; }
        key(LY; Y) { }
    }
}

table 73825 "LT RKR Sift"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(4; C; Integer) { }
        field(5; D; Integer) { }
        field(6; E; Integer) { }
        field(10; Amt; Decimal) { }
    }
    keys
    {
        key(PK; Id) { }
        key(ROff; A) { Enabled = false; SumIndexFields = Amt; ObsoleteState = Removed; ObsoleteReason = 'gone'; }
        key(LOff; B) { Enabled = false; SumIndexFields = Amt; }
        key(LOffSift; C) { Enabled = false; SumIndexFields = Amt; MaintainSIFTIndex = true; }
        key(LOffPend; D) { Enabled = false; SumIndexFields = Amt; ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; }
        key(LOn; E) { Enabled = true; SumIndexFields = Amt; }
    }
}

table 73828 "LT RKR Sift Temporary"
{
    TableType = Temporary;
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; A; Integer) { }
        field(10; Amt; Decimal) { }
    }
    keys
    {
        key(PK; Id) { }
        key(LOff; A) { Enabled = false; SumIndexFields = Amt; }
    }
}

codeunit 73826 "LT RKR Removed Key Rows"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    local procedure Rows(TableNo: Integer): Text
    var
        KeyRow: Record "Key";
        Found: Text;
    begin
        KeyRow.SetRange(TableNo, TableNo);
        if KeyRow.FindSet() then
            repeat
                Found += StrSubstNo('[%1;%2;%3;%4;%5;%6;%7]', KeyRow."No.", KeyRow."Key", Format(KeyRow.Enabled, 0, 2),
                    Format(KeyRow.MaintainSIFTIndex, 0, 2), KeyRow.SumIndexFields, Format(KeyRow.Unique, 0, 2),
                    Format(KeyRow.ObsoleteState, 0, 2));
            until KeyRow.Next() = 0;
        exit(Found);
    end;

    [Test]
    procedure RemovedKeys_ShowTheirDeclaredProperties()
    var
        RecRef: RecordRef;
    begin
        Assert.AreEqual(
            '[1;Id;1;0;;0;0]'
            + '[2;F1;0;0;;0;2]'
            + '[3;F2;0;0;;0;0]'
            + '[4;F3;1;1;Amt;0;2]'
            + '[5;F4;1;1;Amt;0;0]'
            + '[6;F5;1;0;Amt;0;2]'
            + '[7;F6;1;0;;1;2]'
            + '[8;F7;1;0;;1;0]'
            + '[9;F8,Id;1;0;;0;2]'
            + '[10;Gone;1;0;;0;2]'
            + '[11;$systemId;1;0;;1;0]',
            Rows(Database::"LT RKR Props"), 'rows of the Key table');
        RecRef.Open(Database::"LT RKR Props");
        Assert.AreEqual(5, RecRef.KeyCount(), 'KeyCount() leaves the Removed keys out');
    end;

    [Test]
    procedure SeveralRemovedKeys_AreNumberedInDeclarationOrder()
    var
        RecRef: RecordRef;
    begin
        Assert.AreEqual(
            '[1;Id;1;0;;0;0]'
            + '[2;A;1;0;;0;2]'
            + '[3;B;1;0;;0;2]'
            + '[4;C;1;0;;0;2]'
            + '[5;D;1;0;;0;0]'
            + '[6;E;1;0;;0;2]'
            + '[7;$systemId;1;0;;1;0]',
            Rows(Database::"LT RKR Three"), 'rows of the Key table');
        RecRef.Open(Database::"LT RKR Three");
        Assert.AreEqual(3, RecRef.KeyCount(), 'KeyCount() leaves the Removed keys out');
    end;

    [Test]
    procedure RemovedKeyOfATemporaryTable_HasARow()
    var
        KeyRow: Record "Key";
    begin
        KeyRow.SetRange(TableNo, Database::"LT RKR Temporary");
        KeyRow.SetRange("Key", 'A');
        KeyRow.FindFirst();
        Assert.AreEqual(2, KeyRow."No.", 'No. of the Removed key');
        Assert.AreEqual(KeyRow.ObsoleteState::Removed, KeyRow.ObsoleteState, 'ObsoleteState of the Removed key');
    end;

    [Test]
    procedure RemovedKeyOfATableExtension_HasARow()
    var
        RecRef: RecordRef;
    begin
        Assert.AreEqual(
            '[1;Id;1;0;;0;0]'
            + '[2;B;1;0;;0;0]'
            + '[3;X;1;0;;0;2]'
            + '[4;Y;1;0;;0;0]'
            + '[5;$systemId;1;0;;1;0]',
            Rows(Database::"LT RKR Extended"), 'rows of the Key table');
        RecRef.Open(Database::"LT RKR Extended");
        Assert.AreEqual(4, RecRef.KeyCount(), 'KeyCount() leaves the Removed keys out');
    end;

    [Test]
    procedure RemovedClusteredKey_ReadsClusteredYes()
    var
        KeyRow: Record "Key";
    begin
        KeyRow.SetRange(TableNo, Database::"LT RKR Clustered");
        KeyRow.SetRange("Key", 'F1');
        KeyRow.FindFirst();
        Assert.IsTrue(KeyRow.Clustered, 'Clustered of the Removed key');
        Assert.AreEqual(2, KeyRow."No.", 'No. of the Removed key');
    end;

    [Test]
    procedure DisabledKeyWithSumIndexFields_MaintainSIFTIndexIsNo()
    begin
        Assert.AreEqual(
            '[1;Id;1;0;;0;0]'
            + '[2;A;0;0;Amt;0;2]'
            + '[3;B;0;0;Amt;0;0]'
            + '[4;C;0;0;Amt;0;0]'
            + '[5;D;0;0;Amt;0;1]'
            + '[6;E;1;1;Amt;0;0]'
            + '[7;$systemId;1;0;;1;0]',
            Rows(Database::"LT RKR Sift"), 'rows of the Key table');
        // A temporary table has no row for a SystemId key.
        Assert.AreEqual(
            '[1;Id;1;0;;0;0]'
            + '[2;A;0;0;Amt;0;0]',
            Rows(Database::"LT RKR Sift Temporary"), 'rows of the Key table, temporary table');
    end;

    local procedure Order(TableNo: Integer): Text
    var
        KeyRow: Record "Key";
        Found: Text;
    begin
        KeyRow.SetRange(TableNo, TableNo);
        if KeyRow.FindSet() then
            repeat
                Found += StrSubstNo('[%1;%2;%3;%4]', KeyRow."No.", KeyRow."Key", Format(KeyRow.Clustered, 0, 2),
                    Format(KeyRow.Enabled, 0, 2));
            until KeyRow.Next() = 0;
        exit(Found);
    end;

    [Test]
    procedure TableWithoutKeys_ExtensionKeysFollowThePrimaryKey()
    var
        RecRef: RecordRef;
    begin
        Assert.AreEqual(
            '[1;Id;1;1][2;ELive;0;1][3;EGone;0;1][4;$systemId;0;1]',
            Order(Database::"LT RKR NK Live Gone"), 'rows: a live and then a Removed extension key');
        Assert.AreEqual(
            '[1;Id;1;1][2;EGone;0;1][3;$systemId;0;1]',
            Order(Database::"LT RKR NK Gone"), 'rows: only a Removed extension key');
        RecRef.Open(Database::"LT RKR NK Live Gone");
        Assert.AreEqual(3, RecRef.KeyCount(), 'KeyCount()');
        Assert.AreEqual('Id', RecRef.KeyIndex(1).FieldIndex(1).Name(), 'KeyIndex(1)');
        Assert.AreEqual('ELive', RecRef.KeyIndex(2).FieldIndex(1).Name(), 'KeyIndex(2)');
    end;

    [Test]
    procedure ExtensionsInTwoFiles_KeysComeInPathOrder()
    var
        RecRef: RecordRef;
    begin
        Assert.AreEqual(
            '[1;Id;1;1][2;QGone;0;1][3;QLive;0;1][4;PGone;0;1][5;PLive;0;1][6;$systemId;0;1]',
            Order(Database::"LT RKR Paths"), 'rows: aa.TableExt.al comes before Zz.TableExt.al');
        RecRef.Open(Database::"LT RKR Paths");
        Assert.AreEqual('QLive', RecRef.KeyIndex(2).FieldIndex(1).Name(), 'KeyIndex(2)');
    end;
}
