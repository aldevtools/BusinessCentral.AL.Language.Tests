// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-movedto-property
// Scope: in-scope
// Fixtures used: "LT MVR Twin" (56936), live in cross-app fixture A and a Moved stub of the same id and name in cross-app fixture N,
//   which does not depend on A; fixture V runs the cells and sees only the stub
// Probe: al-runner corpus bump probe. Two apps that do not know each other: a Record bound to the Moved name still runs on the live table.
// local object: the Moved state of a table's declarations is under test.
// BC versions: 27, 28, 29 (values measured on BC 28.5)
using ALLanguage.MovedLiveSide;

codeunit 56905 "LT MVR Twin Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";

    [Test]
    procedure Twin_InsertPlain()
    begin
        Initialize();
        Assert.AreEqual('2', RunCell(56901, 'InsertPlain'), 'result of InsertPlain');
        Assert.AreEqual('(1 plain "" 7 0)(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure Twin_InsertTrigger()
    begin
        Initialize();
        Assert.AreEqual('Yes live insert,', RunCell(56901, 'InsertTrigger'), 'result of InsertTrigger');
        Assert.AreEqual('(2 trigger "live insert," 7 0)(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure Twin_InitNum()
    begin
        Initialize();
        Assert.AreEqual('7', RunCell(56901, 'InitNum'), 'result of InitNum');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure Twin_GetRow()
    begin
        Initialize();
        Assert.AreEqual('Yes seed', RunCell(56901, 'GetRow'), 'result of GetRow');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure Twin_CountRows()
    begin
        Initialize();
        Assert.AreEqual('1', RunCell(56901, 'CountRows'), 'result of CountRows');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure Twin_NameOf()
    begin
        Initialize();
        Assert.AreEqual('LT MVR Twin', RunCell(56901, 'NameOf'), 'result of NameOf');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure Twin_CaptionOf()
    begin
        Initialize();
        Assert.AreEqual('Live caption', RunCell(56901, 'CaptionOf'), 'result of CaptionOf');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure Twin_FieldCaptionOf()
    begin
        Initialize();
        Assert.AreEqual('live name Name 2', RunCell(56901, 'FieldCaptionOf'), 'result of FieldCaptionOf');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure Twin_ValidateChecked()
    begin
        Initialize();
        Assert.AreEqual('live validate,', RunCell(56901, 'ValidateChecked'), 'result of ValidateChecked');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure Twin_ModifyRow()
    begin
        Initialize();
        Assert.AreEqual('Yes', RunCell(56901, 'ModifyRow'), 'result of ModifyRow');
        Assert.AreEqual('(10 changed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure Twin_DeleteRow()
    begin
        Initialize();
        Assert.AreEqual('Yes Yes', RunCell(56901, 'DeleteRow'), 'result of DeleteRow');
        Assert.AreEqual('', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure Twin_FindRows()
    begin
        Initialize();
        Assert.AreEqual('10,', RunCell(56901, 'FindRows'), 'result of FindRows');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure Twin_GetTableOf()
    begin
        Initialize();
        Assert.AreEqual('56936 LT MVR Twin Live caption 5 seed', RunCell(56901, 'GetTableOf'), 'result of GetTableOf');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure Twin_SetTableOf()
    begin
        Initialize();
        Assert.AreEqual('seed', RunCell(56901, 'SetTableOf'), 'result of SetTableOf');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure Twin_RecordIdOf()
    begin
        Initialize();
        Assert.AreEqual('Live caption: 10', RunCell(56901, 'RecordIdOf'), 'result of RecordIdOf');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure Twin_AssignRow()
    begin
        Initialize();
        Assert.AreEqual('seed', RunCell(56901, 'AssignRow'), 'result of AssignRow');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    [Test]
    procedure Twin_TempInsert()
    begin
        Initialize();
        Assert.AreEqual('Yes live insert, 1', RunCell(56901, 'TempInsert'), 'result of TempInsert');
        Assert.AreEqual('(10 seed "" 70 0)', LiveRows(), 'rows of the live table');
    end;

    local procedure Initialize()
    var
        Row: Record "LT MVR Twin";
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
        Row: Record "LT MVR Twin";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                Result += StrSubstNo('(%1 %2 "%3" %4 %5)', Row.Id, Row.Name, Row.Stamp, Row.Num, Row.Checked);
            until Row.Next() = 0;
        exit(Result);
    end;
}
