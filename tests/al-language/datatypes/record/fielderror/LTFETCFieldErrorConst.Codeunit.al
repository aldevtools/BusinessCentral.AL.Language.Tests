// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-fielderror-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained table 74854 and codeunit 74855
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// RISKY: TextConst variables may not compile in the Cloud app, and FieldError(Field, TextConst) may be ambiguous (own file so a compile failure drops only this file).
// Facts: GetLastErrorText(true) against GetLastErrorText(false) and GetLastErrorCode for FieldError(Field, TextConst) on a filled and a blank field.
// BC versions: 29 (27 and 28 by CI)

table 74854 "LT FETC Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Name; Text[30]) { }
    }

    keys { key(PK; Code) { Clustered = true; } }
}

codeunit 74855 "LT FETC FieldError Const"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        MsgConst: TextConst ENU = 'text const message';

    local procedure Forms(Name: Text; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe(Name + '_true', GetLastErrorText(true));
        Observer.Observe(Name + '_false', GetLastErrorText(false));
        Observer.Observe(Name + '_code', GetLastErrorCode());
        ClearLastError();
    end;

    [Test]
    procedure FieldErrorTextConst_FilledAndBlank_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FETC Row";
    begin
        Row.Code := 'TC1';
        Row.Name := 'Actual';
        asserterror Row.FieldError(Name, MsgConst);
        Forms('filled', Observer);
        Row.Name := '';
        asserterror Row.FieldError(Name, MsgConst);
        Forms('blank', Observer);
        Observer.Expect('filled_true', 'FieldError on field LT FETC Row.Name, message: text const message');
        Observer.Expect('filled_false', 'Name text const message in LT FETC Row Code=''TC1''.');
        Observer.Expect('filled_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('blank_true', 'FieldError on field LT FETC Row.Name, message: text const message');
        Observer.Expect('blank_false', 'Name text const message in LT FETC Row Code=''TC1''.');
        Observer.Expect('blank_code', 'NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    local procedure Collectible(Msg: Text): ErrorInfo
    begin
        exit(ErrorInfo.Create(Msg, true));
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    [TryFunction]
    local procedure ScopeFieldError(var Log: Text)
    var
        Row: Record "ALT Shape 01";
        Errs: List of [ErrorInfo];
        Info: ErrorInfo;
    begin
        Row.Id := 1;
        Row.Name := 'abc';
        Info := Collectible('field problem');
        Row.FieldError(Name, Info);
        Log += 'afterFieldError has=' + Format(HasCollectedErrors()) + ';';
        Errs := GetCollectedErrors(true);
        Log += 'count=' + Format(Errs.Count()) + ';';
        Log += 'afterGetTrue has=' + Format(HasCollectedErrors()) + ';';
    end;

    local procedure Result(Ok: Boolean; Log: Text): Text
    begin
        if Ok then
            exit('ok ' + Log);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode() + ' ' + Log);
    end;

    [Test]
    procedure FieldError_WithErrorInfo_GetCollectedTrue_ThenHas()
    var
        Observer: Codeunit "Probe Observer";
        Log: Text;
    begin
        Observer.Observe('scope', Result(ScopeFieldError(Log), Log));
        Observer.Observe('outsideHas', Format(HasCollectedErrors()));
        Observer.Expect('scope', 'ok afterFieldError has=Yes;count=1;afterGetTrue has=No;');
        Observer.Expect('outsideHas', 'Yes');
        Observer.Verify();
    end;
}
