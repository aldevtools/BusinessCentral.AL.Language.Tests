// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
//
// Probe: written against BC 27.5, 28.5 and 29.0; values measured on 28.5.
// Topic: TestPage.Close() in the handler of a Page variable's RunModal of a List with a repeater and no page triggers.
// BC versions: 27, 28, 29
// local object: the List page without triggers is the thing under test (standing rule 2).

table 75324 "PVL Row" { fields { field(1; Id; Integer) { } } keys { key(PK; Id) { Clustered = true; } } }
page 75925 "PVL List"
{
    PageType = List; SourceTable = "PVL Row";
    layout { area(Content) { repeater(R) { field(IdCtl; Rec.Id) { } } } }
}
codeunit 76038 "PVL T"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    [HandlerFunctions('ListClose')]
    procedure PVL_L_repeater_vm_close_empty()
    begin
        Run1();
    end;

    [Test]
    [HandlerFunctions('ListClose')]
    procedure PVL_L_repeater_vm_close_row()
    var
        Row: Record "PVL Row";
    begin
        Row.Id := 1;
        Row.Insert();
        Run1();
    end;

    local procedure Run1()
    var
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := TryVarList();
        Observer.Observe('log', 'ok=' + Format(Ok) + ' code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Observer.Expect('log',
            'ok=No code=TestCodeUnit text=The RunModal procedure could not close the page 75925 as it has already been closed.');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryVarList()
    var
        P: Page "PVL List";
    begin
        P.RunModal();
    end;

    [ModalPageHandler]
    procedure ListClose(var P: TestPage "PVL List")
    begin
        P.Close();
    end;
}
