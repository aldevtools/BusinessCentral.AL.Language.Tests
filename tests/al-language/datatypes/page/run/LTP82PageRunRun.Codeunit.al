// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-run-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT P82 Card (71187), LT P82 List (71188), LT P82 Item (71184), LT P82 Log (71186) from P82Fixtures.al
// Probe: written against BC 29 (runtime 16); the facts are measured later
// Facts: Page.Run / Page.RunModal overloads (number; number and record; number, record and field), the Action returned by RunModal, SetRecord, SetTableView, GetRecord, LookupMode of a Page variable
// BC versions: 29

codeunit 56475 "LT P82 Page Run Run"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT P82 Log";

    local procedure Seed()
    var
        Item: Record "LT P82 Item";
    begin
        Item.DeleteAll();
        Log.Reset();
        Item."No." := 'A';
        Item.Name := 'Alpha';
        Item.Qty := 1;
        Item.Insert();
        Item."No." := 'B';
        Item.Name := 'Beta';
        Item.Qty := 2;
        Item.Insert();
        Item."No." := 'C';
        Item.Name := 'Gamma';
        Item.Qty := 3;
        Item.Insert();
    end;

    [PageHandler]
    procedure CardPlain(var P: TestPage "LT P82 Card")
    begin
        Observer.Observe('plain-no', P.NoCtl.Value());
        Observer.Observe('plain-name', P.NameCtl.Value());
        Observer.Observe('plain-editable', Format(P.Editable()));
    end;

    [PageHandler]
    procedure ListPlain(var P: TestPage "LT P82 List")
    begin
        Observer.Observe('plain-no', P.NoCtl.Value());
        Observer.Observe('plain-rows', Format(P.First()));
    end;

    [Test]
    [HandlerFunctions('CardPlain')]
    procedure Run_NumberAndRecord_Modeless()
    var
        Item: Record "LT P82 Item";
    begin
        Seed();
        Item.Get('B');
        Page.Run(Page::"LT P82 Card", Item);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('plain-no', 'B');
        Observer.Expect('plain-name', 'Beta');
        Observer.Expect('plain-editable', 'Yes');
        Observer.Expect('log', 'OnOpenPage;OnAfterGetRecord(B);OnQueryClosePage(OK);OnClosePage');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardPlain')]
    procedure Run_Number_Modeless()
    begin
        Seed();
        Page.Run(Page::"LT P82 Card");
        Observer.Observe('log', Log.Dump());
        Observer.Expect('plain-no', 'A');
        Observer.Expect('plain-name', 'Alpha');
        Observer.Expect('plain-editable', 'Yes');
        Observer.Expect('log', 'OnOpenPage;OnAfterGetRecord(A);OnQueryClosePage(OK);OnClosePage');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListPlain')]
    procedure Run_NumberRecordField_Modeless()
    var
        Item: Record "LT P82 Item";
    begin
        Seed();
        Item.Get('C');
        Page.Run(Page::"LT P82 List", Item, Item.FieldNo(Qty));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('plain-no', 'C');
        Observer.Expect('plain-rows', 'Yes');
        Observer.Expect('log', 'List OnOpenPage filter=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardPlain')]
    procedure PageVar_Run_AfterSetRecord()
    var
        Item: Record "LT P82 Item";
        Pg: Page "LT P82 Card";
    begin
        Seed();
        Item.Get('A');
        Pg.SetRecord(Item);
        Pg.Run();
        Observer.Observe('log', Log.Dump());
        Observer.Expect('plain-no', 'A');
        Observer.Expect('plain-name', 'Alpha');
        Observer.Expect('plain-editable', 'Yes');
        Observer.Expect('log', 'OnOpenPage;OnAfterGetRecord(A);OnQueryClosePage(OK);OnClosePage');
        Observer.Verify();
    end;
}
