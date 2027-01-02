// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/testpage/testpage-view-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: the objects of TestPageViewShapesPages.al; BC versions: 27.5+
//
// Area: what the built-in View and Edit of a list opened for edit read next to the forms of OnFindRecord in TestPageViewKeepsRow.al: a page with
// OnAfterGetCurrRecord, with a part, with a page extension that reads, a modal list, a row that was typed on, changed, deleted or renamed in
// the table, a filter, a descending view, an action before or after the switch, and Close after it.
// Then, when the list closes or switches back: code on the page's close, a row the filter no longer holds, a modal list closed with OK or
// switched to Edit, a list opened with OpenNew, a page without a trigger, a page that calls CurrPage.Editable(false), and an error in
// OnAfterGetRecord: the View raises it as it is, Close inside its own error, and both leave the page closed.
// An answer is the value of the list's field and the log of the reads since the last move.
// Left out: a Worksheet and a list with Editable = false, where View ends the test with an exception of BC itself.
codeunit 87983 "TP View Shape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP View Shp Log";
        Steps: Text;

    local procedure Initialize()
    var
        Row: Record "TP View Shp Day";
        Day: Integer;
    begin
        Row.DeleteAll();
        for Day := 1 to 6 do begin
            Row.Day := Day;
            Row.Note := '';
            Row.Insert();
        end;
        Commit();
        Log.Take();
    end;

    [Test]
    procedure Plain_ViewAtOpen()
    var
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Log.Take();
        Pg.View().Invoke();
        Assert.AreEqual('1R1;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Plain_MovedThenView()
    var
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.View().Invoke();
        Assert.AreEqual('3R3;R3;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Plain_MovedThenViewThenPrevious()
    var
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.View().Invoke();
        Log.Take();
        Pg.Previous();
        Assert.AreEqual('2', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Curr_ViewAtOpen()
    var
        Pg: TestPage "TP View Shp Curr";
    begin
        Initialize();
        Pg.OpenEdit();
        Log.Take();
        Pg.View().Invoke();
        Assert.AreEqual('1R1;C1;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Curr_MovedThenView()
    var
        Pg: TestPage "TP View Shp Curr";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.View().Invoke();
        Assert.AreEqual('3R3;C3;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Curr_MovedThenViewThenPrevious()
    var
        Pg: TestPage "TP View Shp Curr";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.View().Invoke();
        Log.Take();
        Pg.Previous();
        Assert.AreEqual('2R2;R2;C2;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Host_ViewAtOpen()
    var
        Pg: TestPage "TP View Shp Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Log.Take();
        Pg.View().Invoke();
        Assert.AreEqual('1R1;R1;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Host_MovedThenView()
    var
        Pg: TestPage "TP View Shp Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.View().Invoke();
        Assert.AreEqual('3R3;R3;R3;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Host_MovedThenViewThenPrevious()
    var
        Pg: TestPage "TP View Shp Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.View().Invoke();
        Log.Take();
        Pg.Previous();
        Assert.AreEqual('2R2;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Ext_ViewAtOpen()
    var
        Pg: TestPage "TP View Shp Ext";
    begin
        Initialize();
        Pg.OpenEdit();
        Log.Take();
        Pg.View().Invoke();
        Assert.AreEqual('1X1;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Ext_MovedThenView()
    var
        Pg: TestPage "TP View Shp Ext";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.View().Invoke();
        Assert.AreEqual('3X3;X3;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Ext_MovedThenViewThenPrevious()
    var
        Pg: TestPage "TP View Shp Ext";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.View().Invoke();
        Log.Take();
        Pg.Previous();
        Assert.AreEqual('2', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Plain_ActionThenView()
    var
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.Show.Invoke();
        Log.Take();
        Pg.View().Invoke();
        Assert.AreEqual('3R3;R3;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Plain_ViewThenAction()
    var
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.View().Invoke();
        Log.Take();
        Pg.Show.Invoke();
        Assert.AreEqual('3R3;act3;R3;R3;R4;R5;R6;R3;R2;R1;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Plain_TypedThenView()
    var
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.Note.SetValue('typed');
        Log.Take();
        Pg.View().Invoke();
        Assert.AreEqual('3R3;R3typed;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Plain_ChangedThenView()
    var
        Row: Record "TP View Shp Day";
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Row.Get(3);
        Row.Note := 'new';
        Row.Modify();
        Log.Take();
        Pg.View().Invoke();
        Log.Add(Pg.Note.Value());
        Assert.AreEqual('3R3new;R3new;new;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Plain_DeletedThenView()
    var
        Row: Record "TP View Shp Day";
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Row.Get(3);
        Row.Delete();
        Log.Take();
        Pg.View().Invoke();
#if BC28PLUS and not BC29PLUS // BC 27.5 and 29.0 read the whole list again and stand on its first row, 28.5 does not
        Assert.AreEqual('2R1;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
#else
        Assert.AreEqual('1R1;R1;R2;R4;R5;R6;R1;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
#endif
    end;

    [Test]
    procedure Plain_FilterThenView()
    var
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Filter.SetFilter(Day, '2..5');
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.View().Invoke();
        Assert.AreEqual('4R4;R4;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Plain_DescendingThenView()
    var
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Filter.Ascending(false);
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.View().Invoke();
        Assert.AreEqual('4R4;R4;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Plain_LastThenView()
    var
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Last();
        Log.Take();
        Pg.View().Invoke();
        Assert.AreEqual('6R6;R6;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Plain_LastPreviousThenView()
    var
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Last();
        Pg.Previous();
        Log.Take();
        Pg.View().Invoke();
        Assert.AreEqual('5R5;R5;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Plain_ChangedThenViewThenPrevious()
    var
        Row: Record "TP View Shp Day";
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Row.Get(3);
        Row.Note := 'new';
        Row.Modify();
        Pg.View().Invoke();
        Log.Take();
        Pg.Previous();
        Assert.AreEqual('2', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Plain_RenamedThenView()
    var
        Row: Record "TP View Shp Day";
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Row.Get(3);
        Row.Rename(9);
        Log.Take();
        Pg.View().Invoke();
#if BC28PLUS and not BC29PLUS // BC 27.5 and 29.0 read the whole list again and stand on its first row, 28.5 does not
        Assert.AreEqual('2R1;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
#else
        Assert.AreEqual('1R1;R1;R2;R4;R5;R6;R9;R1;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
#endif
    end;

    [Test]
    procedure Ext_ChangedThenView()
    var
        Row: Record "TP View Shp Day";
        Pg: TestPage "TP View Shp Ext";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Row.Get(3);
        Row.Note := 'new';
        Row.Modify();
        Log.Take();
        Pg.View().Invoke();
        Assert.AreEqual('3X3new;X3new;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Curr_ChangedThenView()
    var
        Row: Record "TP View Shp Day";
        Pg: TestPage "TP View Shp Curr";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Row.Get(3);
        Row.Note := 'new';
        Row.Modify();
        Log.Take();
        Pg.View().Invoke();
        Assert.AreEqual('3R3new;C3;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Curr_TypedThenView()
    var
        Pg: TestPage "TP View Shp Curr";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.Note.SetValue('typed');
        Log.Take();
        Pg.View().Invoke();
        Assert.AreEqual('3R3typed;C3;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Plain_ViewMovedClose()
    var
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.Close();
        Assert.AreEqual('R3;', Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Curr_ViewMovedClose()
    var
        Pg: TestPage "TP View Shp Curr";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.Close();
        Assert.AreEqual('', Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Host_ViewMovedClose()
    var
        Pg: TestPage "TP View Shp Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.Close();
        Assert.AreEqual('R3;', Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Ext_ViewMovedClose()
    var
        Pg: TestPage "TP View Shp Ext";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.Close();
        Assert.AreEqual('X3;', Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Plain_MovedViewClose()
    var
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.View().Invoke();
        Log.Take();
        Pg.Close();
        Assert.AreEqual('', Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Curr_MovedViewClose()
    var
        Pg: TestPage "TP View Shp Curr";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.View().Invoke();
        Log.Take();
        Pg.Close();
        Assert.AreEqual('', Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Host_MovedViewClose()
    var
        Pg: TestPage "TP View Shp Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.View().Invoke();
        Log.Take();
        Pg.Close();
        Assert.AreEqual('', Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Ext_MovedViewClose()
    var
        Pg: TestPage "TP View Shp Ext";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Pg.View().Invoke();
        Log.Take();
        Pg.Close();
        Assert.AreEqual('', Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Plain_ViewMovedGoToKeyClose()
    var
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Pg.GoToKey(5);
        Log.Take();
        Pg.Close();
        Assert.AreEqual('R5;', Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Plain_ViewLastClose()
    var
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Last();
        Log.Take();
        Pg.Close();
        Assert.AreEqual('R6;', Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Plain_ViewMovedChangedClose()
    var
        Row: Record "TP View Shp Day";
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Row.Get(3);
        Row.Note := 'new';
        Row.Modify();
        Log.Take();
        Pg.Close();
        Assert.AreEqual('R3new;', Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure Modal_MovedThenView()
    begin
        Initialize();
        Page.RunModal(Page::"TP View Shp Plain");
        Assert.AreEqual('R3;R3;3;', Log.Take(), 'what the page shows and logs');
    end;

    [ModalPageHandler]
    procedure ListHandler(var Pg: TestPage "TP View Shp Plain")
    begin
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.View().Invoke();
        Log.Add(Pg.Day.Value());
    end;

    [Test]
    procedure Plain_ViewMovedEdit()
    var
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.Edit().Invoke();
        Assert.AreEqual('3R3;R3;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Curr_ViewMovedEdit()
    var
        Pg: TestPage "TP View Shp Curr";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.Edit().Invoke();
        Assert.AreEqual('3R3;C3;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Host_ViewMovedEdit()
    var
        Pg: TestPage "TP View Shp Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.Edit().Invoke();
        Assert.AreEqual('3R3;R3;R3;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Ext_ViewMovedEdit()
    var
        Pg: TestPage "TP View Shp Ext";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.Edit().Invoke();
        Assert.AreEqual('3X3;X3;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Plain_GoToKeyThenView()
    var
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.GoToKey(4);
        Log.Take();
        Pg.View().Invoke();
        Assert.AreEqual('4R4;R4;', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Plain_ViewEditMovedClose()
    var
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Edit().Invoke();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.Close();
        Assert.AreEqual('R3;', Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure New_MovedThenView()
    var
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenNew();
        Pg.First();
        Pg.Next();
        Log.Take();
        Pg.View().Invoke();
        Assert.AreEqual('', Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure New_ViewMovedClose()
    var
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenNew();
        Pg.First();
        Pg.View().Invoke();
        Pg.Next();
        Log.Take();
        Pg.Close();
        Assert.AreEqual('', Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure CloseCode_ViewMovedClose()
    var
        Pg: TestPage "TP View Shp Closes";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Log.Take();
        Pg.Close();
        Assert.AreEqual('R2;Q;C;', Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure OutOfView_ViewMovedClose()
    var
        Pg: TestPage "TP View Shp Plain";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Filter.SetFilter(Note, '''''');
        Pg.View().Invoke();
        Pg.Next();
        Change(2);
        Log.Take();
        Pg.Close();
        Assert.AreEqual('R2x;', Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Quiet_MovedChangedThenView()
    var
        Pg: TestPage "TP View Shp Quiet";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Change(2);
        Pg.View().Invoke();
        Assert.AreEqual('x', Pg.Note.Value(), 'what the page shows and logs');
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Modal_ViewMovedOk()
    begin
        Initialize();
        Steps := 'ok';
        Page.RunModal(Page::"TP View Shp Plain");
        Assert.AreEqual('R2;', Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Modal_ViewMovedEdit()
    begin
        Initialize();
        Steps := 'edit';
        Page.RunModal(Page::"TP View Shp Plain");
        Assert.AreEqual('R2;R2;', Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure NotEditable_MovedThenView()
    var
        Pg: TestPage "TP View Shp Fixed";
        Seen: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.Next();
        Log.Take();
        Pg.View().Invoke();
        Assert.AreEqual('3', Pg.Day.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure NotEditable_ViewMovedClose()
    var
        Pg: TestPage "TP View Shp Fixed";
        Seen: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Log.Take();
        Pg.Close();
        Assert.AreEqual('R2;', Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure NotEditable_MovedViewClose()
    var
        Pg: TestPage "TP View Shp Fixed";
        Seen: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Pg.View().Invoke();
        Log.Take();
        Pg.Close();
        Assert.AreEqual('R2;', Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Error_MovedChangedThenView()
    var
        Pg: TestPage "TP View Shp Errors";
        Seen: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Next();
        Change(2);
        Commit();
        Log.Take();
        asserterror Pg.View().Invoke();
        Seen := GetLastErrorText() + Log.Take();
        asserterror Pg.Close();
        Assert.AreEqual('row 2 does not loadR2x;/The TestPage is not open.', Seen + '/' + GetLastErrorText() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Error_ChangedThenView()
    var
        Pg: TestPage "TP View Shp Errors";
        Seen: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        Change(1);
        Commit();
        Log.Take();
        asserterror Pg.View().Invoke();
        Seen := GetLastErrorText() + Log.Take();
        asserterror Pg.Close();
        Assert.AreEqual('row 1 does not loadR1x;/The TestPage is not open.', Seen + '/' + GetLastErrorText() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Error_ViewMovedChangedClose()
    var
        Pg: TestPage "TP View Shp Errors";
        Seen: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Change(2);
        Commit();
        Log.Take();
        asserterror Pg.Close();
        Seen := GetLastErrorText() + Log.Take();
        Assert.AreEqual('One or more errors occurred while closing the page.\\row 2 does not loadR2x;', Seen, 'what the page shows and logs');
    end;

    [Test]
    procedure Error_ViewMovedChangedCloseTwice()
    var
        Pg: TestPage "TP View Shp Errors";
        Seen: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Change(2);
        Commit();
        asserterror Pg.Close();
        Log.Take();
        asserterror Pg.Close();
        Seen := GetLastErrorText() + Log.Take();
        Assert.AreEqual('The TestPage is not open.', Seen, 'what the page shows and logs');
    end;

    [Test]
    procedure Error_ViewMovedChangedCloseThenValue()
    var
        Pg: TestPage "TP View Shp Errors";
        Seen: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Change(2);
        Commit();
        asserterror Pg.Close();
        Log.Take();
        asserterror Seen := Pg.Day.Value();
        Seen += GetLastErrorText() + Log.Take();
        Assert.AreEqual('The TestPage is not open.', Seen, 'what the page shows and logs');
    end;

    [Test]
    procedure Error_ViewMovedChangedCloseThenOpen()
    var
        Pg: TestPage "TP View Shp Errors";
        Seen: Text;
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Pg.Next();
        Change(2);
        Commit();
        asserterror Pg.Close();
        Restore(2);
        Log.Take();
        Pg.OpenEdit();
        Seen := Pg.Day.Value() + Log.Take();
        Pg.Close();
        Assert.AreEqual('1R1;R2;R3;R4;R5;R6;R1;Q;C;', Seen + Log.Take(), 'what the page shows and logs');
    end;

    [ModalPageHandler]
    procedure CloseHandler(var Pg: TestPage "TP View Shp Plain")
    begin
        Pg.View().Invoke();
        Pg.Next();
        Log.Take();
        case Steps of
            'close':
                Pg.Close();
            'ok':
                Pg.OK().Invoke();
            'edit':
                Pg.Edit().Invoke();
        end;
    end;

    local procedure Change(Day: Integer)
    var
        Row: Record "TP View Shp Day";
    begin
        Row.Get(Day);
        Row.Note := 'x';
        Row.Modify();
    end;

    local procedure Restore(Day: Integer)
    var
        Row: Record "TP View Shp Day";
    begin
        Row.Get(Day);
        Row.Note := '';
        Row.Modify();
    end;
}
