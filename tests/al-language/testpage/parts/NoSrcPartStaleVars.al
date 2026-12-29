// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Universal (60000); enum, tables, table extensions, pages and "TP NSV Log"
//   (all in NoSrcPartStaleVarsPages.al)
//
// What NoSrcPartStaleText.al did not measure (al-runner issue 11165): a part WITHOUT a SourceTable whose variables a host
// row trigger (OnAfterGetCurrRecord) sets with no CurrPage.Update, on a Document opened with OpenEdit, then moved by
// GoToRecord. (1) Variables of type Code, Date, Time, DateTime, BigInteger, Option, Enum, an element of a Text array, a
// control over an expression of a variable, and controls whose Visible is a variable. (2) A host SetValue on a record field
// before the move, where a table extension of the host's table has OnModify, OnBeforeModify, OnAfterModify or a
// modify() OnAfterValidate on that field.
// Result (27.5, 28.5, 29.0 agree): after the move every value control (Text, Code, Date, Time, DateTime, BigInteger, Option,
// Enum, the array element, the expression) and the two values beside a variable Visible keep the values of the open, although
// the row trigger ran and the part set its variables again; a host action then shows the current row's values. The part's Text
// also lags after a host SetValue and a GoToRecord move with no extension trigger and with each of OnModify, OnBeforeModify,
// OnAfterModify and OnAfterValidate; the typed value is stored and the extension trigger runs.
// Both controls with a variable Visible read Visible = false at open, after the move and after the action, although the row
// trigger set one of the two variables to true; so these cells do not show whether a visibility lags.
// Not measured: a control visible at open and hidden by a later set (or the reverse); Next, Previous, First, Last and GoToKey
// with these types or after a save; OpenView and OpenNew; Card, List, ListPlus and Worksheet hosts with these types or
// triggers; other elements of the array, other array types and dimensions; Guid, Duration, DateFormula, RecordId, Byte and
// Char variables; an extension with more than one of these triggers; triggers on the table itself; OnBeforeValidate; event
// subscribers on the modify or validate; a page extension of the host.
// The no-trigger cell (SetValue_GoToRecord_NoTrigger_PartLagsRow) is the control for the four trigger cells, on a table of the
// same shape, and also reads the stored value; NoSrcPartStaleText.al Doc_SetValue_OnHostBetweenMoves_PartKeepsOpenText
// already pins the lag after a host SetValue.
// A log: a = OnAfterGetRecord and c = OnAfterGetCurrRecord of the host, V = the part set its variables, A = the host action,
// M / B / F = the extension's OnModify / OnBeforeModify / OnAfterModify, v = its OnAfterValidate.
// BC versions: 27, 28, 29 by CI

