// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sourcetabletemporary-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160), PGWR Row (94480) and PGWR Log (94486); own objects 94496 - 94498
// local object: the page's triggers and actions are what the tests check
// BC versions: 27.5, 28.5, 29.0
// Probe: observed on the corpus CI matrix; every literal asserted is what the BC service tier produced.
// Facts: a Worksheet over a temporary table with only OnAfterGetRecord (Insert/Modify/DeleteAllowed false) holds 0 to 100 rows and the
//   test client stands on one of them. An action does nothing, does nothing but CurrPage.Update, moves Rec to the first row,
//   rewrites the same rows, replaces them with two or with 4 to 31 new rows, or fills an empty page from a header field.
//   H<h> = rows held, S<s> = the client's row, N<n> = new rows.
// Result (BC 27.5, 28.5, 29.0 alike): on a row reached by Next the row is read twice before the trigger, whatever the action does;
//   the first row, with no Next, once. After the trigger, with Rec on the first row, the client reads it, each row and it again.
//   With Rec left on a later row it reads that row, the rows from it on, that row again when rows follow it, then the rows before, nearest first.
//   A read by AssertEquals, Caption or Visible before the Fill action reads the same way (AssertEquals also from the third row).
// A load is 20 rows: with Rec on the first row the client reads at most 20 rows after the trigger, then the first again; with Rec
//   on a later row, at most 20 from that row on and at most 20 before it. An empty page a header field fills
//   reads the rows and then the first once. From 21 held rows or more, a Fill to two rows is read twice over.
//   Rewriting the same rows or moving to the first reads the same with and without CurrPage.Update (measured at S2: the move to the first row at 2 and 3 rows, the rewrite at 3).
//   In the Nothing and Keep 100-row tests the walk stops after 61 rows.
// ZoneFill, ZoneFillMid, ZoneFillLast: the header field leaves Rec on the first, the middle or the last new row; a Cur suffix is
//   the same page with OnAfterGetCurrRecord.
//   A field-filled page reads from Rec's row to the end, that row again when rows lie on both sides of it, the rows before it nearest first,
//   and with OnAfterGetCurrRecord the row twice and that trigger (rows 4, 19 and 20; Rec on the first, middle or last).
// Names: W_<action>_<open mode>_H<rows held>_S<row the client stands on>_<read before the action>[_N<new rows>].
// Not measured: other row triggers, other page shapes, more than 100 rows.

