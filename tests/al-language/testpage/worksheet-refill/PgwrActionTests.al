// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sourcetabletemporary-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160), PGWR Row (94480) and PGWR Log (94486); own objects 94496 - 94497
// local object: the page's triggers and actions are what the tests check
// BC versions: 27.5, 28.5, 29.0
// Probe: observed on the corpus CI matrix; every literal asserted is what the BC service tier produced.
// Facts: a Worksheet over a temporary table with only OnAfterGetRecord (Insert/Modify/DeleteAllowed false) holds 2 or 3 rows and the
//   test client stands on one of them. An action does nothing, does nothing but CurrPage.Update, moves Rec to the first row,
//   rewrites the same rows, or (after a field read by AssertEquals, Caption or Visible) replaces them with two new rows.
// Result (BC 27.5, 28.5, 29.0 alike): on a row reached by Next the row is read twice before the trigger, whatever the action does;
//   the first row, with no Next, once. After the trigger, with Rec on the first row, the client reads it, each row and it again.
//   With Rec left on a later row it reads that row, the rows from it on, that row again when rows follow it, then the rows before, nearest first.
//   A read by AssertEquals, Caption or Visible before the Fill action reads the same way (AssertEquals also from the third row).
// Names: W_<action>_<open mode>_H<rows held>_S<row the client stands on>_<read before the action>.
// Not measured: other row triggers, other page shapes, more than three rows.

// CLAIM: what an action reads before and after its trigger on the first row and on rows the client reached by Next; each test adds the order of OnAfterGetRecord.
codeunit 94497 "PGWR Action Reads Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PGWR Log";

    local procedure Walk(var Ws: TestPage "PGWR Actions") Rows: Text
    var
        Steps: Integer;
    begin
        if not Ws.First() then
            exit;
        repeat
            Rows += Ws.RowKey.Value() + ' ';
            Steps += 1;
        until (not Ws.Next()) or (Steps > 9);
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
}
