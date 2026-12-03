// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/dialog/dialog-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC 29 (runtime 16); the facts are measured later
// Facts: Dialog Open / Update / Close in a test (no UI), Confirm / StrMenu / Message with handlers (text the handler receives, returned value) and without handlers, Error with format arguments and ErrorInfo
// BC versions: 29
// Writer Y64 (2026-11-01, Y64_* tests, al-runner issue 6656): Clear(Dialog) of an unopened and an opened dialog, what Update, Close and Open do after it,
//   Clear twice, ClearAll of a SingleInstance codeunit that holds an open Dialog (codeunit 93300, used only by this test codeunit), Clear of a var parameter.

codeunit 71206 "LT P82 Dialog"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        ConfirmAnswer: Boolean;
        MenuAnswer: Integer;

    [StrMenuHandler]
    procedure MenuHandler(Options: Text[1024]; var Choice: Integer; Instruction: Text[1024])
    begin
        Observer.Observe('options', Options);
        Observer.Observe('instruction', Instruction);
        Observer.Observe('default-choice', Format(Choice));
        Choice := MenuAnswer;
    end;

    [Test]
    [HandlerFunctions('MenuHandler')]
    procedure StrMenu_WithHandler_Choice()
    var
        Result: Integer;
    begin
        MenuAnswer := 2;
        Result := StrMenu('First,Second,Third', 3, 'Pick one');
        Observer.Observe('result', Format(Result));
        Observer.Expect('options', 'First,Second,Third');
        Observer.Expect('instruction', 'Pick one');
        Observer.Expect('default-choice', '3');
        Observer.Expect('result', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MenuHandler')]
    procedure StrMenu_WithHandler_Cancel()
    var
        Result: Integer;
    begin
        MenuAnswer := 0;
        Result := StrMenu('First,Second', 1);
        Observer.Observe('result', Format(Result));
        Observer.Expect('options', 'First,Second');
        Observer.Expect('instruction', '');
        Observer.Expect('default-choice', '1');
        Observer.Expect('result', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MenuHandler')]
    procedure StrMenu_OptionsOnly_Defaults()
    var
        Result: Integer;
    begin
        MenuAnswer := 1;
        Result := StrMenu('Only');
        Observer.Observe('result', Format(Result));
        Observer.Expect('options', 'Only');
        Observer.Expect('instruction', '');
        Observer.Expect('default-choice', '1');
        Observer.Expect('result', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MenuHandler')]
    procedure StrMenu_ChoiceOutOfRange_ReturnedAsIs()
    var
        Result: Integer;
    begin
        MenuAnswer := 9;
        Result := StrMenu('A,B', 1, 'x');
        Observer.Observe('result-9', Format(Result));
        MenuAnswer := -1;
        Result := StrMenu('A,B', 1, 'x');
        Observer.Observe('result-minus-1', Format(Result));
        Observer.Expect('options', 'A,B');
        Observer.Expect('instruction', 'x');
        Observer.Expect('default-choice', '1');
        Observer.Expect('result-9', '9');
        Observer.Expect('options', 'A,B');
        Observer.Expect('instruction', 'x');
        Observer.Expect('default-choice', '1');
        Observer.Expect('result-minus-1', '-1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MenuHandler')]
    procedure StrMenu_EmptyAndEmptyItems()
    var
        Result: Integer;
    begin
        MenuAnswer := 1;
        Result := StrMenu('', 0, '');
        Observer.Observe('empty-result', Format(Result));
        Result := StrMenu(',,A,,', 2, 'items');
        Observer.Observe('empty-items-result', Format(Result));
        Observer.Expect('options', '');
        Observer.Expect('instruction', '');
        Observer.Expect('default-choice', '0');
        Observer.Expect('empty-result', '1');
        Observer.Expect('options', ',,A,,');
        Observer.Expect('instruction', 'items');
        Observer.Expect('default-choice', '2');
        Observer.Expect('empty-items-result', '1');
        Observer.Verify();
    end;

    [Test]
    procedure StrMenu_WithoutHandler()
    var
        Pick: Integer;
    begin
        asserterror Pick := StrMenu('A,B', 1, 'Instr');
        Observer.ObserveError('strmenu');
        Observer.Expect('strmenu|text', 'Unhandled UI: StrMenu A,B');
        Observer.Expect('strmenu|code', 'MissingUIHandler');
        Observer.Verify();
    end;
}

// Reporter shape of al-runner issue 6656: a SingleInstance status dialog with a Reset that clears the Dialog. Used only by test codeunit 71206.
codeunit 93300 "LT Y64 Status Dialog"
{
    SingleInstance = true;

    var
        IsOpen: Boolean;
        Window: Dialog;

    procedure Open()
    begin
        IsOpen := true;
        Window.Open('#1####');
    end;

    procedure Reset()
    begin
        Clear(IsOpen);
        Clear(Window);
    end;

    procedure ResetAll()
    begin
        ClearAll();
    end;

    procedure ResetVar()
    begin
        ClearDialog(Window);
        Clear(IsOpen);
    end;

    local procedure ClearDialog(var Dlg: Dialog)
    begin
        Clear(Dlg);
    end;

    procedure State(): Text
    begin
        exit('IsOpen=' + Format(IsOpen));
    end;

    procedure TryUpdate(): Text
    begin
        ClearLastError();
        if DoUpdate() then
            exit('ok');
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure DoUpdate()
    begin
        Window.Update(1, 'x');
    end;
}
