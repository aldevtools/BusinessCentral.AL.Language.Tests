// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-test-requestpage
// Scope: in-scope
// Fixtures used: LT QCP Log (99633), LT QCP With Query Close (99635), LT QCP Without Query Close (99636)
//
// A [RequestPageHandler] that raises while the request page has an OnQueryClosePage trigger (runner issue 8194, repro by SShadowS).
// Cells: handler mode (SetValue(0D) so the field's OnValidate raises / valid SetValue then Error in the handler /
// asserterror around the failing SetValue inside the handler, then OK / valid SetValue and OK / Cancel) against a request page whose
// OnQueryClosePage answers false, answers true, or that has none. Each test records the error that reaches the asserterror around
// Report.Run (text and code) and the order of the page and report triggers.
//
// Probe: written against a local BC 27.5, 28.5 and 29.0 service tier; every literal asserted below is what those tiers produced.
// BC versions: 27, 28, 29 (identical on all three)

codeunit 99634 "LT QCP Handler Error Tests"
{
    Subtype = Test;

    [Test]
    [HandlerFunctions('WithHandler')]
    procedure HandlerError_ValidateError_QueryCloseFalse() // the handler sets the field to 0D: OnValidate raises
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT QCP Log";
    begin
        Log.Reset('validate-error', false);
        asserterror Report.Run(Report::"LT QCP With Query Close");
        Observer.ObserveError('error');
        Observer.Observe('events', Log.GetEvents());
        Observer.Expect('error|text', 'Validation error for Field: EndingDateField,  Message = ''You must specify an ending date.''');
        Observer.Expect('error|code', 'TestValidation');
        Observer.Expect('events', 'OnOpenPage > handler > OnValidate > OnQueryClosePage:Cancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WithHandler')]
    procedure HandlerError_ValidateError_QueryCloseTrue() // the handler sets the field to 0D: OnValidate raises
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT QCP Log";
    begin
        Log.Reset('validate-error', true);
        asserterror Report.Run(Report::"LT QCP With Query Close");
        Observer.ObserveError('error');
        Observer.Observe('events', Log.GetEvents());
        Observer.Expect('error|text', 'Validation error for Field: EndingDateField,  Message = ''You must specify an ending date.''');
        Observer.Expect('error|code', 'TestValidation');
        Observer.Expect('events', 'OnOpenPage > handler > OnValidate > OnQueryClosePage:Cancel > OnClosePage');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WithoutHandler')]
    procedure HandlerError_ValidateError_NoQueryClose() // the handler sets the field to 0D: OnValidate raises
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT QCP Log";
    begin
        Log.Reset('validate-error', false);
        asserterror Report.Run(Report::"LT QCP Without Query Close");
        Observer.ObserveError('error');
        Observer.Observe('events', Log.GetEvents());
        Observer.Expect('error|text', 'Validation error for Field: EndingDateField,  Message = ''You must specify an ending date.''');
        Observer.Expect('error|code', 'TestValidation');
        Observer.Expect('events', 'OnOpenPage > handler > OnValidate > OnClosePage');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WithHandler')]
    procedure HandlerError_DirectError_QueryCloseFalse() // the handler sets a valid value, then raises Error itself
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT QCP Log";
    begin
        Log.Reset('direct-error', false);
        asserterror Report.Run(Report::"LT QCP With Query Close");
        Observer.ObserveError('error');
        Observer.Observe('events', Log.GetEvents());
        Observer.Expect('error|text', 'Handler failed on purpose.');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('events', 'OnOpenPage > handler > OnValidate > SetValue returned > OnQueryClosePage:Cancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WithHandler')]
    procedure HandlerError_DirectError_QueryCloseTrue() // the handler sets a valid value, then raises Error itself
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT QCP Log";
    begin
        Log.Reset('direct-error', true);
        asserterror Report.Run(Report::"LT QCP With Query Close");
        Observer.ObserveError('error');
        Observer.Observe('events', Log.GetEvents());
        Observer.Expect('error|text', 'Handler failed on purpose.');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('events', 'OnOpenPage > handler > OnValidate > SetValue returned > OnQueryClosePage:Cancel > OnClosePage');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WithoutHandler')]
    procedure HandlerError_DirectError_NoQueryClose() // the handler sets a valid value, then raises Error itself
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT QCP Log";
    begin
        Log.Reset('direct-error', false);
        asserterror Report.Run(Report::"LT QCP Without Query Close");
        Observer.ObserveError('error');
        Observer.Observe('events', Log.GetEvents());
        Observer.Expect('error|text', 'Handler failed on purpose.');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('events', 'OnOpenPage > handler > OnValidate > SetValue returned > OnClosePage');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WithHandler')]
    procedure HandlerError_CaughtThenOk_QueryCloseFalse() // asserterror around the failing SetValue inside the handler, then a valid SetValue and OK
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT QCP Log";
    begin
        Log.Reset('caught-then-ok', false);
        Report.Run(Report::"LT QCP With Query Close");
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('events', Log.GetEvents());
        Observer.Expect('error', 'The page cannot be closed at this time.');
        Observer.Expect('events', 'OnOpenPage > handler > OnValidate > caught: Validation error for Field: EndingDateField,  Message = ''You must specify an ending date.'' > OnValidate > SetValue returned > OnQueryClosePage:OK > OK returned > OnQueryClosePage:Cancel > OnPreReport > OnPostReport');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WithHandler')]
    procedure HandlerError_CaughtThenOk_QueryCloseTrue() // asserterror around the failing SetValue inside the handler, then a valid SetValue and OK
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT QCP Log";
    begin
        Log.Reset('caught-then-ok', true);
        Report.Run(Report::"LT QCP With Query Close");
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('events', Log.GetEvents());
        Observer.Expect('error', '');
        Observer.Expect('events', 'OnOpenPage > handler > OnValidate > caught: Validation error for Field: EndingDateField,  Message = ''You must specify an ending date.'' > OnValidate > SetValue returned > OnQueryClosePage:OK > OnClosePage > OK returned > OnPreReport > OnPostReport');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WithoutHandler')]
    procedure HandlerError_CaughtThenOk_NoQueryClose() // asserterror around the failing SetValue inside the handler, then a valid SetValue and OK
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT QCP Log";
    begin
        Log.Reset('caught-then-ok', false);
        Report.Run(Report::"LT QCP Without Query Close");
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('events', Log.GetEvents());
        Observer.Expect('error', '');
        Observer.Expect('events', 'OnOpenPage > handler > OnValidate > caught: Validation error for Field: EndingDateField,  Message = ''You must specify an ending date.'' > OnValidate > SetValue returned > OnClosePage > OK returned > OnPreReport > OnPostReport');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WithHandler')]
    procedure HandlerError_ValidOk_QueryCloseFalse() // control: valid SetValue, then OK
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT QCP Log";
    begin
        Log.Reset('valid', false);
        Report.Run(Report::"LT QCP With Query Close");
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('events', Log.GetEvents());
        Observer.Expect('error', 'The page cannot be closed at this time.');
        Observer.Expect('events', 'OnOpenPage > handler > OnValidate > SetValue returned > OnQueryClosePage:OK > OK returned > OnQueryClosePage:Cancel > OnPreReport > OnPostReport');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WithHandler')]
    procedure HandlerError_ValidOk_QueryCloseTrue() // control: valid SetValue, then OK
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT QCP Log";
    begin
        Log.Reset('valid', true);
        Report.Run(Report::"LT QCP With Query Close");
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('events', Log.GetEvents());
        Observer.Expect('error', '');
        Observer.Expect('events', 'OnOpenPage > handler > OnValidate > SetValue returned > OnQueryClosePage:OK > OnClosePage > OK returned > OnPreReport > OnPostReport');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WithoutHandler')]
    procedure HandlerError_ValidOk_NoQueryClose() // control: valid SetValue, then OK
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT QCP Log";
    begin
        Log.Reset('valid', false);
        Report.Run(Report::"LT QCP Without Query Close");
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('events', Log.GetEvents());
        Observer.Expect('error', '');
        Observer.Expect('events', 'OnOpenPage > handler > OnValidate > SetValue returned > OnClosePage > OK returned > OnPreReport > OnPostReport');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WithHandler')]
    procedure HandlerError_Cancel_QueryCloseFalse() // control: the handler presses Cancel
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT QCP Log";
    begin
        Log.Reset('cancel', false);
        Report.Run(Report::"LT QCP With Query Close");
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('events', Log.GetEvents());
        Observer.Expect('error', 'The page cannot be closed at this time.');
        Observer.Expect('events', 'OnOpenPage > handler > OnQueryClosePage:Cancel > Cancel returned > OnQueryClosePage:Cancel > OnPreReport > OnPostReport');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WithHandler')]
    procedure HandlerError_Cancel_QueryCloseTrue() // control: the handler presses Cancel
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT QCP Log";
    begin
        Log.Reset('cancel', true);
        Report.Run(Report::"LT QCP With Query Close");
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('events', Log.GetEvents());
        Observer.Expect('error', '');
        Observer.Expect('events', 'OnOpenPage > handler > OnQueryClosePage:Cancel > OnClosePage > Cancel returned');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WithoutHandler')]
    procedure HandlerError_Cancel_NoQueryClose() // control: the handler presses Cancel
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT QCP Log";
    begin
        Log.Reset('cancel', false);
        Report.Run(Report::"LT QCP Without Query Close");
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('events', Log.GetEvents());
        Observer.Expect('error', '');
        Observer.Expect('events', 'OnOpenPage > handler > OnClosePage > Cancel returned');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure WithHandler(var RP: TestRequestPage "LT QCP With Query Close")
    var
        Log: Codeunit "LT QCP Log";
    begin
        Log.Add('handler');
        case Log.Mode() of
            'validate-error':
                begin
                    RP.EndingDateField.SetValue(0D);
                    Log.Add('SetValue returned');
                    RP.OK().Invoke();
                    Log.Add('OK returned');
                end;
            'direct-error':
                begin
                    RP.EndingDateField.SetValue(DMY2Date(1, 1, 2026));
                    Log.Add('SetValue returned');
                    Error('Handler failed on purpose.');
                end;
            'caught-then-ok':
                begin
                    asserterror RP.EndingDateField.SetValue(0D);
                    Log.Add('caught: ' + GetLastErrorText());
                    ClearLastError();
                    RP.EndingDateField.SetValue(DMY2Date(1, 1, 2026));
                    Log.Add('SetValue returned');
                    RP.OK().Invoke();
                    Log.Add('OK returned');
                end;
            'valid':
                begin
                    RP.EndingDateField.SetValue(DMY2Date(1, 1, 2026));
                    Log.Add('SetValue returned');
                    RP.OK().Invoke();
                    Log.Add('OK returned');
                end;
            'cancel':
                begin
                    RP.Cancel().Invoke();
                    Log.Add('Cancel returned');
                end;
        end;
    end;

    [RequestPageHandler]
    procedure WithoutHandler(var RP: TestRequestPage "LT QCP Without Query Close")
    var
        Log: Codeunit "LT QCP Log";
    begin
        Log.Add('handler');
        case Log.Mode() of
            'validate-error':
                begin
                    RP.EndingDateField.SetValue(0D);
                    Log.Add('SetValue returned');
                    RP.OK().Invoke();
                    Log.Add('OK returned');
                end;
            'direct-error':
                begin
                    RP.EndingDateField.SetValue(DMY2Date(1, 1, 2026));
                    Log.Add('SetValue returned');
                    Error('Handler failed on purpose.');
                end;
            'caught-then-ok':
                begin
                    asserterror RP.EndingDateField.SetValue(0D);
                    Log.Add('caught: ' + GetLastErrorText());
                    ClearLastError();
                    RP.EndingDateField.SetValue(DMY2Date(1, 1, 2026));
                    Log.Add('SetValue returned');
                    RP.OK().Invoke();
                    Log.Add('OK returned');
                end;
            'valid':
                begin
                    RP.EndingDateField.SetValue(DMY2Date(1, 1, 2026));
                    Log.Add('SetValue returned');
                    RP.OK().Invoke();
                    Log.Add('OK returned');
                end;
            'cancel':
                begin
                    RP.Cancel().Invoke();
                    Log.Add('Cancel returned');
                end;
        end;
    end;
}
