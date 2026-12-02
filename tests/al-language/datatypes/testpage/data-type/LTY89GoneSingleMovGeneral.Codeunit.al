// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testpage-class
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables, list pages and the log of pages/lt-y80-gone-rows/Y80GoneRows.al ("LT Y80 Row", "LT Y80 Log", "LT Y80 List All", "LT Y80 List NoNew", "LT Y80 List ReadOnly", "LT Y80 List NoInsMod"); own objects 94729, 94731 - 94733, 94742 and 94743, test codeunit 94730
// Probe (writer Y89, from the runtime lane rt-pages-1103g). (1) ONE move (Next, Previous, First, Last or GoToKey) on its own, as the first thing that happens, on a List that stands on its blank line
// because an action deleted its only row: pages/lt-y80-gone-rows/Y80GoneRows.al tries the moves one after the other, so the answer of a single move after the
// action is not pinned there. Per list shape, OpenEdit and OpenView, the action deleting every row with and without CurrPage.Update(false). (2) the CloseAction that
// OnQueryClosePage of a Card receives when BC closes the page by force (the page row is gone), with the trigger answering true and false, for the actions
// that delete the row, and the same for a regular Close, a modal Run and an OK / Cancel action. (3) (runtime lane rt-gone-last) the same forced close when the
// deleted row was the LAST row of the view and rows are left only before it (rows 10, 20, 30, the card on 30): the CloseAction and Rec.Id in
// OnQueryClosePage, Rec.Id in OnClosePage, and whether OnAfterGetRecord / OnAfterGetCurrRecord run for another row (page 94729), opened
// with OpenEdit, OpenView and Page.RunModal; and on the first row (rows after it) for comparison.
// BC versions: 27, 28, 29

