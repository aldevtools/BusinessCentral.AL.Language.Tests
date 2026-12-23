// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-first-method
// Scope: in-scope
// Fixtures used: Assert (60021); own objects: table 52610, codeunit 52611 (log), pages 52612 and 52613, test codeunit 52614
// local object: the pages' own triggers, field OnValidate and action are under test; the log must be a SingleInstance codeunit of its own
// Probe: al-runner issue 11168; measured on BC 28.5 with a standalone app (action and field; row counts and Rec positions); the corpus CI matrix (27.5, 28.5, 29.0) confirms every literal.
// Existing cases compared (corpus standing rule 4): pages/newrecord-blank-row/tests/TestBlankRow*.al and pages/newrecord-blank-row-shapes/ assert the landing on the blank record
//   and First on it while the view stays empty or the test inserts a row; pages/actions/ActionFilterEmptyView.al asserts the row after an action leaves no row.
//   None asserts First after page code filled the view of a page that shows its blank record.
// Cells: 1, 3 and 4 rows with Rec on the first row (WsTemp_*, WsDb_* up to TestInserts); then 5, 6, 30 and 250 rows with Rec on the first row,
//   and 3, 6 and 30 rows with Rec on the last row (RecLast) or on no row (RecNoRow), where Next is also asserted to reach every row.
// Facts: a Worksheet with InsertAllowed = false (temporary source, and a database table) opens with TestPage.OpenEdit over an empty view and shows its
//   blank record. Then one of: (V) the test sets a page variable field whose OnValidate inserts the rows into Rec and calls Rec.FindFirst();
//   (F) the test invokes an action that calls Rec.Reset(), Rec.DeleteAll(), inserts the rows, Rec.FindFirst() and CurrPage.Update(false);
//   (T) the test itself inserts the rows through a record variable. Then First().
// Result: after V and F, First answers Yes and the page shows row 1. After T, First answers No and the page still shows no row.
//   Log of V: G<Id> = OnAfterGetRecord, C<Id> = OnAfterGetCurrRecord, N<Id> = OnNewRecord; the client reads Rec's row, then every row of the view.
codeunit 52614 "BLP Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "BLP Log";

    [Test]
    procedure WsTemp_Validate_1Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 1 row(s) into Rec and calls Rec.FindFirst(): the client reads Rec's row and every row of the view, First answers Yes and reads nothing more, the page shows row 1.
    var
        P: TestPage "BLP Ws Temp";
    begin
        Initialize(1);
        P.OpenEdit();
        Log.Add('|');
        P.Hdr.SetValue('x');
        Log.Add('|');
        Assert.IsTrue(P.First(), 'First');
        Assert.AreEqual('1', P.Id.Value(), 'Id');
        Assert.AreEqual('r1', P.Name.Value(), 'Name');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 |', Log.Get(), 'log');
    end;

    [Test]
    procedure WsTemp_FindAction_1Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 1 row(s) into Rec, Rec.FindFirst() and CurrPage.Update(false): First answers Yes and the page shows row 1.
    var
        P: TestPage "BLP Ws Temp";
    begin
        Initialize(1);
        P.OpenEdit();
        P.Find.Invoke();
        Assert.IsTrue(P.First(), 'First');
        Assert.AreEqual('1', P.Id.Value(), 'Id');
        Assert.AreEqual('r1', P.Name.Value(), 'Name');
    end;

    [Test]
    procedure WsTemp_Validate_3Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 3 row(s) into Rec and calls Rec.FindFirst(): the client reads Rec's row and every row of the view, First answers Yes and reads nothing more, the page shows row 1.
    var
        P: TestPage "BLP Ws Temp";
    begin
        Initialize(3);
        P.OpenEdit();
        Log.Add('|');
        P.Hdr.SetValue('x');
        Log.Add('|');
        Assert.IsTrue(P.First(), 'First');
        Assert.AreEqual('1', P.Id.Value(), 'Id');
        Assert.AreEqual('r1', P.Name.Value(), 'Name');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 |', Log.Get(), 'log');
    end;

    [Test]
    procedure WsTemp_FindAction_3Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 3 row(s) into Rec, Rec.FindFirst() and CurrPage.Update(false): First answers Yes and the page shows row 1.
    var
        P: TestPage "BLP Ws Temp";
    begin
        Initialize(3);
        P.OpenEdit();
        P.Find.Invoke();
        Assert.IsTrue(P.First(), 'First');
        Assert.AreEqual('1', P.Id.Value(), 'Id');
        Assert.AreEqual('r1', P.Name.Value(), 'Name');
    end;

    [Test]
    procedure WsTemp_Validate_4Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 4 row(s) into Rec and calls Rec.FindFirst(): the client reads Rec's row and every row of the view, First answers Yes and reads nothing more, the page shows row 1.
    var
        P: TestPage "BLP Ws Temp";
    begin
        Initialize(4);
        P.OpenEdit();
        Log.Add('|');
        P.Hdr.SetValue('x');
        Log.Add('|');
        Assert.IsTrue(P.First(), 'First');
        Assert.AreEqual('1', P.Id.Value(), 'Id');
        Assert.AreEqual('r1', P.Name.Value(), 'Name');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 G4 G4 C4 |', Log.Get(), 'log');
    end;

    [Test]
    procedure WsTemp_FindAction_4Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a temporary source, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 4 row(s) into Rec, Rec.FindFirst() and CurrPage.Update(false): First answers Yes and the page shows row 1.
    var
        P: TestPage "BLP Ws Temp";
    begin
        Initialize(4);
        P.OpenEdit();
        P.Find.Invoke();
        Assert.IsTrue(P.First(), 'First');
        Assert.AreEqual('1', P.Id.Value(), 'Id');
        Assert.AreEqual('r1', P.Name.Value(), 'Name');
    end;

    [Test]
    procedure WsDb_Validate_1Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 1 row(s) into Rec and calls Rec.FindFirst(): the client reads Rec's row and every row of the view, First answers Yes and reads nothing more, the page shows row 1.
    var
        P: TestPage "BLP Ws Db";
    begin
        Initialize(1);
        P.OpenEdit();
        Log.Add('|');
        P.Hdr.SetValue('x');
        Log.Add('|');
        Assert.IsTrue(P.First(), 'First');
        Assert.AreEqual('1', P.Id.Value(), 'Id');
        Assert.AreEqual('r1', P.Name.Value(), 'Name');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 |', Log.Get(), 'log');
    end;

    [Test]
    procedure WsDb_FindAction_1Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 1 row(s) into Rec, Rec.FindFirst() and CurrPage.Update(false): First answers Yes and the page shows row 1.
    var
        P: TestPage "BLP Ws Db";
    begin
        Initialize(1);
        P.OpenEdit();
        P.Find.Invoke();
        Assert.IsTrue(P.First(), 'First');
        Assert.AreEqual('1', P.Id.Value(), 'Id');
        Assert.AreEqual('r1', P.Name.Value(), 'Name');
    end;

    [Test]
    procedure WsDb_Validate_3Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 3 row(s) into Rec and calls Rec.FindFirst(): the client reads Rec's row and every row of the view, First answers Yes and reads nothing more, the page shows row 1.
    var
        P: TestPage "BLP Ws Db";
    begin
        Initialize(3);
        P.OpenEdit();
        Log.Add('|');
        P.Hdr.SetValue('x');
        Log.Add('|');
        Assert.IsTrue(P.First(), 'First');
        Assert.AreEqual('1', P.Id.Value(), 'Id');
        Assert.AreEqual('r1', P.Name.Value(), 'Name');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 |', Log.Get(), 'log');
    end;

    [Test]
    procedure WsDb_FindAction_3Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 3 row(s) into Rec, Rec.FindFirst() and CurrPage.Update(false): First answers Yes and the page shows row 1.
    var
        P: TestPage "BLP Ws Db";
    begin
        Initialize(3);
        P.OpenEdit();
        P.Find.Invoke();
        Assert.IsTrue(P.First(), 'First');
        Assert.AreEqual('1', P.Id.Value(), 'Id');
        Assert.AreEqual('r1', P.Name.Value(), 'Name');
    end;

    [Test]
    procedure WsDb_Validate_4Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; the OnValidate of a page variable field inserts 4 row(s) into Rec and calls Rec.FindFirst(): the client reads Rec's row and every row of the view, First answers Yes and reads nothing more, the page shows row 1.
    var
        P: TestPage "BLP Ws Db";
    begin
        Initialize(4);
        P.OpenEdit();
        Log.Add('|');
        P.Hdr.SetValue('x');
        Log.Add('|');
        Assert.IsTrue(P.First(), 'First');
        Assert.AreEqual('1', P.Id.Value(), 'Id');
        Assert.AreEqual('r1', P.Name.Value(), 'Name');
        Assert.AreEqual('N0 C0 | G1 C1 G1 C1 G2 G2 C2 G3 G3 C3 G4 G4 C4 |', Log.Get(), 'log');
    end;

    [Test]
    procedure WsDb_FindAction_4Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; an action calls Rec.Reset(), Rec.DeleteAll(), inserts 4 row(s) into Rec, Rec.FindFirst() and CurrPage.Update(false): First answers Yes and the page shows row 1.
    var
        P: TestPage "BLP Ws Db";
    begin
        Initialize(4);
        P.OpenEdit();
        P.Find.Invoke();
        Assert.IsTrue(P.First(), 'First');
        Assert.AreEqual('1', P.Id.Value(), 'Id');
        Assert.AreEqual('r1', P.Name.Value(), 'Name');
    end;

    [Test]
    procedure WsDb_TestInserts_3Rows_First()
    // CLAIM: A Worksheet with InsertAllowed = false over a database table, opened with OpenEdit over an empty view; the test inserts 3 rows through a record variable: First answers No, no trigger runs and the page still shows no row.
    var
        R: Record "BLP Row";
        P: TestPage "BLP Ws Db";
    begin
        Initialize(3);
        P.OpenEdit();
        Log.Add('|');
        Log.Fill(R);
        Log.Add('|');
        Assert.IsFalse(P.First(), 'First');
        Assert.AreEqual('', P.Id.Value(), 'Id');
        Assert.AreEqual('', P.Name.Value(), 'Name');
        Assert.AreEqual('N0 C0 | |', Log.Get(), 'log');
    end;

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
        InitializeAt(Rows, Stand);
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
        InitializeAt(Rows, Stand);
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

    local procedure Initialize(Rows: Integer)
    var
        R: Record "BLP Row";
    begin
        R.DeleteAll();
        Log.Start(Rows);
    end;

    local procedure InitializeAt(Rows: Integer; Stand: Integer)
    var
        R: Record "BLP Row";
    begin
        R.DeleteAll();
        Log.StartAt(Rows, Stand);
    end;
}
