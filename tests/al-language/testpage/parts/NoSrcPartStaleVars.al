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

    // CLAIM: what each control of the part shows at open, with no move.
    [Test]
    procedure VarTypes_OpenEdit_NoMove_PartShowsOpenValues()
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
        Observer.Finish();
    end;

    // CLAIM: what each control of the part shows after a GoToRecord move, and after a host action that follows it.
    [Test]
    procedure VarTypes_GoToRecord_ThenAction_PartValues()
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
        Observer.Finish();
    end;

    // CLAIM: what the part's Text shows after a host SetValue and a GoToRecord move, with no extension trigger.
    [Test]
    procedure SetValue_GoToRecord_NoTrigger_PartText()
    var
        Row: Record "TP NSV Plain Row";
        Host: TestPage "TP NSV Plain Doc";
        Number: Integer;
    begin
        Initialize();
        Row.DeleteAll();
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
        Observer.Finish();
    end;

    // CLAIM: what the part's Text shows after a host SetValue and a GoToRecord move, with an extension OnModify.
    [Test]
    procedure SetValue_GoToRecord_OnModify_PartText()
    var
        Row: Record "TP NSV OnMod Row";
        Host: TestPage "TP NSV OnMod Doc";
        Number: Integer;
    begin
        Initialize();
        Row.DeleteAll();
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
        Observer.Finish();
    end;

    // CLAIM: what the part's Text shows after a host SetValue and a GoToRecord move, with an extension OnBeforeModify.
    [Test]
    procedure SetValue_GoToRecord_OnBeforeModify_PartText()
    var
        Row: Record "TP NSV BefMod Row";
        Host: TestPage "TP NSV BefMod Doc";
        Number: Integer;
    begin
        Initialize();
        Row.DeleteAll();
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
        Observer.Finish();
    end;

    // CLAIM: what the part's Text shows after a host SetValue and a GoToRecord move, with an extension OnAfterModify.
    [Test]
    procedure SetValue_GoToRecord_OnAfterModify_PartText()
    var
        Row: Record "TP NSV AftMod Row";
        Host: TestPage "TP NSV AftMod Doc";
        Number: Integer;
    begin
        Initialize();
        Row.DeleteAll();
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
        Observer.Finish();
    end;

    // CLAIM: what the part's Text shows after a host SetValue and a GoToRecord move, with an extension OnAfterValidate on the typed field.
    [Test]
    procedure SetValue_GoToRecord_OnAfterValidate_PartText()
    var
        Row: Record "TP NSV Valid Row";
        Host: TestPage "TP NSV Valid Doc";
        Number: Integer;
    begin
        Initialize();
        Row.DeleteAll();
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
        Observer.Finish();
    end;

    local procedure Initialize()
    var
        Row: Record "ALT Universal";
        Number: Integer;
    begin
        Row.DeleteAll();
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
