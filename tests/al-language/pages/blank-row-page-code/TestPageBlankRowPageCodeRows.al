// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-first-method
// Scope: in-scope
// Fixtures used: Assert (60021); own objects: table 52610, codeunit 52611 (log), pages 52612 and 52613 (BlankRowPageCodeObjects.al), test codeunit 52615
// local object: the pages' own triggers, field OnValidate and action are under test; the log must be a SingleInstance codeunit of its own
// Probe: al-runner issue 11168, row counts and Rec positions; measured on BC 28.5 with a standalone app; the corpus CI matrix (27.5, 28.5, 29.0) confirms every literal.
// Existing cases compared (corpus standing rule 4): BlankRowPageCode.al asserts 1, 3 and 4 rows with Rec on the first row.
// Facts: the same Worksheets and the same two routes as BlankRowPageCode.al: (V) OnValidate of a page variable field, (F) an action with CurrPage.Update(false).
//   The page code inserts 5, 6, 30 or 250 rows and leaves Rec on the first row, or 3, 6 or 30 rows and leaves Rec on the last row or on no row.
// Result: First answers Yes and the page shows row 1 in every cell; Next then reaches every other row.
//   Log: G<Id> = OnAfterGetRecord, C<Id> = OnAfterGetCurrRecord, N<Id> = OnNewRecord; "|" separates open, page code and First.
//   V, Rec on the first row: with 5 rows row 1 is read and made current twice, then every other row is read twice and made current once.
//   V, Rec on the first row or on no row, 6 rows and more: the first 20 rows at most are read, then G1 G1 C1. With 3 rows: as the 5 row case, after one more G1.
//   F: one read of Rec's row first, at every row count (not with a temporary source and Rec on no row).
//   Rec on the last row (not V with 3 rows): the rows are read from Rec upwards, at most 20 above it; First reads the rows that are left.
codeunit 52615 "BLP Row Count Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "BLP Log";

    [Test]
    procedure WsTemp_Validate_5Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 5 rows into Rec, leaves Rec on the first row: First answers Yes, the page shows row 1, Next reaches 4 more rows, and the triggers run as asserted.
    begin
        RunTemp(true, 5, 0, 'G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 G4 G4 C4 G5 G5 C5', '');
    end;

    [Test]
    procedure WsTemp_Validate_6Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 6 rows into Rec, leaves Rec on the first row: First answers Yes, the page shows row 1, Next reaches 5 more rows, and the triggers run as asserted.
    begin
        RunTemp(true, 6, 0, Reads(1, 6) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsTemp_Validate_30Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 30 rows into Rec, leaves Rec on the first row: First answers Yes, the page shows row 1, Next reaches 29 more rows, and the triggers run as asserted.
    begin
        RunTemp(true, 30, 0, Reads(1, 20) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsTemp_Validate_250Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 250 rows into Rec, leaves Rec on the first row: First answers Yes, the page shows row 1, Next reaches 249 more rows, and the triggers run as asserted.
    begin
        RunTemp(true, 250, 0, Reads(1, 20) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsTemp_Validate_3Rows_RecLast_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 3 rows into Rec, leaves Rec on the last row: First answers Yes, the page shows row 1, Next reaches 2 more rows, and the triggers run as asserted.
    begin
        RunTemp(true, 3, -1, 'G1 G1 C1 G1 C1 G2 G2 C2 G3 G3 C3', '');
    end;

    [Test]
    procedure WsTemp_Validate_6Rows_RecLast_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 6 rows into Rec, leaves Rec on the last row: First answers Yes, the page shows row 1, Next reaches 5 more rows, and the triggers run as asserted.
    begin
        RunTemp(true, 6, -1, Reads(6, 1) + ' G6 G6 C6', 'G1 G1 C1');
    end;

    [Test]
    procedure WsTemp_Validate_30Rows_RecLast_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 30 rows into Rec, leaves Rec on the last row: First answers Yes, the page shows row 1, Next reaches 29 more rows, and the triggers run as asserted.
    begin
        RunTemp(true, 30, -1, Reads(30, 10) + ' G30 G30 C30', Reads(10, 1) + ' G1 C1');
    end;

    [Test]
    procedure WsTemp_Validate_3Rows_RecNoRow_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 3 rows into Rec, leaves Rec on no row (Id 0): First answers Yes, the page shows row 1, Next reaches 2 more rows, and the triggers run as asserted.
    begin
        RunTemp(true, 3, -2, 'G1 G1 C1 G1 C1 G2 G2 C2 G3 G3 C3', '');
    end;

    [Test]
    procedure WsTemp_Validate_6Rows_RecNoRow_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 6 rows into Rec, leaves Rec on no row (Id 0): First answers Yes, the page shows row 1, Next reaches 5 more rows, and the triggers run as asserted.
    begin
        RunTemp(true, 6, -2, Reads(1, 6) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsTemp_Validate_30Rows_RecNoRow_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 30 rows into Rec, leaves Rec on no row (Id 0): First answers Yes, the page shows row 1, Next reaches 29 more rows, and the triggers run as asserted.
    begin
        RunTemp(true, 30, -2, Reads(1, 20) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsTemp_FindAction_5Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 5 rows into Rec, leaves Rec on the first row and calls CurrPage.Update(false): First answers Yes, the page shows row 1, Next reaches 4 more rows, and the triggers run as asserted.
    begin
        RunTemp(false, 5, 0, 'G1 ' + Reads(1, 5) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsTemp_FindAction_6Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 6 rows into Rec, leaves Rec on the first row and calls CurrPage.Update(false): First answers Yes, the page shows row 1, Next reaches 5 more rows, and the triggers run as asserted.
    begin
        RunTemp(false, 6, 0, 'G1 ' + Reads(1, 6) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsTemp_FindAction_30Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 30 rows into Rec, leaves Rec on the first row and calls CurrPage.Update(false): First answers Yes, the page shows row 1, Next reaches 29 more rows, and the triggers run as asserted.
    begin
        RunTemp(false, 30, 0, 'G1 ' + Reads(1, 20) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsTemp_FindAction_250Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 250 rows into Rec, leaves Rec on the first row and calls CurrPage.Update(false): First answers Yes, the page shows row 1, Next reaches 249 more rows, and the triggers run as asserted.
    begin
        RunTemp(false, 250, 0, 'G1 ' + Reads(1, 20) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsTemp_FindAction_3Rows_RecLast_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 3 rows into Rec, leaves Rec on the last row and calls CurrPage.Update(false): First answers Yes, the page shows row 1, Next reaches 2 more rows, and the triggers run as asserted.
    begin
        RunTemp(false, 3, -1, 'G3 ' + Reads(3, 1) + ' G3 G3 C3', 'G1 G1 C1');
    end;

    [Test]
    procedure WsTemp_FindAction_6Rows_RecLast_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 6 rows into Rec, leaves Rec on the last row and calls CurrPage.Update(false): First answers Yes, the page shows row 1, Next reaches 5 more rows, and the triggers run as asserted.
    begin
        RunTemp(false, 6, -1, 'G6 ' + Reads(6, 1) + ' G6 G6 C6', 'G1 G1 C1');
    end;

    [Test]
    procedure WsTemp_FindAction_30Rows_RecLast_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 30 rows into Rec, leaves Rec on the last row and calls CurrPage.Update(false): First answers Yes, the page shows row 1, Next reaches 29 more rows, and the triggers run as asserted.
    begin
        RunTemp(false, 30, -1, 'G30 ' + Reads(30, 10) + ' G30 G30 C30', Reads(10, 1) + ' G1 C1');
    end;

    [Test]
    procedure WsTemp_FindAction_3Rows_RecNoRow_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 3 rows into Rec, leaves Rec on no row (Id 0) and calls CurrPage.Update(false): First answers Yes, the page shows row 1, Next reaches 2 more rows, and the triggers run as asserted.
    begin
        RunTemp(false, 3, -2, Reads(1, 3) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsTemp_FindAction_6Rows_RecNoRow_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 6 rows into Rec, leaves Rec on no row (Id 0) and calls CurrPage.Update(false): First answers Yes, the page shows row 1, Next reaches 5 more rows, and the triggers run as asserted.
    begin
        RunTemp(false, 6, -2, Reads(1, 6) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsTemp_FindAction_30Rows_RecNoRow_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 30 rows into Rec, leaves Rec on no row (Id 0) and calls CurrPage.Update(false): First answers Yes, the page shows row 1, Next reaches 29 more rows, and the triggers run as asserted.
    begin
        RunTemp(false, 30, -2, Reads(1, 20) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsDb_Validate_5Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 5 rows into Rec, leaves Rec on the first row: First answers Yes, the page shows row 1, Next reaches 4 more rows, and the triggers run as asserted.
    begin
        RunDb(true, 5, 0, 'G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 G4 G4 C4 G5 G5 C5', '');
    end;

    [Test]
    procedure WsDb_Validate_6Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 6 rows into Rec, leaves Rec on the first row: First answers Yes, the page shows row 1, Next reaches 5 more rows, and the triggers run as asserted.
    begin
        RunDb(true, 6, 0, Reads(1, 6) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsDb_Validate_30Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 30 rows into Rec, leaves Rec on the first row: First answers Yes, the page shows row 1, Next reaches 29 more rows, and the triggers run as asserted.
    begin
        RunDb(true, 30, 0, Reads(1, 20) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsDb_Validate_250Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 250 rows into Rec, leaves Rec on the first row: First answers Yes, the page shows row 1, Next reaches 249 more rows, and the triggers run as asserted.
    begin
        RunDb(true, 250, 0, Reads(1, 20) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsDb_Validate_3Rows_RecLast_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 3 rows into Rec, leaves Rec on the last row: First answers Yes, the page shows row 1, Next reaches 2 more rows, and the triggers run as asserted.
    begin
        RunDb(true, 3, -1, 'G1 G1 C1 G1 C1 G2 G2 C2 G3 G3 C3', '');
    end;

    [Test]
    procedure WsDb_Validate_6Rows_RecLast_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 6 rows into Rec, leaves Rec on the last row: First answers Yes, the page shows row 1, Next reaches 5 more rows, and the triggers run as asserted.
    begin
        RunDb(true, 6, -1, Reads(6, 1) + ' G6 G6 C6', 'G1 G1 C1');
    end;

    [Test]
    procedure WsDb_Validate_30Rows_RecLast_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 30 rows into Rec, leaves Rec on the last row: First answers Yes, the page shows row 1, Next reaches 29 more rows, and the triggers run as asserted.
    begin
        RunDb(true, 30, -1, Reads(30, 10) + ' G30 G30 C30', Reads(10, 1) + ' G1 C1');
    end;

    [Test]
    procedure WsDb_Validate_3Rows_RecNoRow_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 3 rows into Rec, leaves Rec on no row (Id 0): First answers Yes, the page shows row 1, Next reaches 2 more rows, and the triggers run as asserted.
    begin
        RunDb(true, 3, -2, 'G1 G1 C1 G1 C1 G2 G2 C2 G3 G3 C3', '');
    end;

    [Test]
    procedure WsDb_Validate_6Rows_RecNoRow_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 6 rows into Rec, leaves Rec on no row (Id 0): First answers Yes, the page shows row 1, Next reaches 5 more rows, and the triggers run as asserted.
    begin
        RunDb(true, 6, -2, Reads(1, 6) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsDb_Validate_30Rows_RecNoRow_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 30 rows into Rec, leaves Rec on no row (Id 0): First answers Yes, the page shows row 1, Next reaches 29 more rows, and the triggers run as asserted.
    begin
        RunDb(true, 30, -2, Reads(1, 20) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsDb_FindAction_5Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 5 rows into Rec, leaves Rec on the first row and calls CurrPage.Update(false): First answers Yes, the page shows row 1, Next reaches 4 more rows, and the triggers run as asserted.
    begin
        RunDb(false, 5, 0, 'G1 ' + Reads(1, 5) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsDb_FindAction_6Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 6 rows into Rec, leaves Rec on the first row and calls CurrPage.Update(false): First answers Yes, the page shows row 1, Next reaches 5 more rows, and the triggers run as asserted.
    begin
        RunDb(false, 6, 0, 'G1 ' + Reads(1, 6) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsDb_FindAction_30Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 30 rows into Rec, leaves Rec on the first row and calls CurrPage.Update(false): First answers Yes, the page shows row 1, Next reaches 29 more rows, and the triggers run as asserted.
    begin
        RunDb(false, 30, 0, 'G1 ' + Reads(1, 20) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsDb_FindAction_250Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 250 rows into Rec, leaves Rec on the first row and calls CurrPage.Update(false): First answers Yes, the page shows row 1, Next reaches 249 more rows, and the triggers run as asserted.
    begin
        RunDb(false, 250, 0, 'G1 ' + Reads(1, 20) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsDb_FindAction_3Rows_RecLast_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 3 rows into Rec, leaves Rec on the last row and calls CurrPage.Update(false): First answers Yes, the page shows row 1, Next reaches 2 more rows, and the triggers run as asserted.
    begin
        RunDb(false, 3, -1, 'G3 ' + Reads(3, 1) + ' G3 G3 C3', 'G1 G1 C1');
    end;

    [Test]
    procedure WsDb_FindAction_6Rows_RecLast_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 6 rows into Rec, leaves Rec on the last row and calls CurrPage.Update(false): First answers Yes, the page shows row 1, Next reaches 5 more rows, and the triggers run as asserted.
    begin
        RunDb(false, 6, -1, 'G6 ' + Reads(6, 1) + ' G6 G6 C6', 'G1 G1 C1');
    end;

    [Test]
    procedure WsDb_FindAction_30Rows_RecLast_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 30 rows into Rec, leaves Rec on the last row and calls CurrPage.Update(false): First answers Yes, the page shows row 1, Next reaches 29 more rows, and the triggers run as asserted.
    begin
        RunDb(false, 30, -1, 'G30 ' + Reads(30, 10) + ' G30 G30 C30', Reads(10, 1) + ' G1 C1');
    end;

    [Test]
    procedure WsDb_FindAction_3Rows_RecNoRow_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 3 rows into Rec, leaves Rec on no row (Id 0) and calls CurrPage.Update(false): First answers Yes, the page shows row 1, Next reaches 2 more rows, and the triggers run as asserted.
    begin
        RunDb(false, 3, -2, 'G1 ' + Reads(1, 3) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsDb_FindAction_6Rows_RecNoRow_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 6 rows into Rec, leaves Rec on no row (Id 0) and calls CurrPage.Update(false): First answers Yes, the page shows row 1, Next reaches 5 more rows, and the triggers run as asserted.
    begin
        RunDb(false, 6, -2, 'G1 ' + Reads(1, 6) + ' G1 G1 C1', '');
    end;

    [Test]
    procedure WsDb_FindAction_30Rows_RecNoRow_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 30 rows into Rec, leaves Rec on no row (Id 0) and calls CurrPage.Update(false): First answers Yes, the page shows row 1, Next reaches 29 more rows, and the triggers run as asserted.
    begin
        RunDb(false, 30, -2, 'G1 ' + Reads(1, 20) + ' G1 G1 C1', '');
    end;

    local procedure RunTemp(Validate: Boolean; Rows: Integer; Stand: Integer; CodeReads: Text; FirstReads: Text)
    var
        P: TestPage "BLP Ws Temp";
    begin
        Initialize(Rows, Stand);
        P.OpenEdit();
        Log.Add('|');
        if Validate then
            P.Hdr.SetValue('x')
        else
            P.Find.Invoke();
        Log.Add('|');
        Assert.IsTrue(P.First(), 'First');
        Assert.AreEqual('1', P.Id.Value(), 'Id');
        Assert.AreEqual('r1', P.Name.Value(), 'Name');
        Assert.AreEqual(Expected(CodeReads, FirstReads), Log.Get(), 'log');
        Assert.AreEqual(Rows - 1, CountNextTemp(P), 'rows reached by Next');
        Assert.AreEqual(Format(Rows), P.Id.Value(), 'last Id');
    end;

    local procedure CountNextTemp(var P: TestPage "BLP Ws Temp") Moved: Integer
    begin
        while P.Next() do
            Moved += 1;
    end;

    local procedure RunDb(Validate: Boolean; Rows: Integer; Stand: Integer; CodeReads: Text; FirstReads: Text)
    var
        P: TestPage "BLP Ws Db";
    begin
        Initialize(Rows, Stand);
        P.OpenEdit();
        Log.Add('|');
        if Validate then
            P.Hdr.SetValue('x')
        else
            P.Find.Invoke();
        Log.Add('|');
        Assert.IsTrue(P.First(), 'First');
        Assert.AreEqual('1', P.Id.Value(), 'Id');
        Assert.AreEqual('r1', P.Name.Value(), 'Name');
        Assert.AreEqual(Expected(CodeReads, FirstReads), Log.Get(), 'log');
        Assert.AreEqual(Rows - 1, CountNextDb(P), 'rows reached by Next');
        Assert.AreEqual(Format(Rows), P.Id.Value(), 'last Id');
    end;

    local procedure CountNextDb(var P: TestPage "BLP Ws Db") Moved: Integer
    begin
        while P.Next() do
            Moved += 1;
    end;

    local procedure Expected(CodeReads: Text; FirstReads: Text): Text
    begin
        if FirstReads = '' then
            exit('N0 C0 | ' + CodeReads + ' |');
        exit('N0 C0 | ' + CodeReads + ' | ' + FirstReads);
    end;

    // "G<From> .. G<To>", one entry per row, counting up or down.
    local procedure Reads(From: Integer; "To": Integer) Trail: Text
    var
        I: Integer;
        Step: Integer;
    begin
        Step := 1;
        if "To" < From then
            Step := -1;
        I := From;
        Trail := 'G' + Format(I);
        while I <> "To" do begin
            I += Step;
            Trail += ' G' + Format(I);
        end;
    end;

    local procedure Initialize(Rows: Integer; Stand: Integer)
    var
        R: Record "BLP Row";
    begin
        R.DeleteAll();
        Log.StartAt(Rows, Stand);
    end;
}
