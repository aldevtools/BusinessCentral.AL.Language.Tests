// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 54426 "LT FKX XA Date Row" of cross-app fixture A (FkxXaDateRow.al) and its table
//   extension 54136 in cross-app fixture B (FkxXbDateRowExt.al); test codeunit 79454
// local object: none in this app.
// Probe (AL Runner issue 9264, AL Runner pull request 10784): a typed Integer of 0, 1 or 31 written through RR.Field(n) into a Date
//   field that is in a key which another app's table extension declares. FvcIntegerIntoDateKeyPositions.al (corpus pull request 2220)
//   has a key that a table extension of the same app declares.
//   Measured by this pull request's CI run 49480835092 on 27.5, 28.5 and 29.0; the readings are asserted verbatim.
//   Finding: a key that another app declares changes nothing, on a field of the table or on a field the extension adds. Every
//   TryFunction returns false (No) and the field stays blank (''):
//     BC 28.5 and 29.0: 'The format of the Date '<n>' does not match your device's date settings.\\Make sure that the day, month,
//       and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the
//       format 'yyyy-mm-dd'.' (Evaluate:Conversion), <n> the value written
//     BC 27.5 (#else): 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.' (Conversion)
//   Only the text and code lines are version-guarded; 28.5 and 29.0 agree on every reading.
//   Cells, on a fresh RR.Open of the empty table; <key> in brackets:
//     BaseField (xabase): RR.Field(2). A field of app A's table, in a key app B's table extension declares
//     ExtensionField (xbown): RR.Field(54136). A field app B's table extension adds, in a key that extension declares
//   Tests Write_<Cell>_<n>_<Frame>_<Form>: n is the value of the typed Integer X; Frame is TryFunction (Ok := TryAssign(FR, X) or
//   TryValue(FR, X); reading _try) or AssertError (a lone asserterror in the test method); Form is Assign (FR.Value := X) or Value
//   (FR.Value(X)). The reading keys start with <key>_v<n>_<frame>_<form>: |text and |code (ObserveError; 'none' for both when the
//   TryFunction returned true) and _after (Format(FR.Value, 0, 9) after the write).
//   Each cell has six writes: 1 in both frames and both forms, 0 as TryFunction_Assign, 31 as AssertError_Value. The other six
//   crossings of value, frame and form are left out: none of the 316 write cells of corpus pull request 2220 depends on them.
//   KeyList_OtherApp reads how BC lists the keys: _keycount and _key<i> (field names and Active()).
//   Not measured: a key of fields of both apps (AL does not mix them); a key with a property or with several fields in another app's
//   extension; extensions of two apps on one table; an extension of a Microsoft table; routes through RR.KeyIndex; stored rows and
//   other current keys.
// BC versions: 27, 28, 29 by CI
codeunit 79454 "LT FKX Other App Key Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: the table starts empty.
    local procedure Initialize()
    var
        XaRow: Record "LT FKX XA Date Row";
    begin
        XaRow.DeleteAll();
    end;

    [TryFunction]
    local procedure TryAssign(var FR: FieldRef; X: Integer)
    begin
        FR.Value := X;
    end;

    [TryFunction]
    local procedure TryValue(var FR: FieldRef; X: Integer)
    begin
        FR.Value(X);
    end;

    local procedure ObserveTry(var Observer: Codeunit "Probe Observer"; Cell: Text; Ok: Boolean)
    begin
        Observer.Observe(Cell + '_try', Format(Ok));
        if Ok then begin
            Observer.Observe(Cell + '|text', 'none');
            Observer.Observe(Cell + '|code', 'none');
        end else
            Observer.ObserveError(Cell);
    end;

    // Every key RR.KeyIndex(1 .. KeyCount()) lists: its field names and KeyRef.Active().
    local procedure ObserveKeys(var Observer: Codeunit "Probe Observer"; var RR: RecordRef; Cell: Text)
    var
        KR: KeyRef;
        FR: FieldRef;
        i: Integer;
        j: Integer;
        Names: Text;
    begin
        Observer.Observe(Cell + '_keycount', Format(RR.KeyCount()));
        for i := 1 to RR.KeyCount() do begin
            KR := RR.KeyIndex(i);
            Names := '';
            for j := 1 to KR.FieldCount() do begin
                FR := KR.FieldIndex(j);
                if j > 1 then
                    Names += ',';
                Names += FR.Name;
            end;
            Observer.Observe(Cell + '_key' + Format(i), Names + ' active=' + Format(KR.Active()));
        end;
    end;

    // The keys of table "LT FKX XA Date Row" as BC lists them.
    [Test]
    procedure KeyList_OtherApp()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKX XA Date Row");
        ObserveKeys(Observer, RR, 'other');
        Observer.Expect('other_keycount', '4');
        Observer.Expect('other_key1', 'Id active=Yes');
        Observer.Expect('other_key2', 'D2 active=Yes');
        Observer.Expect('other_key3', 'LT FKX XB D active=Yes');
        Observer.Expect('other_key4', '$systemId active=Yes');
        Observer.Verify();
    end;

    // A field of app A's table, in a key app B's table extension declares (RR.Field(2)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_BaseField_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKX XA Date Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'xabase_v0_tryfn_assign', Ok);
        Observer.Observe('xabase_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('xabase_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('xabase_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('xabase_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('xabase_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('xabase_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('xabase_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // A field of app A's table, in a key app B's table extension declares (RR.Field(2)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_BaseField_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX XA Date Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'xabase_v1_tryfn_assign', Ok);
        Observer.Observe('xabase_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('xabase_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('xabase_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('xabase_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('xabase_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('xabase_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('xabase_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // A field of app A's table, in a key app B's table extension declares (RR.Field(2)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_BaseField_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX XA Date Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'xabase_v1_tryfn_value', Ok);
        Observer.Observe('xabase_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('xabase_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('xabase_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('xabase_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('xabase_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('xabase_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('xabase_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // A field of app A's table, in a key app B's table extension declares (RR.Field(2)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_BaseField_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX XA Date Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('xabase_v1_aserr_assign');
        Observer.Observe('xabase_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('xabase_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('xabase_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('xabase_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('xabase_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('xabase_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // A field of app A's table, in a key app B's table extension declares (RR.Field(2)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_BaseField_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX XA Date Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('xabase_v1_aserr_value');
        Observer.Observe('xabase_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('xabase_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('xabase_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('xabase_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('xabase_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('xabase_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // A field of app A's table, in a key app B's table extension declares (RR.Field(2)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_BaseField_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX XA Date Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('xabase_v31_aserr_value');
        Observer.Observe('xabase_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('xabase_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('xabase_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('xabase_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('xabase_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('xabase_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // A field app B's table extension adds, in a key that extension declares (RR.Field(54136)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ExtensionField_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKX XA Date Row");
        FR := RR.Field(54136);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'xbown_v0_tryfn_assign', Ok);
        Observer.Observe('xbown_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('xbown_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('xbown_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('xbown_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('xbown_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('xbown_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('xbown_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // A field app B's table extension adds, in a key that extension declares (RR.Field(54136)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ExtensionField_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX XA Date Row");
        FR := RR.Field(54136);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'xbown_v1_tryfn_assign', Ok);
        Observer.Observe('xbown_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('xbown_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('xbown_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('xbown_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('xbown_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('xbown_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('xbown_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // A field app B's table extension adds, in a key that extension declares (RR.Field(54136)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ExtensionField_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX XA Date Row");
        FR := RR.Field(54136);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'xbown_v1_tryfn_value', Ok);
        Observer.Observe('xbown_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('xbown_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('xbown_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('xbown_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('xbown_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('xbown_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('xbown_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // A field app B's table extension adds, in a key that extension declares (RR.Field(54136)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ExtensionField_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX XA Date Row");
        FR := RR.Field(54136);
        asserterror FR.Value := X;
        Observer.ObserveError('xbown_v1_aserr_assign');
        Observer.Observe('xbown_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('xbown_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('xbown_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('xbown_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('xbown_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('xbown_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // A field app B's table extension adds, in a key that extension declares (RR.Field(54136)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ExtensionField_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX XA Date Row");
        FR := RR.Field(54136);
        asserterror FR.Value(X);
        Observer.ObserveError('xbown_v1_aserr_value');
        Observer.Observe('xbown_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('xbown_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('xbown_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('xbown_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('xbown_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('xbown_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // A field app B's table extension adds, in a key that extension declares (RR.Field(54136)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ExtensionField_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX XA Date Row");
        FR := RR.Field(54136);
        asserterror FR.Value(X);
        Observer.ObserveError('xbown_v31_aserr_value');
        Observer.Observe('xbown_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('xbown_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('xbown_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('xbown_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('xbown_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('xbown_v31_aserr_value_after', '');
        Observer.Verify();
    end;
}
