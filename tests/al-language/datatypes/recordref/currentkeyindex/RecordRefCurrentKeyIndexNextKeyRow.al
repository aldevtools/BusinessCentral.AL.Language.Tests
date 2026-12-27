// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-currentkeyindex-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-obsoletestate-property
// Scope: in-scope
// Fixtures used: own tables 76443-76458, table extensions 76440-76455 (the two-extension ones in the folder NextKeyRowOrder);
//   test codeunit 76625.
// local object: where the Removed keys are declared, and by which object, is what the tests measure.
// Probe (AL Runner issue 11191): which number RecordRef.CurrentKeyIndex() reads for a current declared key that has several
//   Removed keys before it. It reads the Key table "No." when the next Key table row is a Removed key or there is no next
//   row, and the position (the KeyIndex number) when the next row is a key that is not Removed (also a disabled one, or the
//   SystemId key). With two extensions of one app, the path order of their files decides which row is next.
// BC versions: 27, 28, 29 by CI
table 76456 "LT CKR Two Live"
{
    DataClassification = SystemMetadata;
    fields { field(1; I; Integer) { } field(2; C; Integer) { } field(4; F; Integer) { } field(6; R1; Integer) { } field(7; R2; Integer) { } }
    keys
    {
        key(PK; I) { }
        key(r1; R1) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(r2; R2) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(C; C) { }
        key(F; F) { }
    }
}

table 76457 "LT CKR Two Gone"
{
    DataClassification = SystemMetadata;
    fields { field(1; I; Integer) { } field(2; C; Integer) { } field(6; R1; Integer) { } field(7; R2; Integer) { } field(11; Q1; Integer) { } }
    keys
    {
        key(PK; I) { }
        key(r1; R1) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(r2; R2) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(C; C) { }
        key(q1; Q1) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
    }
}

table 76458 "LT CKR Two End"
{
    DataClassification = SystemMetadata;
    fields { field(1; I; Integer) { } field(2; C; Integer) { } field(6; R1; Integer) { } field(7; R2; Integer) { } }
    keys
    {
        key(PK; I) { }
        key(r1; R1) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(r2; R2) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(C; C) { }
    }
}

table 76443 "LT CKR Two Disabled"
{
    DataClassification = SystemMetadata;
    fields { field(1; I; Integer) { } field(2; C; Integer) { } field(4; F; Integer) { } field(6; R1; Integer) { } field(7; R2; Integer) { } }
    keys
    {
        key(PK; I) { }
        key(r1; R1) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(r2; R2) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(C; C) { }
        key(F; F) { Enabled = false; }
    }
}

table 76444 "LT CKR Five Gone"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; I; Integer) { }
        field(2; C; Integer) { }
        field(3; L; Integer) { }
        field(6; R1; Integer) { }
        field(7; R2; Integer) { }
        field(8; R3; Integer) { }
        field(9; R4; Integer) { }
        field(10; R5; Integer) { }
        field(11; Q1; Integer) { }
        field(12; Q2; Integer) { }
    }
    keys
    {
        key(PK; I) { }
        key(r1; R1) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(r2; R2) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(r3; R3) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(r4; R4) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(r5; R5) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(L; L) { }
        key(C; C) { }
        key(q1; Q1) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(q2; Q2) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
    }
}

table 76445 "LT CKR Temp Two End"
{
    TableType = Temporary;
    DataClassification = SystemMetadata;
    fields { field(1; I; Integer) { } field(2; C; Integer) { } field(6; R1; Integer) { } field(7; R2; Integer) { } }
    keys
    {
        key(PK; I) { }
        key(r1; R1) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(r2; R2) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(C; C) { }
    }
}

// the current key is declared by the extension, the Removed keys before it by the extension or by both
table 76446 "LT CKR Ext Gone" { DataClassification = SystemMetadata; fields { field(1; I; Integer) { } } keys { key(PK; I) { } } }

table 76447 "LT CKR Both Gone"
{
    DataClassification = SystemMetadata;
    fields { field(1; I; Integer) { } field(6; R1; Integer) { } field(7; R2; Integer) { } }
    keys
    {
        key(PK; I) { }
        key(r1; R1) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(r2; R2) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
    }
}

// the current key is the table's last one, the next row comes from the extension
table 76448 "LT CKR Then Ext Gone"
{
    DataClassification = SystemMetadata;
    fields { field(1; I; Integer) { } field(2; C; Integer) { } field(6; R1; Integer) { } field(7; R2; Integer) { } }
    keys
    {
        key(PK; I) { }
        key(r1; R1) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(r2; R2) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(C; C) { }
    }
}

table 76449 "LT CKR Then Ext Live"
{
    DataClassification = SystemMetadata;
    fields { field(1; I; Integer) { } field(2; C; Integer) { } field(6; R1; Integer) { } field(7; R2; Integer) { } }
    keys
    {
        key(PK; I) { }
        key(r1; R1) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(r2; R2) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(C; C) { }
    }
}

// two extensions; "GF" = the file of the extension with the Removed keys comes first by path, "LF" = the live one's
table 76450 "LT CKR One GF"
{
    DataClassification = SystemMetadata;
    fields { field(1; I; Integer) { } field(2; A; Integer) { } field(3; X; Integer) { } }
    keys { key(PK; I) { } key(X; X) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; } key(A; A) { } }
}

table 76451 "LT CKR One LF"
{
    DataClassification = SystemMetadata;
    fields { field(1; I; Integer) { } field(2; A; Integer) { } field(3; X; Integer) { } }
    keys { key(PK; I) { } key(X; X) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; } key(A; A) { } }
}

table 76452 "LT CKR Plain GF"
{
    DataClassification = SystemMetadata;
    fields { field(1; I; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; I) { } key(A; A) { } }
}

