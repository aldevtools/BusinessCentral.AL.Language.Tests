// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-getlasterrortext-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 94750-94774
// Probe: al-runner issue 10599. Observed on BC 28.5 (Linux container).
// Facts: An ErrorInfo handed back by GetCollectedErrors and passed to Record.FieldError, FieldRef.FieldError and Error.
// BC versions: 27, 28, 29

enum 94754 "LT EXR Color"
{
    value(0; Red) { }
    value(1; Green) { }
}

table 94755 "LT EXR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Kind; Option) { OptionMembers = First,Second; }
        field(5; Color; Enum "LT EXR Color") { }
    }

    keys { key(PK; Code) { Clustered = true; } }
}

codeunit 94771 "LT EXR Collected Info"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    // CLAIM: An ErrorInfo that GetCollectedErrors returns after Record.FieldError(Field, ErrorInfo) can be passed to Record.FieldError, FieldRef.FieldError and Error.
    [Test]
    procedure CollectedByFieldError_ShortMessage_PassedOn()
    var
        Info: ErrorInfo;
    begin
        Clear(Observer);
        Info := Collected('fe', 'short msg');
        Observer.Observe('fe_short_message', Info.Message);
        Pass(Info, 'fe_short');
        Observer.Expect('fe_short_message', 'Name short msg in LT EXR Row Code=''R1''.');
        Observer.Expect('fe_short_record', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name Name short msg in LT EXR Row Code=''R1''. in LT EXR Row Code=''R1''.');
        Observer.Expect('fe_short_fieldref', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name Name short msg in LT EXR Row Code=''R1''. in LT EXR Row Code=''R1''.');
        Observer.Expect('fe_short_error', 'Dialog | This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId. | Name short msg in LT EXR Row Code=''R1''.');
        Observer.Verify();
    end;





    // CLAIM: An ErrorInfo that GetCollectedErrors returns after Record.FieldError(Field, ErrorInfo) can be passed to Record.FieldError, FieldRef.FieldError and Error.
    [Test]
    procedure CollectedByFieldError_EmptyMessage_PassedOn()
    var
        Info: ErrorInfo;
    begin
        Clear(Observer);
        Info := Collected('fe', '');
        Observer.Observe('fe_empty_message', Info.Message);
        Pass(Info, 'fe_empty');
        Observer.Expect('fe_empty_message', 'Name must not be Actual in LT EXR Row Code=''R1''.');
        Observer.Expect('fe_empty_record', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name Name must not be Actual in LT EXR Row Code=''R1''. in LT EXR Row Code=''R1''.');
        Observer.Expect('fe_empty_fieldref', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name Name must not be Actual in LT EXR Row Code=''R1''. in LT EXR Row Code=''R1''.');
        Observer.Expect('fe_empty_error', 'Dialog | This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId. | Name must not be Actual in LT EXR Row Code=''R1''.');
        Observer.Verify();
    end;





    // CLAIM: An ErrorInfo that GetCollectedErrors returns after Record.FieldError(Field, ErrorInfo) can be passed to Record.FieldError, FieldRef.FieldError and Error.
    [Test]
    procedure CollectedByFieldError_LineBreak_PassedOn()
    var
        Info: ErrorInfo;
    begin
        Clear(Observer);
        Info := Collected('fe', Brk());
        Observer.Observe('fe_break_message', Info.Message);
        Pass(Info, 'fe_break');
        Observer.Expect('fe_break_message', 'Name line one\nline two in LT EXR Row Code=''R1''.');
        Observer.Expect('fe_break_record', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name Name line one\nline two in LT EXR Row Code=''R1''. in LT EXR Row Code=''R1''.');
        Observer.Expect('fe_break_fieldref', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name Name line one\nline two in LT EXR Row Code=''R1''. in LT EXR Row Code=''R1''.');
        Observer.Expect('fe_break_error', 'Dialog | This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId. | Name line one\nline two in LT EXR Row Code=''R1''.');
        Observer.Verify();
    end;





    // CLAIM: An ErrorInfo that GetCollectedErrors returns after Record.TestField(Field, ErrorInfo) can be passed to Record.FieldError, FieldRef.FieldError and Error.
    [Test]
    procedure CollectedByTestField_ShortMessage_PassedOn()
    var
        Info: ErrorInfo;
    begin
        Clear(Observer);
        Info := Collected('tf', 'short msg');
        Observer.Observe('tf_short_message', Info.Message);
        Pass(Info, 'tf_short');
        Observer.Expect('tf_short_message', 'short msg');
        Observer.Expect('tf_short_record', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name short msg in LT EXR Row Code=''R1''.');
        Observer.Expect('tf_short_fieldref', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name short msg in LT EXR Row Code=''R1''.');
        Observer.Expect('tf_short_error', 'Dialog | This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId. | short msg');
        Observer.Verify();
    end;





    // CLAIM: An ErrorInfo that GetCollectedErrors returns after Record.TestField(Field, ErrorInfo) can be passed to Record.FieldError, FieldRef.FieldError and Error.
    [Test]
    procedure CollectedByTestField_EmptyMessage_PassedOn()
    var
        Info: ErrorInfo;
    begin
        Clear(Observer);
        Info := Collected('tf', '');
        Observer.Observe('tf_empty_message', Info.Message);
        Pass(Info, 'tf_empty');
        Observer.Expect('tf_empty_message', 'Name must have a value in LT EXR Row: Code=R1. It cannot be zero or empty.');
        Observer.Expect('tf_empty_record', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name Name must have a value in LT EXR Row: Code=R1. It cannot be zero or empty. in LT EXR Row Code=''R1''.');
        Observer.Expect('tf_empty_fieldref', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name Name must have a value in LT EXR Row: Code=R1. It cannot be zero or empty. in LT EXR Row Code=''R1''.');
        Observer.Expect('tf_empty_error', 'Dialog | This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId. | Name must have a value in LT EXR Row: Code=R1. It cannot be zero or empty.');
        Observer.Verify();
    end;





    // CLAIM: An ErrorInfo that GetCollectedErrors returns after Record.TestField(Field, ErrorInfo) can be passed to Record.FieldError, FieldRef.FieldError and Error.
    [Test]
    procedure CollectedByTestField_LineBreak_PassedOn()
    var
        Info: ErrorInfo;
    begin
        Clear(Observer);
        Info := Collected('tf', Brk());
        Observer.Observe('tf_break_message', Info.Message);
        Pass(Info, 'tf_break');
        Observer.Expect('tf_break_message', 'line one\nline two');
        Observer.Expect('tf_break_record', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name line one\nline two in LT EXR Row Code=''R1''.');
        Observer.Expect('tf_break_fieldref', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name line one\nline two in LT EXR Row Code=''R1''.');
        Observer.Expect('tf_break_error', 'Dialog | This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId. | line one\nline two');
        Observer.Verify();
    end;





    // CLAIM: An ErrorInfo that GetCollectedErrors returns after Error(ErrorInfo) can be passed to Record.FieldError, FieldRef.FieldError and Error.
    [Test]
    procedure CollectedByError_ShortMessage_PassedOn()
    var
        Info: ErrorInfo;
    begin
        Clear(Observer);
        Info := Collected('err', 'short msg');
        Observer.Observe('err_short_message', Info.Message);
        Pass(Info, 'err_short');
        Observer.Expect('err_short_message', 'short msg');
        Observer.Expect('err_short_record', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name short msg in LT EXR Row Code=''R1''.');
        Observer.Expect('err_short_fieldref', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name short msg in LT EXR Row Code=''R1''.');
        Observer.Expect('err_short_error', 'Dialog | This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId. | short msg');
        Observer.Verify();
    end;





    // CLAIM: An ErrorInfo that GetCollectedErrors returns after Error(ErrorInfo) can be passed to Record.FieldError, FieldRef.FieldError and Error.
    [Test]
    procedure CollectedByError_EmptyMessage_PassedOn()
    var
        Info: ErrorInfo;
    begin
        Clear(Observer);
        Info := Collected('err', '');
        Observer.Observe('err_empty_message', Info.Message);
        Pass(Info, 'err_empty');
        Observer.Expect('err_empty_message', '');
        Observer.Expect('err_empty_record', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Name | Name must not be Actual in LT EXR Row Code=''R1''.');
        Observer.Expect('err_empty_fieldref', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Name | Name must not be Actual in LT EXR Row Code=''R1''.');
        Observer.Expect('err_empty_error', 'Dialog |  | ');
        Observer.Verify();
    end;





    // CLAIM: An ErrorInfo that GetCollectedErrors returns after Error(ErrorInfo) can be passed to Record.FieldError, FieldRef.FieldError and Error.
    [Test]
    procedure CollectedByError_LineBreak_PassedOn()
    var
        Info: ErrorInfo;
    begin
        Clear(Observer);
        Info := Collected('err', Brk());
        Observer.Observe('err_break_message', Info.Message);
        Pass(Info, 'err_break');
        Observer.Expect('err_break_message', 'line one\nline two');
        Observer.Expect('err_break_record', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name line one\nline two in LT EXR Row Code=''R1''.');
        Observer.Expect('err_break_fieldref', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name line one\nline two in LT EXR Row Code=''R1''.');
        Observer.Expect('err_break_error', 'Dialog | This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId. | line one\nline two');
        Observer.Verify();
    end;





    // CLAIM: The flag text follows the Message the collected copy holds when it is passed on.
    [Test]
    procedure CollectedCopy_MessageResetEmpty_PassedOn()
    var
        Info: ErrorInfo;
    begin
        Clear(Observer);
        Info := Collected('fe', 'short msg');
        Info.Message := '';
        Observer.Observe('fe_empty_reset_message', Info.Message);
        Pass(Info, 'fe_empty_reset');
        Info := Collected('tf', 'short msg');
        Info.Message := '';
        Observer.Observe('tf_empty_reset_message', Info.Message);
        Pass(Info, 'tf_empty_reset');
        Info := Collected('err', 'short msg');
        Info.Message := '';
        Observer.Observe('err_empty_reset_message', Info.Message);
        Pass(Info, 'err_empty_reset');
        Observer.Expect('fe_empty_reset_message', '');
        Observer.Expect('fe_empty_reset_record', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Name | Name must not be Actual in LT EXR Row Code=''R1''.');
        Observer.Expect('fe_empty_reset_fieldref', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Name | Name must not be Actual in LT EXR Row Code=''R1''.');
        Observer.Expect('fe_empty_reset_error', 'Dialog |  | ');
        Observer.Expect('tf_empty_reset_message', '');
        Observer.Expect('tf_empty_reset_record', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Name | Name must not be Actual in LT EXR Row Code=''R1''.');
        Observer.Expect('tf_empty_reset_fieldref', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Name | Name must not be Actual in LT EXR Row Code=''R1''.');
        Observer.Expect('tf_empty_reset_error', 'Dialog |  | ');
        Observer.Expect('err_empty_reset_message', '');
        Observer.Expect('err_empty_reset_record', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Name | Name must not be Actual in LT EXR Row Code=''R1''.');
        Observer.Expect('err_empty_reset_fieldref', 'NCLCSRTS:TableErrorStr | FieldError for incorrect value of LT EXR Row.Name | Name must not be Actual in LT EXR Row Code=''R1''.');
        Observer.Expect('err_empty_reset_error', 'Dialog |  | ');
        Observer.Verify();
    end;





    // CLAIM: The flag text follows the Message the collected copy holds when it is passed on.
    [Test]
    procedure CollectedCopy_MessageResetLineBreak_PassedOn()
    var
        Info: ErrorInfo;
    begin
        Clear(Observer);
        Info := Collected('fe', 'short msg');
        Info.Message := Brk();
        Observer.Observe('fe_break_reset_message', Info.Message);
        Pass(Info, 'fe_break_reset');
        Info := Collected('tf', 'short msg');
        Info.Message := Brk();
        Observer.Observe('tf_break_reset_message', Info.Message);
        Pass(Info, 'tf_break_reset');
        Info := Collected('err', 'short msg');
        Info.Message := Brk();
        Observer.Observe('err_break_reset_message', Info.Message);
        Pass(Info, 'err_break_reset');
        Observer.Expect('fe_break_reset_message', 'line one\nline two');
        Observer.Expect('fe_break_reset_record', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name line one\nline two in LT EXR Row Code=''R1''.');
        Observer.Expect('fe_break_reset_fieldref', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name line one\nline two in LT EXR Row Code=''R1''.');
        Observer.Expect('fe_break_reset_error', 'Dialog | This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId. | line one\nline two');
        Observer.Expect('tf_break_reset_message', 'line one\nline two');
        Observer.Expect('tf_break_reset_record', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name line one\nline two in LT EXR Row Code=''R1''.');
        Observer.Expect('tf_break_reset_fieldref', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name line one\nline two in LT EXR Row Code=''R1''.');
        Observer.Expect('tf_break_reset_error', 'Dialog | This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId. | line one\nline two');
        Observer.Expect('err_break_reset_message', 'line one\nline two');
        Observer.Expect('err_break_reset_record', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name line one\nline two in LT EXR Row Code=''R1''.');
        Observer.Expect('err_break_reset_fieldref', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name | Name line one\nline two in LT EXR Row Code=''R1''.');
        Observer.Expect('err_break_reset_error', 'Dialog | This message had personal data removed. The original may still be in transient telemetry. Find it using the transientTelemetryId. | line one\nline two');
        Observer.Verify();
    end;





    // CLAIM: A FieldError with a text and a TestField without an ErrorInfo raise inside an ErrorBehavior(Collect) procedure and are not collected.
    [Test]
    procedure PlainFieldErrorAndTestField_AreNotCollected()
    var
        Ok: Boolean;
    begin
        Clear(Observer);
        Ok := TryCollected('pfe');
        Rec('fielderror', Ok, '');
        Ok := TryCollected('ptf');
        Rec('testfield', Ok, '');
        Observer.Expect('fielderror', 'NCLCSRTS:TableErrorStr | FieldError on field LT EXR Row.Name, message: Use FIELDERROR with a text constant to improve Telemetry details. | Name short msg in LT EXR Row Code=''R1''.');
        Observer.Expect('testfield', 'TestField | Name must have a value in LT EXR Row: <redacted>. It cannot be zero or empty. | Name must have a value in LT EXR Row: Code=R1. It cannot be zero or empty.');
        Observer.Verify();
    end;





    local procedure Brk(): Text
    var
        Lf: Text[1];
    begin
        Lf[1] := 10;
        exit('line one' + Lf + 'line two');
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure Collected(Src: Text; Msg: Text) Result: ErrorInfo
    var
        Row: Record "LT EXR Row";
        Errors: List of [ErrorInfo];
    begin
        ClearCollectedErrors();
        Row.Code := 'R1';
        Row.Name := 'Actual';
        case Src of
            'fe':
                Row.FieldError(Name, ErrorInfo.Create(Msg, true));
            'tf':
                begin
                    Row.Name := '';
                    Row.TestField(Name, ErrorInfo.Create(Msg, true));
                end;
            'err':
                Error(ErrorInfo.Create(Msg, true));
            'pfe':
                Row.FieldError(Name, Msg);
            'ptf':
                begin
                    Row.Name := '';
                    Row.TestField(Name);
                end;
        end;
        Errors := GetCollectedErrors(true);
        Result := Errors.Get(1);
    end;

    [TryFunction]
    local procedure TryCollected(Src: Text)
    begin
        Collected(Src, 'short msg');
    end;

    local procedure Pass(Info: ErrorInfo; Tag: Text)
    var
        Ok: Boolean;
    begin
        Ok := TryRecord(Info);
        Rec(Tag + '_record', Ok, '');
        Ok := TryFieldRef(Info);
        Rec(Tag + '_fieldref', Ok, '');
        Ok := TryRaise(Info);
        Rec(Tag + '_error', Ok, '');
    end;

    [TryFunction]
    local procedure TryRecord(Info: ErrorInfo)
    var
        Row: Record "LT EXR Row";
    begin
        Row.Code := 'R1';
        Row.Name := 'Actual';
        Row.FieldError(Name, Info);
    end;

    [TryFunction]
    local procedure TryFieldRef(Info: ErrorInfo)
    var
        Row: Record "LT EXR Row";
        R: RecordRef;
        F: FieldRef;
    begin
        Row.Code := 'R1';
        Row.Name := 'Actual';
        R.GetTable(Row);
        F := R.Field(Row.FieldNo(Name));
        F.FieldError(Info);
    end;

    [TryFunction]
    local procedure TryRaise(Info: ErrorInfo)
    begin
        Error(Info);
    end;

    local procedure Rec(N: Text; Ok: Boolean; Info: Text)
    begin
        if Ok then
            Observer.Observe(N, 'ok ' + Info)
        else
            Observer.Observe(N, GetLastErrorCode() + ' | ' + GetLastErrorText(true) + ' | ' + GetLastErrorText());
        ClearLastError();
    end;
}
