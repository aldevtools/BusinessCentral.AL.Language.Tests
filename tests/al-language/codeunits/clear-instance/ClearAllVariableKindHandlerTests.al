// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); "CTY Row", "CTY Page" and "CTY Report" of ClearAllVariableObjects.al;
//   the "CTZ ..." objects of ClearAllVariableKindObjects.al
// Probe: written against BC 28.5 (al-runner issue 11920), observed first, then asserted. BC versions: 27, 28, 29
// Facts: ClearAll() in a ConfirmHandler, MessageHandler, StrMenuHandler or ModalPageHandler of a Test codeunit does to a
//   codeunit that it holds what it does in the test method: the temporary rows stay, the Integer is 0.
// Not measured: the other kinds of handler functions.

codeunit 62689 "CTZ Handler Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Store: Codeunit "CTZ Row Store";

    [Test]
    [HandlerFunctions('ClearsInConfirm')]
    procedure HeldConfirm()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Store);
        Store.UseIt(0);
        O.Observe('before', Store.State());
        if Confirm('q') then;
        O.Observe('after', Store.State());
        O.Expect('before', 'rows=2 num=7');
        O.Expect('after', 'rows=2 num=0');
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('ClearsInMessage')]
    procedure HeldMessage()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Store);
        Store.UseIt(0);
        O.Observe('before', Store.State());
        Message('m');
        O.Observe('after', Store.State());
        O.Expect('before', 'rows=2 num=7');
        O.Expect('after', 'rows=2 num=0');
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('ClearsInMenu')]
    procedure HeldStrMenu()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Store);
        Store.UseIt(0);
        O.Observe('before', Store.State());
        if StrMenu('a,b') = 1 then;
        O.Observe('after', Store.State());
        O.Expect('before', 'rows=2 num=7');
        O.Expect('after', 'rows=2 num=0');
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('ClearsInModalPage')]
    procedure HeldModalPage()
    var
        O: Codeunit "Probe Observer";
    begin
        Clear(Store);
        Store.UseIt(0);
        O.Observe('before', Store.State());
        Page.RunModal(Page::"CTY Page");
        O.Observe('after', Store.State());
        O.Expect('before', 'rows=2 num=7');
        O.Expect('after', 'rows=2 num=0');
        O.Verify();
    end;

    [ConfirmHandler]
    procedure ClearsInConfirm(Question: Text[1024]; var Reply: Boolean)
    begin
        ClearAll();
        Reply := true;
    end;

    [MessageHandler]
    procedure ClearsInMessage(Message: Text[1024])
    begin
        ClearAll();
    end;

    [StrMenuHandler]
    procedure ClearsInMenu(Options: Text[1024]; var Choice: Integer; Instruction: Text[1024])
    begin
        ClearAll();
        Choice := 1;
    end;

    [ModalPageHandler]
    procedure ClearsInModalPage(var CTYPage: TestPage "CTY Page")
    begin
        ClearAll();
    end;
}