codeunit 64191 "TP NSV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "TP NSV Log";
        Observer: Codeunit "Probe Observer";

    // CLAIM: with no move each value control shows row 1, and both controls with a variable Visible read invisible.
    [Test]
    procedure VarTypes_OpenEdit_NoMove_PartShowsRowOne()
    var
        Host: TestPage "TP NSV Var Doc";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open log', Log.Take());
        ObserveVars(Host, 'open');
        ObserveVars(Host, 'again');
        Observer.Observe('read log', Log.Take());
        Host.Close();
        Observer.Expect('open log', 'acV');
        Observer.Expect('open text', 'R1');
        Observer.Expect('open code', 'R1');
        Observer.Expect('open date', '3/1/2020');
        Observer.Expect('open time', '10:01:00 AM');
        Observer.Expect('open datetime', '3/1/2020 10:01 AM');
        Observer.Expect('open biginteger', '5000000001');
        Observer.Expect('open option', 'One');
        Observer.Expect('open enum', 'One');
        Observer.Expect('open element', 'second R1');
        Observer.Expect('open expression', 'x R1');
        Observer.Expect('open first visible', 'false');
        Observer.Expect('open first value', 'f R1');
        Observer.Expect('open second visible', 'false');
        Observer.Expect('open second value', 's R1');
        Observer.Expect('again text', 'R1');
        Observer.Expect('again code', 'R1');
        Observer.Expect('again date', '3/1/2020');
        Observer.Expect('again time', '10:01:00 AM');
        Observer.Expect('again datetime', '3/1/2020 10:01 AM');
        Observer.Expect('again biginteger', '5000000001');
        Observer.Expect('again option', 'One');
        Observer.Expect('again enum', 'One');
        Observer.Expect('again element', 'second R1');
        Observer.Expect('again expression', 'x R1');
        Observer.Expect('again first visible', 'false');
        Observer.Expect('again first value', 'f R1');
        Observer.Expect('again second visible', 'false');
        Observer.Expect('again second value', 's R1');
        Observer.Expect('read log', '');
        Observer.Verify();
    end;

    // CLAIM: after a GoToRecord move each value control still shows row 1; after a host action it shows row 2.
    [Test]
    procedure VarTypes_GoToRecord_ThenAction_PartLagsRowUntilAction()
    var
        Row: Record "ALT Universal";
        Host: TestPage "TP NSV Var Doc";
    begin
        Initialize();
        Host.OpenEdit();
        Observer.Observe('open log', Log.Take());
        ObserveVars(Host, 'open');
        Row.Get(2);
        Observer.Observe('goto', Format(Host.GoToRecord(Row), 0, 9));
        Observer.Observe('goto log', Log.Take() + ' r' + Host.RowNo.Value);
        ObserveVars(Host, 'moved');
        Host.Nothing.Invoke();
        Observer.Observe('action log', Log.Take() + ' r' + Host.RowNo.Value);
        ObserveVars(Host, 'action');
        Host.Close();
        Observer.Expect('open log', 'acV');
        Observer.Expect('open text', 'R1');
        Observer.Expect('open code', 'R1');
        Observer.Expect('open date', '3/1/2020');
        Observer.Expect('open time', '10:01:00 AM');
        Observer.Expect('open datetime', '3/1/2020 10:01 AM');
        Observer.Expect('open biginteger', '5000000001');
        Observer.Expect('open option', 'One');
        Observer.Expect('open enum', 'One');
        Observer.Expect('open element', 'second R1');
        Observer.Expect('open expression', 'x R1');
        Observer.Expect('open first visible', 'false');
        Observer.Expect('open first value', 'f R1');
        Observer.Expect('open second visible', 'false');
        Observer.Expect('open second value', 's R1');
        Observer.Expect('goto', 'true');
        Observer.Expect('goto log', 'acVacV r2');
        Observer.Expect('moved text', 'R1');
        Observer.Expect('moved code', 'R1');
        Observer.Expect('moved date', '3/1/2020');
        Observer.Expect('moved time', '10:01:00 AM');
        Observer.Expect('moved datetime', '3/1/2020 10:01 AM');
        Observer.Expect('moved biginteger', '5000000001');
        Observer.Expect('moved option', 'One');
        Observer.Expect('moved enum', 'One');
        Observer.Expect('moved element', 'second R1');
        Observer.Expect('moved expression', 'x R1');
        Observer.Expect('moved first visible', 'false');
        Observer.Expect('moved first value', 'f R1');
        Observer.Expect('moved second visible', 'false');
        Observer.Expect('moved second value', 's R1');
        Observer.Expect('action log', 'aAaacV r2');
        Observer.Expect('action text', 'R2');
        Observer.Expect('action code', 'R2');
        Observer.Expect('action date', '3/2/2020');
        Observer.Expect('action time', '10:02:00 AM');
        Observer.Expect('action datetime', '3/2/2020 10:02 AM');
        Observer.Expect('action biginteger', '5000000002');
        Observer.Expect('action option', 'Two');
        Observer.Expect('action enum', 'Two');
        Observer.Expect('action element', 'second R2');
        Observer.Expect('action expression', 'x R2');
        Observer.Expect('action first visible', 'false');
        Observer.Expect('action first value', 'f R2');
        Observer.Expect('action second visible', 'false');
        Observer.Expect('action second value', 's R2');
        Observer.Verify();
    end;

    // CLAIM: after a host SetValue and a GoToRecord move with no extension trigger, the part's Text still shows row 1.
    [Test]
    procedure SetValue_GoToRecord_NoTrigger_PartLagsRow()
    var
        Row: Record "TP NSV Plain Row";
        Host: TestPage "TP NSV Plain Doc";
        Number: Integer;
    begin
        Initialize();
        for Number := 1 to 3 do begin
            Row.Init();
            Row."Entry No." := Number;
            Row.Note := 'N' + Format(Number);
            Row.Insert();
        end;
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.RowNo.Value + ' T=' + Host.TextPart.TextCtl.Value);
        Host.NoteCtl.SetValue('typed');
        Observer.Observe('set', Log.Take() + ' r' + Host.RowNo.Value + ' T=' + Host.TextPart.TextCtl.Value);
        Row.Get(2);
        Observer.Observe('goto', Format(Host.GoToRecord(Row), 0, 9));
        Observer.Observe('moved', Log.Take() + ' r' + Host.RowNo.Value + ' T=' + Host.TextPart.TextCtl.Value);
        Row.Get(1);
        Observer.Observe('stored', Row.Note);
        Host.Nothing.Invoke();
        Observer.Observe('action', Log.Take() + ' r' + Host.RowNo.Value + ' T=' + Host.TextPart.TextCtl.Value);
        Host.Close();
        Observer.Expect('open', 'acV r1 T=R1');
        Observer.Expect('set', ' r1 T=R1');
        Observer.Expect('goto', 'true');
        Observer.Expect('moved', 'acVacV r2 T=R1');
        Observer.Expect('stored', 'typed');
        Observer.Expect('action', 'aAaacV r2 T=R2');
        Observer.Verify();
    end;

    // CLAIM: after a host SetValue and a GoToRecord move with an extension OnModify, the part's Text still shows row 1.
    [Test]
    procedure SetValue_GoToRecord_OnModify_PartLagsRow()
    var
        Row: Record "TP NSV OnMod Row";
        Host: TestPage "TP NSV OnMod Doc";
        Number: Integer;
    begin
        Initialize();
        for Number := 1 to 3 do begin
            Row.Init();
            Row."Entry No." := Number;
            Row.Note := 'N' + Format(Number);
            Row.Insert();
        end;
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.RowNo.Value + ' T=' + Host.TextPart.TextCtl.Value);
        Host.NoteCtl.SetValue('typed');
        Observer.Observe('set', Log.Take() + ' r' + Host.RowNo.Value + ' T=' + Host.TextPart.TextCtl.Value);
        Row.Get(2);
        Observer.Observe('goto', Format(Host.GoToRecord(Row), 0, 9));
        Observer.Observe('moved', Log.Take() + ' r' + Host.RowNo.Value + ' T=' + Host.TextPart.TextCtl.Value);
        Row.Get(1);
        Observer.Observe('stored', Row.Note);
        Host.Nothing.Invoke();
        Observer.Observe('action', Log.Take() + ' r' + Host.RowNo.Value + ' T=' + Host.TextPart.TextCtl.Value);
        Host.Close();
        Observer.Expect('open', 'acV r1 T=R1');
        Observer.Expect('set', ' r1 T=R1');
        Observer.Expect('goto', 'true');
        Observer.Expect('moved', 'MacVacV r2 T=R1');
        Observer.Expect('stored', 'typed');
        Observer.Expect('action', 'aAaacV r2 T=R2');
        Observer.Verify();
    end;

    // CLAIM: after a host SetValue and a GoToRecord move with an extension OnBeforeModify, the part's Text still shows row 1.
    [Test]
    procedure SetValue_GoToRecord_OnBeforeModify_PartLagsRow()
    var
        Row: Record "TP NSV BefMod Row";
        Host: TestPage "TP NSV BefMod Doc";
        Number: Integer;
    begin
        Initialize();
        for Number := 1 to 3 do begin
            Row.Init();
            Row."Entry No." := Number;
            Row.Note := 'N' + Format(Number);
            Row.Insert();
        end;
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.RowNo.Value + ' T=' + Host.TextPart.TextCtl.Value);
        Host.NoteCtl.SetValue('typed');
        Observer.Observe('set', Log.Take() + ' r' + Host.RowNo.Value + ' T=' + Host.TextPart.TextCtl.Value);
        Row.Get(2);
        Observer.Observe('goto', Format(Host.GoToRecord(Row), 0, 9));
        Observer.Observe('moved', Log.Take() + ' r' + Host.RowNo.Value + ' T=' + Host.TextPart.TextCtl.Value);
        Row.Get(1);
        Observer.Observe('stored', Row.Note);
        Host.Nothing.Invoke();
        Observer.Observe('action', Log.Take() + ' r' + Host.RowNo.Value + ' T=' + Host.TextPart.TextCtl.Value);
        Host.Close();
        Observer.Expect('open', 'acV r1 T=R1');
        Observer.Expect('set', ' r1 T=R1');
        Observer.Expect('goto', 'true');
        Observer.Expect('moved', 'BacVacV r2 T=R1');
        Observer.Expect('stored', 'typed');
        Observer.Expect('action', 'aAaacV r2 T=R2');
        Observer.Verify();
    end;

    // CLAIM: after a host SetValue and a GoToRecord move with an extension OnAfterModify, the part's Text still shows row 1.
    [Test]
    procedure SetValue_GoToRecord_OnAfterModify_PartLagsRow()
    var
        Row: Record "TP NSV AftMod Row";
        Host: TestPage "TP NSV AftMod Doc";
        Number: Integer;
    begin
        Initialize();
        for Number := 1 to 3 do begin
            Row.Init();
            Row."Entry No." := Number;
            Row.Note := 'N' + Format(Number);
            Row.Insert();
        end;
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.RowNo.Value + ' T=' + Host.TextPart.TextCtl.Value);
        Host.NoteCtl.SetValue('typed');
        Observer.Observe('set', Log.Take() + ' r' + Host.RowNo.Value + ' T=' + Host.TextPart.TextCtl.Value);
        Row.Get(2);
        Observer.Observe('goto', Format(Host.GoToRecord(Row), 0, 9));
        Observer.Observe('moved', Log.Take() + ' r' + Host.RowNo.Value + ' T=' + Host.TextPart.TextCtl.Value);
        Row.Get(1);
        Observer.Observe('stored', Row.Note);
        Host.Nothing.Invoke();
        Observer.Observe('action', Log.Take() + ' r' + Host.RowNo.Value + ' T=' + Host.TextPart.TextCtl.Value);
        Host.Close();
        Observer.Expect('open', 'acV r1 T=R1');
        Observer.Expect('set', ' r1 T=R1');
        Observer.Expect('goto', 'true');
        Observer.Expect('moved', 'FacVacV r2 T=R1');
        Observer.Expect('stored', 'typed');
        Observer.Expect('action', 'aAaacV r2 T=R2');
        Observer.Verify();
    end;

    // CLAIM: after a host SetValue and a GoToRecord move with an extension OnAfterValidate on the typed field, the part's Text still shows row 1.
    [Test]
    procedure SetValue_GoToRecord_OnAfterValidate_PartLagsRow()
    var
        Row: Record "TP NSV Valid Row";
        Host: TestPage "TP NSV Valid Doc";
        Number: Integer;
    begin
        Initialize();
        for Number := 1 to 3 do begin
            Row.Init();
            Row."Entry No." := Number;
            Row.Note := 'N' + Format(Number);
            Row.Insert();
        end;
        Host.OpenEdit();
        Observer.Observe('open', Log.Take() + ' r' + Host.RowNo.Value + ' T=' + Host.TextPart.TextCtl.Value);
        Host.NoteCtl.SetValue('typed');
        Observer.Observe('set', Log.Take() + ' r' + Host.RowNo.Value + ' T=' + Host.TextPart.TextCtl.Value);
        Row.Get(2);
        Observer.Observe('goto', Format(Host.GoToRecord(Row), 0, 9));
        Observer.Observe('moved', Log.Take() + ' r' + Host.RowNo.Value + ' T=' + Host.TextPart.TextCtl.Value);
        Row.Get(1);
        Observer.Observe('stored', Row.Note);
        Host.Nothing.Invoke();
        Observer.Observe('action', Log.Take() + ' r' + Host.RowNo.Value + ' T=' + Host.TextPart.TextCtl.Value);
        Host.Close();
        Observer.Expect('open', 'acV r1 T=R1');
        Observer.Expect('set', 'v r1 T=R1');
        Observer.Expect('goto', 'true');
        Observer.Expect('moved', 'acVacV r2 T=R1');
        Observer.Expect('stored', 'typed');
        Observer.Expect('action', 'aAaacV r2 T=R2');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Row: Record "ALT Universal";
        PlainRow: Record "TP NSV Plain Row";
        OnModRow: Record "TP NSV OnMod Row";
        BefModRow: Record "TP NSV BefMod Row";
        AftModRow: Record "TP NSV AftMod Row";
        ValidRow: Record "TP NSV Valid Row";
        Number: Integer;
    begin
        Row.DeleteAll();
        PlainRow.DeleteAll();
        OnModRow.DeleteAll();
        BefModRow.DeleteAll();
        AftModRow.DeleteAll();
        ValidRow.DeleteAll();
        for Number := 1 to 3 do begin
            Row.Init();
            Row."Entry No." := Number;
            Row."Text Field" := 'R' + Format(Number);
            Row.Insert();
        end;
        Log.Reset();
        Observer.Discard();
    end;

    // One observation per control. A control that cannot be read is recorded with its error text.
    local procedure ObserveVars(var Host: TestPage "TP NSV Var Doc"; Step: Text)
    var
        Control: Integer;
        Shown: Text;
    begin
        for Control := 1 to 14 do begin
            Shown := '';
            if not TryReadVar(Host, Control, Shown) then
                Shown := 'ERR ' + GetLastErrorText();
            Observer.Observe(Step + ' ' + ControlName(Control), Shown);
        end;
    end;

    local procedure ControlName(Control: Integer): Text
    begin
        case Control of
            1:
                exit('text');
            2:
                exit('code');
            3:
                exit('date');
            4:
                exit('time');
            5:
                exit('datetime');
            6:
                exit('biginteger');
            7:
                exit('option');
            8:
                exit('enum');
            9:
                exit('element');
            10:
                exit('expression');
            11:
                exit('first visible');
            12:
                exit('first value');
            13:
                exit('second visible');
            14:
                exit('second value');
        end;
    end;

    [TryFunction]
    local procedure TryReadVar(var Host: TestPage "TP NSV Var Doc"; Control: Integer; var Shown: Text)
    begin
        case Control of
            1:
                Shown := Host.VarPart.TextCtl.Value;
            2:
                Shown := Host.VarPart.CodeCtl.Value;
            3:
                Shown := Host.VarPart.DateCtl.Value;
            4:
                Shown := Host.VarPart.TimeCtl.Value;
            5:
                Shown := Host.VarPart.DateTimeCtl.Value;
            6:
                Shown := Host.VarPart.BigCtl.Value;
            7:
                Shown := Host.VarPart.OptionCtl.Value;
            8:
                Shown := Host.VarPart.EnumCtl.Value;
            9:
                Shown := Host.VarPart.ElementCtl.Value;
            10:
                Shown := Host.VarPart.ExprCtl.Value;
            11:
                Shown := Format(Host.VarPart.ShownFirstCtl.Visible(), 0, 9);
            12:
                Shown := Host.VarPart.ShownFirstCtl.Value;
            13:
                Shown := Format(Host.VarPart.ShownSecondCtl.Visible(), 0, 9);
            14:
                Shown := Host.VarPart.ShownSecondCtl.Value;
        end;
    end;
}
