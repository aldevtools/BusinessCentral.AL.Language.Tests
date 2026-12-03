// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
// Scope: in-scope (Cloud). TestPage; ModalPageHandler with a TestPage.
// local object: the row count against the client's window of rows, the lookup mode and the tree repeater are what is under test
// Fixtures used: Probe Observer (codeunit 69160); own table 63430, log codeunit 63431, pages 63432 and 63433, test codeunit 63439
// Probe (al-runner issues 7475 and 7421): lists that hold more rows than the test client reads when the page opens.
//   7475: TestPage.Last() on a list of 41, 61 and 100 rows: opened with OpenView and OpenEdit, run modally from a Page variable with
//   Editable(false) and LookupMode(true) (then GetRecord), and with Page.RunModal(Page::X, Rec). The reading is the result of Last(), the row
//   shown, the row Previous() goes to, the rows OnAfterGetRecord read (as runs), the returned Action and the record the caller gets.
//   7421: TestPage.OpenView of a tree (ShowAsTree, a temporary source that OnOpenPage fills, as page "Manual Setup" does) with 15 and 60 rows:
//   whether it opens, the row shown, how many rows First / Next walk through, the last of them, and the rows read at the open.
//   Already pinned: testpage/ListRowsWindow.al (GoToKey to the last row of 41, 60 and 61 rows), pages/list-key-navigation/SgListKeyObjects.al
//   (Last over 30 rows), testpage/Y72TreeDefaultState.al (a tree of 6 rows), testpage/TwBlockEdge.al (GoToRecord in a lookup of 45 rows).
//   Log: the Id of every OnAfterGetRecord, written as runs (1..20 means the rows 1 to 20 in this order), with the number of reads in front.
// BC versions: 27, 28, 29

codeunit 56443 "PNL Last On Long List Last"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PNL LL Log";

    local procedure Initialize()
    var
        Row: Record "PNL LL Row";
    begin
        Row.DeleteAll();
        Observer.Discard();
        Log.Take();
    end;

    local procedure Seed(Count: Integer)
    var
        Row: Record "PNL LL Row";
        i: Integer;
    begin
        for i := 1 to Count do begin
            Row.Init();
            Row.Id := i;
            Row.Name := 'N' + Format(i);
            Row.Insert();
        end;
    end;

    [TryFunction]
    local procedure TryLast(var P: TestPage "PNL LL List"; var Moved: Boolean)
    begin
        Moved := P.Last();
    end;

    [TryFunction]
    local procedure TryPrevious(var P: TestPage "PNL LL List"; var Moved: Boolean)
    begin
        Moved := P.Previous();
    end;

    local procedure LastAndPrevious(var P: TestPage "PNL LL List")
    var
        Moved: Boolean;
    begin
        Observer.Observe('opened on', P.Id.Value());
        Observer.Observe('reads of the open', Log.Take());
        if TryLast(P, Moved) then
            Observer.Observe('Last', Format(Moved))
        else
            Observer.ObserveError('Last error');
        Observer.Observe('shown after Last', P.Id.Value());
        Observer.Observe('reads of Last', Log.Take());
        if TryPrevious(P, Moved) then
            Observer.Observe('Previous', Format(Moved))
        else
            Observer.ObserveError('Previous error');
        Observer.Observe('shown after Previous', P.Id.Value());
        Observer.Observe('reads of Previous', Log.Take());
    end;

    local procedure LookupVariableLast(Count: Integer)
    var
        Row: Record "PNL LL Row";
        List: Page "PNL LL List";
        Result: Action;
    begin
        // The reporter's steps of issue 7475.
        Seed(Count);
        List.Editable(false);
        List.LookupMode(true);
        Result := List.RunModal();
        Observer.Observe('action', Format(Result));
        List.GetRecord(Row);
        Observer.Observe('GetRecord', Format(Row.Id));
        Observer.Observe('reads after the handler', Log.Take());
    end;

    [Test]
    [HandlerFunctions('LastThenOkHandler')]
    procedure LookupVariable_41Rows_Last_GetRecord()
    begin
        Initialize();
        LookupVariableLast(41);
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('reads of the open', '21: 1..20,1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '41');
        Observer.Expect('reads of Last', '22: 20..41');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('shown after Previous', '40');
        Observer.Expect('reads of Previous', '0: ');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('GetRecord', '41');
        Observer.Expect('reads after the handler', '0: ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LastThenOkHandler')]
    procedure LookupVariable_61Rows_Last_GetRecord()
    begin
        Initialize();
        LookupVariableLast(61);
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('reads of the open', '21: 1..20,1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '61');
        Observer.Expect('reads of Last', '42: 20..61');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('shown after Previous', '60');
        Observer.Expect('reads of Previous', '0: ');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('GetRecord', '61');
        Observer.Expect('reads after the handler', '0: ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LastThenOkHandler')]
    procedure LookupVariable_100Rows_Last_GetRecord()
    begin
        Initialize();
        LookupVariableLast(100);
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('reads of the open', '21: 1..20,1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '100');
        Observer.Expect('reads of Last', '81: 20..100');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('shown after Previous', '99');
        Observer.Expect('reads of Previous', '0: ');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('GetRecord', '100');
        Observer.Expect('reads after the handler', '0: ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LastThenOkHandler')]
    procedure StaticRunModal_100Rows_Last_RecAfter()
    var
        Row: Record "PNL LL Row";
        Result: Action;
    begin
        Initialize();
        Seed(100);
        Result := Page.RunModal(Page::"PNL LL List", Row);
        Observer.Observe('action', Format(Result));
        Observer.Observe('rec after', Format(Row.Id));
        Observer.Observe('reads after the handler', Log.Take());
        Observer.Expect('editable', 'No');
        Observer.Expect('opened on', '1');
        Observer.Expect('reads of the open', '21: 1..20,1');
        Observer.Expect('Last', 'Yes');
        Observer.Expect('shown after Last', '100');
        Observer.Expect('reads of Last', '81: 20..100');
        Observer.Expect('Previous', 'Yes');
        Observer.Expect('shown after Previous', '99');
        Observer.Expect('reads of Previous', '0: ');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('rec after', '100');
        Observer.Expect('reads after the handler', '0: ');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure LastThenOkHandler(var P: TestPage "PNL LL List")
    begin
        Observer.Observe('editable', Format(P.Editable()));
        LastAndPrevious(P);
        P.Last();
        Log.Take();
        P.OK().Invoke();
    end;
}