codeunit 56407 "LT Y89 Gone Single Mov General"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        ModalAction: Text;

    local procedure Seed(Count: Integer)
    var
        Row: Record "LT Y80 Row";
        Log: Record "LT Y80 Log";
        CloseLog: Record "LT Y89 Close Log";
        LastLog: Record "LT Y89 Last Log";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to Count do begin
            Row.Id := I * 10;
            Row.Txt := 'r' + Format(I * 10);
            Row.Insert();
        end;
        Log.DeleteAll();
        CloseLog.DeleteAll();
        LastLog.DeleteAll();
    end;

    local procedure TakeLog(): Text
    var
        Log: Record "LT Y80 Log";
        Result: Text;
    begin
        if Log.FindSet() then
            repeat
                if Result <> '' then
                    Result += ';';
                Result += Log.Entry;
            until Log.Next() = 0;
        Log.DeleteAll();
        exit(Result);
    end;

    local procedure TakeCloseLog(): Text
    var
        Log: Record "LT Y89 Close Log";
        Result: Text;
    begin
        if Log.FindSet() then
            repeat
                if Result <> '' then
                    Result += ';';
                Result += Log.Entry;
            until Log.Next() = 0;
        Log.DeleteAll();
        exit(Result);
    end;

    local procedure Rows(): Text
    var
        Row: Record "LT Y80 Row";
    begin
        exit(Format(Row.Count()));
    end;

    [ModalPageHandler]
    procedure OkModal(var P: TestPage "LT Y89 Card Close True")
    begin
        P.OK().Invoke();
        ModalAction := 'ok';
    end;

    [Test]
    [HandlerFunctions('OkModal')]
    procedure Y89_CA_Modal_True_Ok()
    var
        Row: Record "LT Y80 Row";
        Result: Action;
    begin
        Seed(1);
        Row.FindFirst();
        ModalAction := '';
        Result := Page.RunModal(Page::"LT Y89 Card Close True", Row);
        Observer.Observe('result', Format(Result));
        Observer.Observe('handler', ModalAction);
        Observer.Observe('log', TakeLog() + '/' + TakeCloseLog());
        Observer.Observe('rows', Rows());
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('handler', 'ok');
        Observer.Expect('log', '/Q:LookupOK:10;X');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    local procedure SeedNQ(Count: Integer)
    var
        NQLog: Record "LT Y89 NQ Log";
    begin
        Seed(Count);
        NQLog.DeleteAll();
    end;

    local procedure TakeNQLog(): Text
    var
        Log: Record "LT Y89 NQ Log";
        Result: Text;
    begin
        if Log.FindSet() then
            repeat
                if Result <> '' then
                    Result += ';';
                Result += Log.Entry;
            until Log.Next() = 0;
        Log.DeleteAll();
        exit(Result);
    end;

    [ModalPageHandler]
    procedure DeleteCurrentModalNQ(var P: TestPage "LT Y89 Card NoQuery")
    begin
        P.DeleteCurrentAct.Invoke();
        ModalAction := 'acted';
    end;

    [ModalPageHandler]
    procedure DeleteAllModalNQ(var P: TestPage "LT Y89 Card NoQuery")
    begin
        P.DeleteAllAct.Invoke();
        ModalAction := 'acted';
    end;

    [Test]
    [HandlerFunctions('DeleteCurrentModalNQ')]
    procedure Y89_NQ_Modal_On20_delcur()
    var
        Row: Record "LT Y80 Row";
        Result: Action;
    begin
        SeedNQ(3);
        Row.Get(20);
        ModalAction := '';
        Result := Page.RunModal(Page::"LT Y89 Card NoQuery", Row);
        Observer.Observe('result', Format(Result));
        Observer.Observe('handler', ModalAction);
        Observer.Observe('log', TakeLog() + '/' + TakeNQLog());
        Observer.Observe('rows', Rows());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('handler', 'acted');
        Observer.Expect('log', 'D:20/R:20;R:20;R:30;X:30');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DeleteAllModalNQ')]
    procedure Y89_NQ_Modal_On20_delall()
    var
        Row: Record "LT Y80 Row";
        Result: Action;
    begin
        SeedNQ(3);
        Row.Get(20);
        ModalAction := '';
        Result := Page.RunModal(Page::"LT Y89 Card NoQuery", Row);
        Observer.Observe('result', Format(Result));
        Observer.Observe('handler', ModalAction);
        Observer.Observe('log', TakeLog() + '/' + TakeNQLog());
        Observer.Observe('rows', Rows());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('handler', 'acted');
        Observer.Expect('log', 'D:10;D:20;D:30/R:20;R:20;X:0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DeleteCurrentModalNQ')]
    procedure Y89_NQ_Modal_On30_delcur()
    var
        Row: Record "LT Y80 Row";
        Result: Action;
    begin
        SeedNQ(3);
        Row.Get(30);
        ModalAction := '';
        Result := Page.RunModal(Page::"LT Y89 Card NoQuery", Row);
        Observer.Observe('result', Format(Result));
        Observer.Observe('handler', ModalAction);
        Observer.Observe('log', TakeLog() + '/' + TakeNQLog());
        Observer.Observe('rows', Rows());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('handler', 'acted');
        Observer.Expect('log', 'D:30/R:30;R:30;R:20;X:20');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DeleteAllModalNQ')]
    procedure Y89_NQ_Modal_On30_delall()
    var
        Row: Record "LT Y80 Row";
        Result: Action;
    begin
        SeedNQ(3);
        Row.Get(30);
        ModalAction := '';
        Result := Page.RunModal(Page::"LT Y89 Card NoQuery", Row);
        Observer.Observe('result', Format(Result));
        Observer.Observe('handler', ModalAction);
        Observer.Observe('log', TakeLog() + '/' + TakeNQLog());
        Observer.Observe('rows', Rows());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('handler', 'acted');
        Observer.Expect('log', 'D:10;D:20;D:30/R:30;R:30;X:0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DeleteCurrentModalNQ')]
    procedure Y89_NQ_Modal_Only_delcur()
    var
        Row: Record "LT Y80 Row";
        Result: Action;
    begin
        SeedNQ(1);
        Row.Get(10);
        ModalAction := '';
        Result := Page.RunModal(Page::"LT Y89 Card NoQuery", Row);
        Observer.Observe('result', Format(Result));
        Observer.Observe('handler', ModalAction);
        Observer.Observe('log', TakeLog() + '/' + TakeNQLog());
        Observer.Observe('rows', Rows());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('handler', 'acted');
        Observer.Expect('log', 'D:10/R:10;R:10;X:0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DeleteAllModalNQ')]
    procedure Y89_NQ_Modal_Only_delall()
    var
        Row: Record "LT Y80 Row";
        Result: Action;
    begin
        SeedNQ(1);
        Row.Get(10);
        ModalAction := '';
        Result := Page.RunModal(Page::"LT Y89 Card NoQuery", Row);
        Observer.Observe('result', Format(Result));
        Observer.Observe('handler', ModalAction);
        Observer.Observe('log', TakeLog() + '/' + TakeNQLog());
        Observer.Observe('rows', Rows());
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('handler', 'acted');
        Observer.Expect('log', 'D:10/R:10;R:10;X:0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;
}
