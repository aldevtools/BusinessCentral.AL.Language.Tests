// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-obsoletestate-property
// Scope: in-scope
// Fixtures used: own tables 74820, 74822, 74824 and table extensions 74820 to 74825 (folder
// KeyTableExtensionKeyOrder/RemovedOrder); test codeunit 74826.
// local object: the keys of the tables are what the tests measure.
// Probe (AL Runner issue 10802): the place of a Removed key among the keys of the extensions of one app, when the extension
//   that declares it has the higher object id and the file that comes first by path.
// BC versions: 27, 28, 29 by CI
codeunit 74826 "LT KEO Removed Order"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure LiveAndRemoved_KeyRowsComeInPathOrder()
    begin
        Assert.AreEqual('1=Id,No;2=B,Removed;3=A,No;4=$systemId,No;', KeyRows(Database::"LT KEO RO LiveRem"), 'Key rows');
    end;

    [Test]
    procedure LiveAndRemoved_KeyIndexHasNoRemovedKey()
    begin
        Assert.AreEqual('1=Id;2=A;3=$systemId;', RefKeys(Database::"LT KEO RO LiveRem"), 'KeyIndex');
    end;

    [Test]
    procedure TwoRemoved_KeyRowsComeInPathOrder()
    begin
        Assert.AreEqual('1=Id,No;2=B,Removed;3=A,Removed;4=$systemId,No;', KeyRows(Database::"LT KEO RO TwoRem"), 'Key rows');
    end;

    [Test]
    procedure TwoRemoved_KeyIndexHasNoRemovedKey()
    begin
        Assert.AreEqual('1=Id;2=$systemId;', RefKeys(Database::"LT KEO RO TwoRem"), 'KeyIndex');
    end;

    [Test]
    procedure DisabledAndRemoved_KeyRowsComeInPathOrder()
    begin
        Assert.AreEqual('1=Id,No;2=B,Removed;3=A,No;4=$systemId,No;', KeyRows(Database::"LT KEO RO DisRem"), 'Key rows');
    end;

    [Test]
    procedure DisabledAfterRemoved_CurrentKeyIndexNamesTheKeyRowNumber()
    var
        Ref: RecordRef;
    begin
        Assert.AreEqual('1=Id;2=A;3=$systemId;', RefKeys(Database::"LT KEO RO DisRem"), 'KeyIndex');
        Ref.Open(Database::"LT KEO RO DisRem");
        asserterror Ref.CurrentKeyIndex(2);
        Assert.ExpectedError('The LT KEO RO DisRem table does not have an active key at index 3.');
        Assert.ExpectedErrorCode('DB:KeyNotFound');
    end;

    local procedure KeyRows(TableNumber: Integer): Text
    var
        KeyRow: Record "Key";
        Found: Text;
    begin
        KeyRow.SetRange(TableNo, TableNumber);
        if KeyRow.FindSet() then
            repeat
                Found += StrSubstNo('%1=%2,%3;', KeyRow."No.", KeyRow."Key", KeyRow.ObsoleteState);
            until KeyRow.Next() = 0;
        exit(Found);
    end;

    local procedure RefKeys(TableNumber: Integer): Text
    var
        Ref: RecordRef;
        Found: Text;
        Index: Integer;
    begin
        Ref.Open(TableNumber);
        for Index := 1 to Ref.KeyCount() do
            Found += StrSubstNo('%1=%2;', Index, Ref.KeyIndex(Index).FieldIndex(1).Name());
        exit(Found);
    end;
}
