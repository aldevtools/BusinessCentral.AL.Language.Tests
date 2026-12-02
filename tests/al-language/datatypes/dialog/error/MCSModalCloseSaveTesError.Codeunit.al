// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 76700..76706
// local object: the pages need switchable failing OnModifyRecord and OnInsertRecord triggers and no OnQueryClosePage
// Probe (al-runner issue 7400): a ModalPageHandler edits the row and returns; the platform closes the page and saves the row, and the
//   save raises. CemModalHandlerTests.al pins this for a Card and a List that have OnQueryClosePage and an Error() in OnModifyRecord
//   (RunModal fails with the error's text and the code TestWrapped). This file reads the shapes it leaves open: pages without
//   OnQueryClosePage, a TestField error raised through Codeunit.Run of a TableNo codeunit (the report) and directly, a Worksheet, a
//   new row whose OnInsertRecord raises, and a Page variable in LookupMode. Each cell records how RunModal ended (text and code),
//   the trigger log and the stored row.
// Measured by the corpus CI matrix (BC 27.5, 28.5, 29.0, run 43078862011); the values are the same on all three.
// BC versions: 27, 28, 29

codeunit 56398 "MCS Modal Close Save Tes Error"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "MCS Cfg";

    local procedure Seed(Mode: Text; var Entry: Record "MCS Entry")
    var
        Old: Record "MCS Entry";
    begin
        Old.DeleteAll();
        Entry.Init();
        Entry."Code" := 'E1';
        Entry.Canceled := true;
        Entry."Pay Code" := 'OLD';
        Entry.Insert();
        Commit();
        Cfg.Set(Mode);
    end;

    local procedure Rows(): Text
    var
        Entry: Record "MCS Entry";
        Result: Text;
    begin
        if Entry.FindSet() then
            repeat
                Result += Entry."Code" + '=' + Format(Entry.Canceled) + '/' + Entry."Pay Code" + ' ';
            until Entry.Next() = 0;
        exit(Result + '(' + Format(Entry.Count()) + ' rows)');
    end;

    local procedure CleanUp()
    var
        Old: Record "MCS Entry";
    begin
        Old.DeleteAll();
        Commit();
        Cfg.Set('');
    end;

    local procedure Wrap(var Observer: Codeunit "Probe Observer")
    begin
        Observer.ObserveError('end');
        Observer.Observe('log', Cfg.Take());
        Observer.Observe('rows', Rows());
        CleanUp();
    end;

    [Test]
    [HandlerFunctions('ListEditReturns')]
    procedure List_Error_HandlerEditReturns()
    var
        Observer: Codeunit "Probe Observer";
        Entry: Record "MCS Entry";
    begin
        Seed('error', Entry);
        Entry.SetRange("Code", 'E1');
        asserterror begin
            Observer.Observe('returned', Format(Page.RunModal(Page::"MCS List", Entry)) + ' | ' + Cfg.Take());
            Error('MCS_NO_ERROR');
        end;
        Wrap(Observer);
        Observer.Expect('end|text', 'MCS page modify error');
        Observer.Expect('end|code', 'TestWrapped');
        Observer.Expect('log', 'M-list NEW;');
        Observer.Expect('rows', 'E1=Yes/OLD (1 rows)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardEditReturns')]
    procedure Card_Error_HandlerEditReturns()
    var
        Observer: Codeunit "Probe Observer";
        Entry: Record "MCS Entry";
    begin
        Seed('error', Entry);
        asserterror begin
            Observer.Observe('returned', Format(Page.RunModal(Page::"MCS Card", Entry)) + ' | ' + Cfg.Take());
            Error('MCS_NO_ERROR');
        end;
        Wrap(Observer);
        Observer.Expect('end|text', 'MCS page modify error');
        Observer.Expect('end|code', 'TestWrapped');
        Observer.Expect('log', 'M-card NEW;');
        Observer.Expect('rows', 'E1=Yes/OLD (1 rows)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WorksheetEditReturns')]
    procedure Worksheet_Error_HandlerEditReturns()
    var
        Observer: Codeunit "Probe Observer";
        Entry: Record "MCS Entry";
    begin
        Seed('error', Entry);
        Entry.SetRange("Code", 'E1');
        asserterror begin
            Observer.Observe('returned', Format(Page.RunModal(Page::"MCS Worksheet", Entry)) + ' | ' + Cfg.Take());
            Error('MCS_NO_ERROR');
        end;
        Wrap(Observer);
        Observer.Expect('end|text', 'MCS page modify error');
        Observer.Expect('end|code', 'TestWrapped');
        Observer.Expect('log', 'M-ws NEW;');
        Observer.Expect('rows', 'E1=Yes/OLD (1 rows)');
        Observer.Verify();
    end;

    // A Page variable in LookupMode, the handler edits and returns, OnModifyRecord raises.
    [Test]
    [HandlerFunctions('ListEditReturns')]
    procedure ListVariableLookupMode_Error_HandlerEditReturns()
    var
        Observer: Codeunit "Probe Observer";
        Entry: Record "MCS Entry";
        ListPage: Page "MCS List";
    begin
        Seed('error', Entry);
        Entry.SetRange("Code", 'E1');
        ListPage.SetTableView(Entry);
        ListPage.LookupMode(true);
        asserterror begin
            Observer.Observe('returned', Format(ListPage.RunModal()) + ' | ' + Cfg.Take());
            Error('MCS_NO_ERROR');
        end;
        Wrap(Observer);
        Observer.Expect('end|text', 'MCS page modify error');
        Observer.Expect('end|code', 'TestWrapped');
        Observer.Expect('log', 'M-list NEW;');
        Observer.Expect('rows', 'E1=Yes/OLD (1 rows)');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure ListEditReturns(var P: TestPage "MCS List")
    begin
        P.First();
        P."Pay Code".SetValue('NEW');
    end;

    [ModalPageHandler]
    procedure CardEditReturns(var P: TestPage "MCS Card")
    begin
        P."Pay Code".SetValue('NEW');
    end;

    [ModalPageHandler]
    procedure WorksheetEditReturns(var P: TestPage "MCS Worksheet")
    begin
        P.First();
        P."Pay Code".SetValue('NEW');
    end;
}