// CLAIM: what an action reads before and after its trigger on the first row and on rows the client reached by Next, and around a header field that fills an empty page; each test adds the order of OnAfterGetRecord.
codeunit 94497 "PGWR Action Reads Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PGWR Log";

    local procedure AddKeys(Count: Integer)
    var
        I: Integer;
    begin
        for I := 1 to Count do
            Log.AddKey(100 + I);
    end;

    local procedure Walk(var Ws: TestPage "PGWR Actions") Rows: Text
    var
        Steps: Integer;
    begin
        if not Ws.First() then
            exit;
        repeat
            Rows += Ws.RowKey.Value() + ' ';
            Steps += 1;
        until (not Ws.Next()) or (Steps > 60);
    end;
    local procedure WalkCur(var Ws: TestPage "PGWR Actions Cur") Rows: Text
    var
        Steps: Integer;
    begin
        if not Ws.First() then
            exit;
        repeat
            Rows += Ws.RowKey.Value() + ' ';
            Steps += 1;
        until (not Ws.Next()) or (Steps > 60);
    end;

    [Test]
    procedure W_Nothing_Edit_H2_S1_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(2, 0, 0);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.Nothing.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('action log', 'R10;T;E;R10;R10;R20;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_NothingUpd_Edit_H2_S1_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(2, 0, 0);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.NothingUpd.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('action log', 'R10;T;E;R10;R10;R20;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_MoveFirst_Edit_H2_S1_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(2, 0, 0);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.MoveFirst.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('action log', 'R10;T;E;R10;R10;R20;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Nothing_Edit_H2_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(2, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Nothing.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R20;R20;R10;');
        Observer.Expect('shown', '20');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'No|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_NothingUpd_Edit_H2_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(2, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.NothingUpd.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R20;R20;R10;');
        Observer.Expect('shown', '20');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'No|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_MoveFirst_Edit_H2_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(2, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.MoveFirst.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R10;R10;R20;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Nothing_Edit_H3_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(3, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Nothing.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R20;R20;R30;R20;R10;');
        Observer.Expect('shown', '20');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_NothingUpd_Edit_H3_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(3, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.NothingUpd.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R20;R20;R30;R20;R10;');
        Observer.Expect('shown', '20');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_MoveFirst_Edit_H3_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(3, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.MoveFirst.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R10;R10;R20;R30;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Nothing_Edit_H3_S3_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(3, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Nothing.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('action log', 'R30;R30;T;E;R30;R30;R20;R10;');
        Observer.Expect('shown', '30');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'No|30');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_NothingUpd_Edit_H3_S3_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(3, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.NothingUpd.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('action log', 'R30;R30;T;E;R30;R30;R20;R10;');
        Observer.Expect('shown', '30');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'No|30');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_MoveFirst_Edit_H3_S3_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(3, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.MoveFirst.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('action log', 'R30;R30;T;E;R10;R10;R20;R30;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Nothing_View_H2_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(2, 0, 0);
        Ws.OpenView();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Nothing.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R20;R20;R10;');
        Observer.Expect('shown', '20');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'No|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Keep_Edit_H3_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(3, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Keep.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R10;R10;R20;R30;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Keep_Edit_H3_S3_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(3, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Keep.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('action log', 'R30;R30;T;E;R10;R10;R20;R30;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Fill_Edit_H2_S2_AssertEquals()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(2, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.RowKey.AssertEquals(20);
        Observer.Observe('read log', Log.Take());
        Ws.Fill.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('read log', '');
        Observer.Expect('action log', 'R20;R20;T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Fill_Edit_H2_S2_Caption()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(2, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('caption', Ws.RowKey.Caption());
        Observer.Observe('read log', Log.Take());
        Ws.Fill.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('caption', 'Key');
        Observer.Expect('read log', '');
        Observer.Expect('action log', 'R20;R20;T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Fill_Edit_H2_S2_Visible()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(2, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Observer.Observe('visible', Format(Ws.RowKey.Visible()));
        Observer.Observe('read log', Log.Take());
        Ws.Fill.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('visible', 'Yes');
        Observer.Expect('read log', '');
        Observer.Expect('action log', 'R20;R20;T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Fill_Edit_H3_S3_AssertEquals()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(3, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.RowKey.AssertEquals(30);
        Observer.Observe('read log', Log.Take());
        Ws.Fill.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('read log', '');
        Observer.Expect('action log', 'R30;R30;T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Nothing_Edit_H4_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(4, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Nothing.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R20;R20;R30;R40;R20;R10;');
        Observer.Expect('shown', '20');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 40 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Fill_Edit_H4_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(4, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Fill.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Keep_Edit_H4_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(4, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Keep.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R10;R10;R20;R30;R40;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 40 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_FillMany_Edit_H2_S2_None_N4()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(2, 0, 0);
        AddKeys(4);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.FillMany.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R101;R101;R102;R103;R104;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_ZoneFill_Edit_H0_S1_None_N4()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(0, 0, 0);
        AddKeys(4);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.Zone.SetValue('X');
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('action log', 'T;E;R101;R102;R103;R104;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Nothing_Edit_H10_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(10, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Nothing.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R20;R20;R30;R40;R50;R60;R70;R80;R90;R100;R20;R10;');
        Observer.Expect('shown', '20');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 40 50 60 70 80 90 100 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Fill_Edit_H10_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(10, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Fill.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Keep_Edit_H10_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(10, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Keep.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R10;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 40 50 60 70 80 90 100 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_FillMany_Edit_H2_S2_None_N10()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(2, 0, 0);
        AddKeys(10);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.FillMany.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_ZoneFill_Edit_H0_S1_None_N10()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(0, 0, 0);
        AddKeys(10);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.Zone.SetValue('X');
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('action log', 'T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Nothing_Edit_H19_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(19, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Nothing.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R20;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R20;R10;');
        Observer.Expect('shown', '20');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 40 50 60 70 80 90 100 110 120 130 140 150 160 170 180 190 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Fill_Edit_H19_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(19, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Fill.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Keep_Edit_H19_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(19, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Keep.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R10;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 40 50 60 70 80 90 100 110 120 130 140 150 160 170 180 190 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_FillMany_Edit_H2_S2_None_N19()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(2, 0, 0);
        AddKeys(19);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.FillMany.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_ZoneFill_Edit_H0_S1_None_N19()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(0, 0, 0);
        AddKeys(19);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.Zone.SetValue('X');
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('action log', 'T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Nothing_Edit_H20_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(20, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Nothing.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R20;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R20;R10;');
        Observer.Expect('shown', '20');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 40 50 60 70 80 90 100 110 120 130 140 150 160 170 180 190 200 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Fill_Edit_H20_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(20, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Fill.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Keep_Edit_H20_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(20, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Keep.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R10;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 40 50 60 70 80 90 100 110 120 130 140 150 160 170 180 190 200 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_FillMany_Edit_H2_S2_None_N20()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(2, 0, 0);
        AddKeys(20);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.FillMany.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_ZoneFill_Edit_H0_S1_None_N20()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(0, 0, 0);
        AddKeys(20);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.Zone.SetValue('X');
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('action log', 'T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Nothing_Edit_H21_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(21, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Nothing.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R20;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R210;R20;R10;');
        Observer.Expect('shown', '20');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 40 50 60 70 80 90 100 110 120 130 140 150 160 170 180 190 200 210 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Fill_Edit_H21_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(21, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Fill.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R101;R101;R102;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Keep_Edit_H21_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(21, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Keep.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R10;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 40 50 60 70 80 90 100 110 120 130 140 150 160 170 180 190 200 210 ');
        Observer.Expect('walk log', 'R190;R200;R210;');
        Observer.Verify();
    end;

    [Test]
    procedure W_FillMany_Edit_H2_S2_None_N21()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(2, 0, 0);
        AddKeys(21);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.FillMany.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 ');
        Observer.Expect('walk log', 'R119;R120;R121;');
        Observer.Verify();
    end;

    [Test]
    procedure W_ZoneFill_Edit_H0_S1_None_N21()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(0, 0, 0);
        AddKeys(21);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.Zone.SetValue('X');
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('action log', 'T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 ');
        Observer.Expect('walk log', 'R119;R120;R121;');
        Observer.Verify();
    end;

    [Test]
    procedure W_Nothing_Edit_H31_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(31, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Nothing.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R20;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R210;R20;R10;');
        Observer.Expect('shown', '20');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 40 50 60 70 80 90 100 110 120 130 140 150 160 170 180 190 200 210 220 230 240 250 260 270 280 290 300 310 ');
        Observer.Expect('walk log', 'R200;R210;R220;R230;R240;R250;R260;R270;R280;R290;R300;R310;');
        Observer.Verify();
    end;

    [Test]
    procedure W_Fill_Edit_H31_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(31, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Fill.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R101;R101;R102;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Keep_Edit_H31_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(31, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Keep.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R10;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 40 50 60 70 80 90 100 110 120 130 140 150 160 170 180 190 200 210 220 230 240 250 260 270 280 290 300 310 ');
        Observer.Expect('walk log', 'R190;R200;R210;R220;R230;R240;R250;R260;R270;R280;R290;R300;R310;');
        Observer.Verify();
    end;

    [Test]
    procedure W_FillMany_Edit_H2_S2_None_N31()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(2, 0, 0);
        AddKeys(31);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.FillMany.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 ');
        Observer.Expect('walk log', 'R119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;');
        Observer.Verify();
    end;

    [Test]
    procedure W_ZoneFill_Edit_H0_S1_None_N31()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(0, 0, 0);
        AddKeys(31);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.Zone.SetValue('X');
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('action log', 'T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 ');
        Observer.Expect('walk log', 'R119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;');
        Observer.Verify();
    end;

    [Test]
    procedure W_FillMany_Edit_H2_S1_None_N4()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(2, 0, 0);
        AddKeys(4);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.FillMany.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('action log', 'R10;T;E;R101;R101;R102;R103;R104;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_FillMany_Edit_H2_S1_None_N20()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(2, 0, 0);
        AddKeys(20);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.FillMany.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('action log', 'R10;T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_FillMany_Edit_H2_S1_None_N31()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(2, 0, 0);
        AddKeys(31);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.FillMany.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('action log', 'R10;T;E;R101;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 ');
        Observer.Expect('walk log', 'R119;R120;R121;R122;R123;R124;R125;R126;R127;R128;R129;R130;R131;');
        Observer.Verify();
    end;

    [Test]
    procedure W_Nothing_Edit_H20_S10_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(20, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Nothing.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;');
        Observer.Expect('action log', 'R100;R100;T;E;R100;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R100;R90;R80;R70;R60;R50;R40;R30;R20;R10;');
        Observer.Expect('shown', '100');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|110');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 40 50 60 70 80 90 100 110 120 130 140 150 160 170 180 190 200 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Nothing_Edit_H20_S20_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(20, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Nothing.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;');
        Observer.Expect('action log', 'R200;R200;T;E;R200;R200;R190;R180;R170;R160;R150;R140;R130;R120;R110;R100;R90;R80;R70;R60;R50;R40;R30;R20;R10;');
        Observer.Expect('shown', '200');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'No|200');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 40 50 60 70 80 90 100 110 120 130 140 150 160 170 180 190 200 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Nothing_Edit_H31_S25_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(31, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Nothing.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;R190;R200;R210;R220;R230;R240;R250;R260;R270;R280;R290;R300;R310;');
        Observer.Expect('action log', 'R250;R250;T;E;R250;R250;R260;R270;R280;R290;R300;R310;R250;R240;R230;R220;R210;R200;R190;R180;R170;R160;R150;R140;R130;R120;R110;R100;R90;R80;R70;R60;R50;');
        Observer.Expect('shown', '250');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|260');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 40 50 60 70 80 90 100 110 120 130 140 150 160 170 180 190 200 210 220 230 240 250 260 270 280 290 300 310 ');
        Observer.Expect('walk log', 'R260;R50;R40;R30;R20;R10;');
        Observer.Verify();
    end;

    [Test]
    procedure W_MoveFirstUpd_Edit_H2_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(2, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.MoveFirstUpd.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R10;R10;R20;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_KeepNoUpd_Edit_H2_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(2, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.KeepNoUpd.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R10;R10;R20;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_MoveFirstUpd_Edit_H3_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(3, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.MoveFirstUpd.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R10;R10;R20;R30;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_KeepNoUpd_Edit_H3_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(3, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.KeepNoUpd.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R10;R10;R20;R30;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_ZoneFillMid_Edit_H0_S1_None_N4()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(0, 0, 0);
        AddKeys(4);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.ZoneMid.SetValue('X');
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('action log', 'T;E;R102;R103;R104;R102;R101;');
        Observer.Expect('shown', '102');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|103');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_ZoneFillLast_Edit_H0_S1_None_N4()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(0, 0, 0);
        AddKeys(4);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.ZoneLast.SetValue('X');
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('action log', 'T;E;R104;R103;R102;R101;');
        Observer.Expect('shown', '104');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'No|104');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_ZoneFillCur_Edit_H0_S1_None_N4()
    var
        Ws: TestPage "PGWR Actions Cur";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(0, 0, 0);
        AddKeys(4);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.Zone.SetValue('X');
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', WalkCur(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('action log', 'T;E;R101;R102;R103;R104;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 104 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;');
        Observer.Verify();
    end;

    [Test]
    procedure W_ZoneFillMidCur_Edit_H0_S1_None_N4()
    var
        Ws: TestPage "PGWR Actions Cur";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(0, 0, 0);
        AddKeys(4);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.ZoneMid.SetValue('X');
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', WalkCur(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('action log', 'T;E;R102;R103;R104;R102;R101;R102;R102;C102;');
        Observer.Expect('shown', '102');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|103');
        Observer.Expect('next log', 'R103;R103;C103;');
        Observer.Expect('rows', '101 102 103 104 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;');
        Observer.Verify();
    end;

    [Test]
    procedure W_ZoneFillLastCur_Edit_H0_S1_None_N4()
    var
        Ws: TestPage "PGWR Actions Cur";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(0, 0, 0);
        AddKeys(4);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.ZoneLast.SetValue('X');
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', WalkCur(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('action log', 'T;E;R104;R103;R102;R101;R104;R104;C104;');
        Observer.Expect('shown', '104');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'No|104');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;');
        Observer.Verify();
    end;

    [Test]
    procedure W_ZoneFillMid_Edit_H0_S1_None_N19()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(0, 0, 0);
        AddKeys(19);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.ZoneMid.SetValue('X');
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('action log', 'T;E;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R109;R108;R107;R106;R105;R104;R103;R102;R101;');
        Observer.Expect('shown', '109');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|110');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_ZoneFillLast_Edit_H0_S1_None_N19()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(0, 0, 0);
        AddKeys(19);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.ZoneLast.SetValue('X');
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('action log', 'T;E;R119;R118;R117;R116;R115;R114;R113;R112;R111;R110;R109;R108;R107;R106;R105;R104;R103;R102;R101;');
        Observer.Expect('shown', '119');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'No|119');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_ZoneFillCur_Edit_H0_S1_None_N19()
    var
        Ws: TestPage "PGWR Actions Cur";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(0, 0, 0);
        AddKeys(19);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.Zone.SetValue('X');
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', WalkCur(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('action log', 'T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;');
        Observer.Verify();
    end;

    [Test]
    procedure W_ZoneFillMidCur_Edit_H0_S1_None_N19()
    var
        Ws: TestPage "PGWR Actions Cur";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(0, 0, 0);
        AddKeys(19);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.ZoneMid.SetValue('X');
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', WalkCur(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('action log', 'T;E;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R109;R108;R107;R106;R105;R104;R103;R102;R101;R109;R109;C109;');
        Observer.Expect('shown', '109');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|110');
        Observer.Expect('next log', 'R110;R110;C110;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;');
        Observer.Verify();
    end;

    [Test]
    procedure W_ZoneFillLastCur_Edit_H0_S1_None_N19()
    var
        Ws: TestPage "PGWR Actions Cur";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(0, 0, 0);
        AddKeys(19);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.ZoneLast.SetValue('X');
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', WalkCur(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('action log', 'T;E;R119;R118;R117;R116;R115;R114;R113;R112;R111;R110;R109;R108;R107;R106;R105;R104;R103;R102;R101;R119;R119;C119;');
        Observer.Expect('shown', '119');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'No|119');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;');
        Observer.Verify();
    end;

    [Test]
    procedure W_ZoneFillMid_Edit_H0_S1_None_N20()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(0, 0, 0);
        AddKeys(20);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.ZoneMid.SetValue('X');
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('action log', 'T;E;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R110;R109;R108;R107;R106;R105;R104;R103;R102;R101;');
        Observer.Expect('shown', '110');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|111');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_ZoneFillLast_Edit_H0_S1_None_N20()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(0, 0, 0);
        AddKeys(20);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.ZoneLast.SetValue('X');
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;');
        Observer.Expect('action log', 'T;E;R120;R119;R118;R117;R116;R115;R114;R113;R112;R111;R110;R109;R108;R107;R106;R105;R104;R103;R102;R101;');
        Observer.Expect('shown', '120');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'No|120');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_ZoneFillCur_Edit_H0_S1_None_N20()
    var
        Ws: TestPage "PGWR Actions Cur";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(0, 0, 0);
        AddKeys(20);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.Zone.SetValue('X');
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', WalkCur(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('action log', 'T;E;R101;R102;R103;R104;R105;R106;R107;R108;R109;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R101;R101;C101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', 'R102;R102;C102;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R120;C120;');
        Observer.Verify();
    end;

    [Test]
    procedure W_ZoneFillMidCur_Edit_H0_S1_None_N20()
    var
        Ws: TestPage "PGWR Actions Cur";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(0, 0, 0);
        AddKeys(20);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.ZoneMid.SetValue('X');
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', WalkCur(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('action log', 'T;E;R110;R111;R112;R113;R114;R115;R116;R117;R118;R119;R120;R110;R109;R108;R107;R106;R105;R104;R103;R102;R101;R110;R110;C110;');
        Observer.Expect('shown', '110');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|111');
        Observer.Expect('next log', 'R111;R111;C111;');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R120;C120;');
        Observer.Verify();
    end;

    [Test]
    procedure W_ZoneFillLastCur_Edit_H0_S1_None_N20()
    var
        Ws: TestPage "PGWR Actions Cur";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(0, 0, 0);
        AddKeys(20);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.ZoneLast.SetValue('X');
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', WalkCur(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;C0;');
        Observer.Expect('action log', 'T;E;R120;R119;R118;R117;R116;R115;R114;R113;R112;R111;R110;R109;R108;R107;R106;R105;R104;R103;R102;R101;R120;R120;C120;');
        Observer.Expect('shown', '120');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'No|120');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 ');
        Observer.Expect('walk log', 'R101;R101;C101;R102;R102;C102;R103;R103;C103;R104;R104;C104;R105;R105;C105;R106;R106;C106;R107;R107;C107;R108;R108;C108;R109;R109;C109;R110;R110;C110;R111;R111;C111;R112;R112;C112;R113;R113;C113;R114;R114;C114;R115;R115;C115;R116;R116;C116;R117;R117;C117;R118;R118;C118;R119;R119;C119;R120;R120;C120;');
        Observer.Verify();
    end;

    [Test]
    procedure W_Fill_Edit_H21_S1_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(21, 0, 0);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.Fill.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;');
        Observer.Expect('action log', 'R10;T;E;R101;R101;R102;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Fill_Edit_H31_S1_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(31, 0, 0);
        Ws.OpenEdit();
        Observer.Observe('open log', Log.Take());
        Ws.Fill.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;');
        Observer.Expect('action log', 'R10;T;E;R101;R101;R102;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Nothing_Edit_H100_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(100, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Nothing.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R20;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R210;R20;R10;');
        Observer.Expect('shown', '20');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|30');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 40 50 60 70 80 90 100 110 120 130 140 150 160 170 180 190 200 210 220 230 240 250 260 270 280 290 300 310 320 330 340 350 360 370 380 390 400 410 420 430 440 450 460 470 480 490 500 510 520 530 540 550 560 570 580 590 600 610 ');
        Observer.Expect('walk log', 'R200;R210;R220;R230;R240;R250;R260;R270;R280;R290;R300;R310;R320;R330;R340;R350;R360;R370;R380;R390;R400;R410;R400;R410;R420;R430;R440;R450;R460;R470;R480;R490;R500;R510;R520;R530;R540;R550;R560;R570;R580;R590;R600;R610;R600;R610;R620;R630;R640;R650;R660;R670;R680;R690;R700;R710;R720;R730;R740;R750;R760;R770;R780;R790;R800;R810;');
        Observer.Verify();
    end;

    [Test]
    procedure W_Fill_Edit_H100_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(100, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Fill.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R101;R101;R102;R101;R101;R102;R101;');
        Observer.Expect('shown', '101');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|102');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '101 102 ');
        Observer.Expect('walk log', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Keep_Edit_H100_S2_None()
    var
        Ws: TestPage "PGWR Actions";
        Observer: Codeunit "Probe Observer";
        Moved: Boolean;
    begin
        Log.Setup(100, 0, 0);
        Ws.OpenEdit();
        Ws.Next();
        Observer.Observe('open log', Log.Take());
        Ws.Keep.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown', Ws.RowKey.Value());
        Observer.Observe('shown log', Log.Take());
        Moved := Ws.Next();
        Observer.Observe('next', Format(Moved) + '|' + Ws.RowKey.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Ws.Close();
        Observer.Expect('open log', 'O;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;');
        Observer.Expect('action log', 'R20;R20;T;E;R10;R10;R20;R30;R40;R50;R60;R70;R80;R90;R100;R110;R120;R130;R140;R150;R160;R170;R180;R190;R200;R10;');
        Observer.Expect('shown', '10');
        Observer.Expect('shown log', '');
        Observer.Expect('next', 'Yes|20');
        Observer.Expect('next log', '');
        Observer.Expect('rows', '10 20 30 40 50 60 70 80 90 100 110 120 130 140 150 160 170 180 190 200 210 220 230 240 250 260 270 280 290 300 310 320 330 340 350 360 370 380 390 400 410 420 430 440 450 460 470 480 490 500 510 520 530 540 550 560 570 580 590 600 610 ');
        Observer.Expect('walk log', 'R190;R200;R210;R220;R230;R240;R250;R260;R270;R280;R290;R300;R310;R320;R330;R340;R350;R360;R370;R380;R390;R400;R390;R400;R410;R420;R430;R440;R450;R460;R470;R480;R490;R500;R510;R520;R530;R540;R550;R560;R570;R580;R590;R600;R590;R600;R610;R620;R630;R640;R650;R660;R670;R680;R690;R700;R710;R720;R730;R740;R750;R760;R770;R780;R790;R800;');
        Observer.Verify();
    end;
}
