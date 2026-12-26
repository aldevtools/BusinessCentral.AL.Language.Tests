// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-movedto-property
// Scope: in-scope
// Fixtures used: "LT MVR XA Ns Row" (56934), live in cross-app fixture A and a Moved stub in cross-app fixture B; fixtures B and V
// Probe: al-runner corpus bump probe. A Record bound to a Moved table's name runs on the live table: rows, triggers, InitValue and captions are the
//   live table's. StubOnly_* cells run in fixture V, which sees only the stub's app; StubAndLive_* run in fixture B.
// local object: the Moved state of a table's declarations is under test.
// BC versions: 27, 28, 29 (values measured on BC 28.5)
using ALLanguage.MovedRun;

codeunit 56904 "LT MVR Cell Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";

    [Test]
    procedure StubOnly_InsertPlain()
    begin
        Initialize();
        Assert.AreEqual('2', RunCell(56900, 'InsertPlain'), 'result of InsertPlain');
        Assert.AreEqual('(1 plain "" 7 0)(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubOnly_InsertTrigger()
    begin
        Initialize();
        Assert.AreEqual('Yes live insert,', RunCell(56900, 'InsertTrigger'), 'result of InsertTrigger');
        Assert.AreEqual('(2 trigger "live insert," 7 0)(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubOnly_InitNum()
    begin
        Initialize();
        Assert.AreEqual('7', RunCell(56900, 'InitNum'), 'result of InitNum');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubOnly_GetRow()
    begin
        Initialize();
        Assert.AreEqual('Yes seed', RunCell(56900, 'GetRow'), 'result of GetRow');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubOnly_CountRows()
    begin
        Initialize();
        Assert.AreEqual('1', RunCell(56900, 'CountRows'), 'result of CountRows');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubOnly_NameOf()
    begin
        Initialize();
        Assert.AreEqual('LT MVR XA Ns Row', RunCell(56900, 'NameOf'), 'result of NameOf');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubOnly_CaptionOf()
    begin
        Initialize();
        Assert.AreEqual('Live caption', RunCell(56900, 'CaptionOf'), 'result of CaptionOf');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubOnly_FieldCaptionOf()
    begin
        Initialize();
        Assert.AreEqual('live name Name 2', RunCell(56900, 'FieldCaptionOf'), 'result of FieldCaptionOf');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubOnly_ValidateChecked()
    begin
        Initialize();
        Assert.AreEqual('live validate,', RunCell(56900, 'ValidateChecked'), 'result of ValidateChecked');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubOnly_ModifyRow()
    begin
        Initialize();
        Assert.AreEqual('Yes', RunCell(56900, 'ModifyRow'), 'result of ModifyRow');
        Assert.AreEqual('(10 changed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubOnly_DeleteRow()
    begin
        Initialize();
        Assert.AreEqual('Yes Yes', RunCell(56900, 'DeleteRow'), 'result of DeleteRow');
        Assert.AreEqual('', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubOnly_FindRows()
    begin
        Initialize();
        Assert.AreEqual('10,', RunCell(56900, 'FindRows'), 'result of FindRows');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubOnly_GetTableOf()
    begin
        Initialize();
        Assert.AreEqual('56934 LT MVR XA Ns Row Live caption 5 seed', RunCell(56900, 'GetTableOf'), 'result of GetTableOf');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubOnly_SetTableOf()
    begin
        Initialize();
        Assert.AreEqual('seed', RunCell(56900, 'SetTableOf'), 'result of SetTableOf');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubOnly_RecordIdOf()
    begin
        Initialize();
        Assert.AreEqual('Live caption: 10', RunCell(56900, 'RecordIdOf'), 'result of RecordIdOf');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubOnly_AssignRow()
    begin
        Initialize();
        Assert.AreEqual('seed', RunCell(56900, 'AssignRow'), 'result of AssignRow');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubOnly_TempInsert()
    begin
        Initialize();
        Assert.AreEqual('Yes live insert, 1', RunCell(56900, 'TempInsert'), 'result of TempInsert');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubAndLive_InsertPlain()
    begin
        Initialize();
        Assert.AreEqual('2', RunCell(56903, 'InsertPlain'), 'result of InsertPlain');
        Assert.AreEqual('(1 plain "" 7 0)(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubAndLive_InsertTrigger()
    begin
        Initialize();
        Assert.AreEqual('Yes live insert,', RunCell(56903, 'InsertTrigger'), 'result of InsertTrigger');
        Assert.AreEqual('(2 trigger "live insert," 7 0)(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubAndLive_InitNum()
    begin
        Initialize();
        Assert.AreEqual('7', RunCell(56903, 'InitNum'), 'result of InitNum');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubAndLive_GetRow()
    begin
        Initialize();
        Assert.AreEqual('Yes seed', RunCell(56903, 'GetRow'), 'result of GetRow');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubAndLive_CountRows()
    begin
        Initialize();
        Assert.AreEqual('1', RunCell(56903, 'CountRows'), 'result of CountRows');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubAndLive_NameOf()
    begin
        Initialize();
        Assert.AreEqual('LT MVR XA Ns Row', RunCell(56903, 'NameOf'), 'result of NameOf');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubAndLive_CaptionOf()
    begin
        Initialize();
        Assert.AreEqual('Live caption', RunCell(56903, 'CaptionOf'), 'result of CaptionOf');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubAndLive_FieldCaptionOf()
    begin
        Initialize();
        Assert.AreEqual('live name Name 2', RunCell(56903, 'FieldCaptionOf'), 'result of FieldCaptionOf');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubAndLive_ValidateChecked()
    begin
        Initialize();
        Assert.AreEqual('live validate,', RunCell(56903, 'ValidateChecked'), 'result of ValidateChecked');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubAndLive_ModifyRow()
    begin
        Initialize();
        Assert.AreEqual('Yes', RunCell(56903, 'ModifyRow'), 'result of ModifyRow');
        Assert.AreEqual('(10 changed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubAndLive_DeleteRow()
    begin
        Initialize();
        Assert.AreEqual('Yes Yes', RunCell(56903, 'DeleteRow'), 'result of DeleteRow');
        Assert.AreEqual('', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubAndLive_FindRows()
    begin
        Initialize();
        Assert.AreEqual('10,', RunCell(56903, 'FindRows'), 'result of FindRows');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubAndLive_GetTableOf()
    begin
        Initialize();
        Assert.AreEqual('56934 LT MVR XA Ns Row Live caption 5 seed', RunCell(56903, 'GetTableOf'), 'result of GetTableOf');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubAndLive_SetTableOf()
    begin
        Initialize();
        Assert.AreEqual('seed', RunCell(56903, 'SetTableOf'), 'result of SetTableOf');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubAndLive_RecordIdOf()
    begin
        Initialize();
        Assert.AreEqual('Live caption: 10', RunCell(56903, 'RecordIdOf'), 'result of RecordIdOf');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubAndLive_AssignRow()
    begin
        Initialize();
        Assert.AreEqual('seed', RunCell(56903, 'AssignRow'), 'result of AssignRow');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubAndLive_TempInsert()
    begin
        Initialize();
        Assert.AreEqual('Yes live insert, 1', RunCell(56903, 'TempInsert'), 'result of TempInsert');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure StubAndLive_DatabaseNumbers()
    begin
        Initialize();
        Assert.AreEqual('56933 56934 56935', RunCell(56903, 'Number'), 'Database:: in fixture B');
    end;

    [Test]
    procedure TestApp_NameAndCaptions_AreTheLiveTables()
    var
        Row: Record "LT MVR XA Ns Row";
    begin
        Assert.AreEqual(56934, Database::"LT MVR XA Ns Row", 'number');
        Assert.AreEqual('LT MVR XA Ns Row', Row.TableName(), 'name');
        Assert.AreEqual('Live caption', Row.TableCaption(), 'caption');
        Assert.AreEqual('live name', Row.FieldCaption(Name), 'field caption');
    end;

    local procedure Initialize()
    var
        Row: Record "LT MVR XA Ns Row";
    begin
        Row.DeleteAll();
        Row.Id := 10;
        Row.Name := 'seed';
        Row.Num := 70;
        Row.Insert();
    end;

    local procedure RunCell(CodeunitId: Integer; Cell: Text[30]): Text
    var
        TempExchange: Record "LT MVR XB Exchange" temporary;
    begin
        TempExchange.Cell := Cell;
        Codeunit.Run(CodeunitId, TempExchange);
        exit(TempExchange.Result);
    end;

    local procedure LiveRows(): Text
    var
        Row: Record "LT MVR XA Ns Row";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                Result += StrSubstNo('(%1 %2 "%3" %4 %5)', Row.Id, Row.Name, Row.Stamp, Row.Num, Row.Checked);
            until Row.Next() = 0;
        exit(Result);
    end;
}