table 76453 "LT CKR Plain LF"
{
    DataClassification = SystemMetadata;
    fields { field(1; I; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; I) { } key(A; A) { } }
}

table 76454 "LT CKR Three GF"
{
    DataClassification = SystemMetadata;
    fields { field(1; I; Integer) { } field(2; A; Integer) { } field(3; X; Integer) { } }
    keys { key(PK; I) { } key(X; X) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; } key(A; A) { } }
}

table 76455 "LT CKR Three LF"
{
    DataClassification = SystemMetadata;
    fields { field(1; I; Integer) { } field(2; A; Integer) { } field(3; X; Integer) { } }
    keys { key(PK; I) { } key(X; X) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; } key(A; A) { } }
}

tableextension 76440 "LT CKR Ext Gone Ext" extends "LT CKR Ext Gone"
{
    fields { field(76440; XC; Integer) { } field(76441; E1; Integer) { } field(76442; E2; Integer) { } field(76443; Q1; Integer) { } }
    keys
    {
        key(e1; E1) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(e2; E2) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(XC; XC) { }
        key(q1; Q1) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76441 "LT CKR Both Gone Ext" extends "LT CKR Both Gone"
{
    fields { field(76440; XC; Integer) { } field(76442; E1; Integer) { } field(76443; Q1; Integer) { } }
    keys
    {
        key(e1; E1) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
        key(XC; XC) { }
        key(q1; Q1) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76442 "LT CKR Then Ext Gone Ext" extends "LT CKR Then Ext Gone"
{
    fields { field(76443; Q1; Integer) { } }
    keys { key(q1; Q1) { ObsoleteState = Removed; ObsoleteReason = 'removed'; ObsoleteTag = '1.0'; } }
}

tableextension 76443 "LT CKR Then Ext Live Ext" extends "LT CKR Then Ext Live"
{
    fields { field(76444; XF; Integer) { } }
    keys { key(XF; XF) { } }
}

codeunit 76625 "LT CKR Next Key Row"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    // Selects the key at Position and expects Number from CurrentKeyIndex(), on a stored and on a temporary RecordRef.
    local procedure Check(TableNo: Integer; Position: Integer; Number: Integer)
    var
        Stored: RecordRef;
        Temp: RecordRef;
    begin
        Stored.Open(TableNo);
        Stored.CurrentKeyIndex(Position);
        Assert.AreEqual(Number, Stored.CurrentKeyIndex(), 'RecordRef.Open');
        Temp.Open(TableNo, true);
        Temp.CurrentKeyIndex(Position);
        Assert.AreEqual(Number, Temp.CurrentKeyIndex(), 'temporary RecordRef');
    end;

    [Test]
    procedure TwoRemovedBeforeThenALiveKeyReadsThePosition()
    begin
        Check(Database::"LT CKR Two Live", 2, 2);
    end;

    [Test]
    procedure TwoRemovedBeforeThenARemovedKeyReadsTheKeyNo()
    begin
        Check(Database::"LT CKR Two Gone", 2, 4);
    end;

    [Test]
    procedure TwoRemovedBeforeThenOnlyTheSystemIdKeyReadsThePosition()
    begin
        Check(Database::"LT CKR Two End", 2, 2);
    end;

    [Test]
    procedure TwoRemovedBeforeThenADisabledKeyReadsThePosition()
    begin
        Check(Database::"LT CKR Two Disabled", 2, 2);
    end;

    [Test]
    procedure FiveRemovedAndALiveKeyBeforeThenRemovedKeysReadsTheKeyNo()
    begin
        Check(Database::"LT CKR Five Gone", 3, 8);
    end;

    [Test]
    procedure TemporaryTableLastKeyAfterTwoRemovedReadsTheKeyNo()
    begin
        Check(Database::"LT CKR Temp Two End", 2, 4);
    end;

    [Test]
    procedure ExtensionKeyAfterTwoRemovedOfTheExtensionReadsTheKeyNo()
    begin
        Check(Database::"LT CKR Ext Gone", 2, 4);
    end;

    [Test]
    procedure ExtensionKeyAfterRemovedOfTableAndExtensionReadsTheKeyNo()
    begin
        Check(Database::"LT CKR Both Gone", 2, 5);
    end;

    [Test]
    procedure TableKeyBeforeAnExtensionsRemovedKeyReadsTheKeyNo()
    begin
        Check(Database::"LT CKR Then Ext Gone", 2, 4);
    end;

    [Test]
    procedure TableKeyBeforeAnExtensionsLiveKeyReadsThePosition()
    begin
        Check(Database::"LT CKR Then Ext Live", 2, 2);
    end;

    [Test]
    procedure ExtensionOrderDecidesTheNumberOfTheLastTableKeyAfterARemovedKey()
    begin
        Check(Database::"LT CKR One GF", 2, 3);
        Check(Database::"LT CKR One LF", 2, 2);
    end;

    [Test]
    procedure ExtensionOrderDecidesTheNumberOfTheLiveExtensionKey()
    begin
        Check(Database::"LT CKR One GF", 3, 3);
        Check(Database::"LT CKR One LF", 3, 4);
    end;

    [Test]
    procedure ExtensionOrderKeepsTheNumberOfTheTableKeyWithNoRemovedKeyBefore()
    begin
        Check(Database::"LT CKR Plain GF", 2, 2);
        Check(Database::"LT CKR Plain LF", 2, 2);
    end;

    [Test]
    procedure ExtensionOrderDecidesTheNumberOfTheLastExtensionKey()
    begin
        Check(Database::"LT CKR Three GF", 4, 4);
        Check(Database::"LT CKR Three LF", 4, 5);
    end;
}
