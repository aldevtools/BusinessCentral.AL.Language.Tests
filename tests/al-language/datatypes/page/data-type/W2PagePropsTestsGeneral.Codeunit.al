// Probe: Page.SetTableView(Rec) with a filtered, positioned record, SetRecord, Page.RunModal(Id, Rec), a sorted view, and CurrPage.PromptMode set to Prompt, Content and Generate in OnOpenPage.
// Settles: md:283 (SetTableView keeps the view and drops the position; PromptMode modes). The LookupMode / new-row line half is pinned already.

codeunit 57057 "W2 Page Props Tests General"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        HandlerRows: Text;
        HandlerCurrent: Text;

    // ---- PromptMode ----

    [Test]
    [HandlerFunctions('PromptHandler')]
    procedure PromptMode_Prompt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunPrompt(Observer, 0);
        Observer.Expect('run|ok', 'Yes');
        Observer.Expect('log', 'OnOpenPage(before=None);OnOpenPage(after=Prompt);PromptField readable;OutField readable;Generate.Visible=Yes;Generate.Enabled=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PromptHandler')]
    procedure PromptMode_Content()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunPrompt(Observer, 1);
        Observer.Expect('run|ok', 'Yes');
        Observer.Expect('log', 'OnOpenPage(before=None);OnOpenPage(after=Content);PromptField readable;OutField readable;Generate.Visible=Yes;Generate.Enabled=Yes;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PromptHandler')]
    procedure PromptMode_Generate()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunPrompt(Observer, 2);
        Observer.Expect('run|ok', 'Yes');
        Observer.Expect('log', 'OnOpenPage(before=None);OnOpenPage(after=Generate);PromptField readable;OutField readable;Generate.Visible=Yes;Generate.Enabled=Yes;');
        Observer.Verify();
    end;

    local procedure RunPrompt(var Observer: Codeunit "Probe Observer"; Mode: Integer)
    var
        Log: Codeunit "W2 Page Props Log";
        Pg: Page "W2 Prompt Page";
        Ok: Boolean;
    begin
        Log.Take();
        Pg.SetMode(Mode);
        Ok := RunPromptPage(Pg);
        Observer.Observe('run|ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('run');
        Observer.Observe('log', Log.Take());
    end;

    [ModalPageHandler]
    procedure PromptHandler(var Pg: TestPage "W2 Prompt Page")
    var
        Log: Codeunit "W2 Page Props Log";
        Seen: Boolean;
        Value: Text;
    begin
        if ReadPrompt(Pg, Value) then
            Log.Add('PromptField readable')
        else
            Log.Add('PromptField error: ' + GetLastErrorText());
        if ReadOut(Pg, Value) then
            Log.Add('OutField readable')
        else
            Log.Add('OutField error: ' + GetLastErrorText());
        if GenerateVisible(Pg, Seen) then
            Log.Add('Generate.Visible=' + Format(Seen))
        else
            Log.Add('Generate.Visible error: ' + GetLastErrorText());
        if GenerateEnabled(Pg, Seen) then
            Log.Add('Generate.Enabled=' + Format(Seen))
        else
            Log.Add('Generate.Enabled error: ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure RunPromptPage(var Pg: Page "W2 Prompt Page")
    begin
        Pg.RunModal();
    end;

    [TryFunction]
    local procedure ReadPrompt(var Pg: TestPage "W2 Prompt Page"; var Value: Text)
    begin
        Value := Pg.PromptField.Value();
    end;

    [TryFunction]
    local procedure ReadOut(var Pg: TestPage "W2 Prompt Page"; var Value: Text)
    begin
        Value := Pg.OutField.Value();
    end;

    [TryFunction]
    local procedure GenerateVisible(var Pg: TestPage "W2 Prompt Page"; var Result: Boolean)
    begin
        Result := Pg.Generate.Visible();
    end;

    [TryFunction]
    local procedure GenerateEnabled(var Pg: TestPage "W2 Prompt Page"; var Result: Boolean)
    begin
        Result := Pg.Generate.Enabled();
    end;
}
