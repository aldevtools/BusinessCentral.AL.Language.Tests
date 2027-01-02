// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/devenv-page-part-object (a part without SubPageLink)
// Scope: in-scope (Cloud-compatible)
// Fixtures used: the objects of TestPageLonePartShapesPages.al; BC versions: 27.5+
//
// Area: shapes next to TestPageLonePart.al and TestPageLonePartSources.al, on a host without a row: a part whose Provider is such a part, a page
// extension and a subscriber of the part, actions of the part and the host, a procedure of the part the host calls, hosts of other page types and
// without a source table, moves and questions of the test (Editable, Visible, GoToRecord, FindFirstField, Ascending, AssertEquals), and a temporary
// part whose OnOpenPage gets a row.
// An answer is what the calls gave, the value of the part's field and, where the pages log, the log.
codeunit 97327 "TP Lone Shape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP Lone Shp Log";

    local procedure Initialize()
    var
        Host: Record "TP Lone Shp Host";
    begin
        Host.DeleteAll();
        NoLines();
        AddLine('A1');
        AddLine('B2');
        AddLine('B3');
        Log.Take();
    end;

    local procedure NoLines()
    var
        Line: Record "TP Lone Shp Line";
    begin
        Line.DeleteAll();
    end;

    local procedure AddLine(LineNo: Code[10])
    var
        Line: Record "TP Lone Shp Line";
    begin
        Line."No." := LineNo;
        Line.Insert();
    end;

    [Test]
    procedure Card_OpenView_Value()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('A1', Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Card_OpenView_FirstNext()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('YesA1YesB2', Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Card_OpenEdit_Value()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('A1', Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Card_OpenEdit_FirstNext()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('YesA1YesB2', Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Document_OpenView_Value()
    var
        Pg: TestPage "TP Lone Shp Document Host";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('A1', Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Document_OpenView_FirstNext()
    var
        Pg: TestPage "TP Lone Shp Document Host";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('YesA1YesB2', Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Document_OpenEdit_Value()
    var
        Pg: TestPage "TP Lone Shp Document Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('A1', Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Document_OpenEdit_FirstNext()
    var
        Pg: TestPage "TP Lone Shp Document Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('YesA1YesB2', Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure ListPlus_OpenView_Value()
    var
        Pg: TestPage "TP Lone Shp ListPlus Host";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('A1', Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure ListPlus_OpenView_FirstNext()
    var
        Pg: TestPage "TP Lone Shp ListPlus Host";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('YesA1YesB2', Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure ListPlus_OpenEdit_Value()
    var
        Pg: TestPage "TP Lone Shp ListPlus Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('A1', Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure ListPlus_OpenEdit_FirstNext()
    var
        Pg: TestPage "TP Lone Shp ListPlus Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('YesA1YesB2', Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure NavigatePage_OpenView_Value()
    var
        Pg: TestPage "TP Lone Shp NavigatePage Host";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('A1', Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure NavigatePage_OpenView_FirstNext()
    var
        Pg: TestPage "TP Lone Shp NavigatePage Host";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('YesA1YesB2', Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure NavigatePage_OpenEdit_Value()
    var
        Pg: TestPage "TP Lone Shp NavigatePage Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('A1', Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure NavigatePage_OpenEdit_FirstNext()
    var
        Pg: TestPage "TP Lone Shp NavigatePage Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('YesA1YesB2', Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Worksheet_OpenView_Value()
    var
        Pg: TestPage "TP Lone Shp Worksheet Host";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('A1', Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Worksheet_OpenView_FirstNext()
    var
        Pg: TestPage "TP Lone Shp Worksheet Host";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('YesA1YesB2', Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Worksheet_OpenEdit_Value()
    var
        Pg: TestPage "TP Lone Shp Worksheet Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('A1', Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Worksheet_OpenEdit_FirstNext()
    var
        Pg: TestPage "TP Lone Shp Worksheet Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('YesA1YesB2', Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure StandardDialog_OpenView_Value()
    var
        Pg: TestPage "TP Lone Shp Dialog Host";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('A1', Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure StandardDialog_OpenView_FirstNext()
    var
        Pg: TestPage "TP Lone Shp Dialog Host";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('YesA1YesB2', Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure StandardDialog_OpenEdit_Value()
    var
        Pg: TestPage "TP Lone Shp Dialog Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('A1', Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure StandardDialog_OpenEdit_FirstNext()
    var
        Pg: TestPage "TP Lone Shp Dialog Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('YesA1YesB2', Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Sourceless_OpenView_Value()
    var
        Pg: TestPage "TP Lone Shp Sourceless Host";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('A1', Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Sourceless_OpenView_FirstNext()
    var
        Pg: TestPage "TP Lone Shp Sourceless Host";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('YesA1YesB2', Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Sourceless_OpenEdit_Value()
    var
        Pg: TestPage "TP Lone Shp Sourceless Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('A1', Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Sourceless_OpenEdit_FirstNext()
    var
        Pg: TestPage "TP Lone Shp Sourceless Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('YesA1YesB2', Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value() + Format(Pg.Lead.Next()) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Provider_OpenView_Value()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('A1', Pg.Follow.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Provider_OpenView_AfterNext()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Lead.Next();
        Assert.AreEqual('B2', Pg.Follow.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Extension_OpenView_Value()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('A1extA1;extB2;extB3;extA1;ownA1;subA1;ownB2;subB2;ownB3;subB3;ownA1;subA1;', Pg.Ext.LineNo.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Subscriber_OpenView_Value()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('A1extA1;extB2;extB3;extA1;ownA1;subA1;ownB2;subB2;ownB3;subB3;ownA1;subA1;', Pg.Sub.LineNo.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Action_OpenView_LogRow()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Act.LogRow.Invoke();
        Assert.AreEqual('A1extA1;extB2;extB3;extA1;ownA1;subA1;ownB2;subB2;ownB3;subB3;ownA1;subA1;actA1;', Pg.Act.LineNo.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Action_OpenView_NextRow()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Act.NextRow.Invoke();
        Assert.AreEqual('B2extA1;extB2;extB3;extA1;ownA1;subA1;ownB2;subB2;ownB3;subB3;ownA1;subA1;', Pg.Act.LineNo.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure HostAction_OpenView_AskPart()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Pg.AskPart.Invoke();
        Assert.AreEqual('A1extA1;extB2;extB3;extA1;ownA1;subA1;ownB2;subB2;ownB3;subB3;ownA1;subA1;askA1/A1;extA1;extB2;extB3;extA1;ownA1;subA1;ownB2;subB2;ownB3;subB3;ownA1;subA1;', Pg.Lead.LineNo.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Editable_OpenView()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('NoNoYes', Format(Pg.Lead.Editable()) + Format(Pg.Lead.LineNo.Editable()) + Format(Pg.Lead.LineNo.Enabled()), 'what the page shows and logs');
    end;

    [Test]
    procedure AssertEquals_OpenView()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Lead.LineNo.AssertEquals('A1');
        Assert.AreEqual('equal', 'equal', 'what the page shows and logs');
    end;

    [Test]
    procedure GoToRecord_OpenView()
    var
        Line: Record "TP Lone Shp Line";
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Line.Get('B2');
        Assert.AreEqual('YesB2', Format(Pg.Lead.GoToRecord(Line)) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure FindFirstField_OpenView()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('YesB2', Format(Pg.Lead.FindFirstField(LineNo, 'B2')) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure SortDescending_OpenView()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Lead.Filter.Ascending(false);
        Assert.AreEqual('B3', Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure HostFilterTwice_OpenView()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Pg.Filter.SetFilter("No.", 'Y');
        Assert.AreEqual('A1', Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure HostFirst_OpenView()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual('NoA1', Format(Pg.First()) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure NoLines_OpenView()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        NoLines();
        Pg.OpenView();
        Assert.AreEqual('No', Pg.Lead.LineNo.Value() + Format(Pg.Lead.First()), 'what the page shows and logs');
    end;

    [Test]
    procedure LineInsertedAfterOpen_OpenView()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenView();
        AddLine('A0');
        Assert.AreEqual('A1YesA1', Pg.Lead.LineNo.Value() + Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Provider_OpenEdit_Value()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('A1', Pg.Follow.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Provider_OpenEdit_AfterNext()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Lead.Next();
        Assert.AreEqual('B2', Pg.Follow.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Extension_OpenEdit_Value()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('A1extA1;extB2;extB3;extA1;ownA1;subA1;ownB2;subB2;ownB3;subB3;ownA1;subA1;', Pg.Ext.LineNo.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Subscriber_OpenEdit_Value()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('A1extA1;extB2;extB3;extA1;ownA1;subA1;ownB2;subB2;ownB3;subB3;ownA1;subA1;', Pg.Sub.LineNo.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Action_OpenEdit_LogRow()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Act.LogRow.Invoke();
        Assert.AreEqual('A1extA1;extB2;extB3;extA1;ownA1;subA1;ownB2;subB2;ownB3;subB3;ownA1;subA1;actA1;', Pg.Act.LineNo.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Action_OpenEdit_NextRow()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Act.NextRow.Invoke();
        Assert.AreEqual('B2extA1;extB2;extB3;extA1;ownA1;subA1;ownB2;subB2;ownB3;subB3;ownA1;subA1;', Pg.Act.LineNo.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure HostAction_OpenEdit_AskPart()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.AskPart.Invoke();
        Assert.AreEqual('A1extA1;extB2;extB3;extA1;ownA1;subA1;ownB2;subB2;ownB3;subB3;ownA1;subA1;askA1/A1;extA1;extB2;extB3;extA1;ownA1;subA1;ownB2;subB2;ownB3;subB3;ownA1;subA1;', Pg.Lead.LineNo.Value() + Log.Take(), 'what the page shows and logs');
    end;

    [Test]
    procedure Editable_OpenEdit()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('YesYesYes', Format(Pg.Lead.Editable()) + Format(Pg.Lead.LineNo.Editable()) + Format(Pg.Lead.LineNo.Enabled()), 'what the page shows and logs');
    end;

    [Test]
    procedure AssertEquals_OpenEdit()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Lead.LineNo.AssertEquals('A1');
        Assert.AreEqual('equal', 'equal', 'what the page shows and logs');
    end;

    [Test]
    procedure GoToRecord_OpenEdit()
    var
        Line: Record "TP Lone Shp Line";
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Line.Get('B2');
        Assert.AreEqual('YesB2', Format(Pg.Lead.GoToRecord(Line)) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure FindFirstField_OpenEdit()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('YesB2', Format(Pg.Lead.FindFirstField(LineNo, 'B2')) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure SortDescending_OpenEdit()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Lead.Filter.Ascending(false);
        Assert.AreEqual('B3', Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure HostFilterTwice_OpenEdit()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        Pg.Filter.SetFilter("No.", 'Y');
        Assert.AreEqual('A1', Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure HostFirst_OpenEdit()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Assert.AreEqual('NoA1', Format(Pg.First()) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure NoLines_OpenEdit()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        NoLines();
        Pg.OpenEdit();
        Assert.AreEqual('No', Pg.Lead.LineNo.Value() + Format(Pg.Lead.First()), 'what the page shows and logs');
    end;

    [Test]
    procedure LineInsertedAfterOpen_OpenEdit()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        AddLine('A0');
        Assert.AreEqual('A1YesA1', Pg.Lead.LineNo.Value() + Format(Pg.Lead.First()) + Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure ViewAction_AfterOpenEdit()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.OpenEdit();
        Pg.View().Invoke();
        Assert.AreEqual('A1', Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Trap_PageRun()
    var
        Pg: TestPage "TP Lone Shp Card Host";
    begin
        Initialize();
        Pg.Trap();
        Page.Run(Page::"TP Lone Shp Card Host");
        Assert.AreEqual('A1', Pg.Lead.LineNo.Value(), 'what the page shows and logs');
    end;
}

codeunit 97328 "TP Lone Get Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize(HostRow: Boolean)
    var
        Host: Record "TP Lone Shp Host";
        Line: Record "TP Lone Shp Line";
    begin
        Host.DeleteAll();
        Line.DeleteAll();
        if HostRow then begin
            Host."No." := 'H';
            Host.Insert();
        end;
    end;

    [Test]
    procedure Card_NoRow_OpenView_Value()
    var
        Pg: TestPage "TP Lone Shp Get Card Host";
    begin
        Initialize(false);
        Pg.OpenView();
        Assert.AreEqual('B2', Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Card_NoRow_OpenView_NextPrevious()
    var
        Pg: TestPage "TP Lone Shp Get Card Host";
    begin
        Initialize(false);
        Pg.OpenView();
        Assert.AreEqual('YesB3YesB2', Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Card_NoRow_OpenEdit_Value()
    var
        Pg: TestPage "TP Lone Shp Get Card Host";
    begin
        Initialize(false);
        Pg.OpenEdit();
        Assert.AreEqual('B2', Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Card_NoRow_OpenEdit_NextPrevious()
    var
        Pg: TestPage "TP Lone Shp Get Card Host";
    begin
        Initialize(false);
        Pg.OpenEdit();
        Assert.AreEqual('YesB3YesB2', Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Card_Row_OpenView_Value()
    var
        Pg: TestPage "TP Lone Shp Get Card Host";
    begin
        Initialize(true);
        Pg.OpenView();
        Assert.AreEqual('B2', Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Card_Row_OpenView_NextPrevious()
    var
        Pg: TestPage "TP Lone Shp Get Card Host";
    begin
        Initialize(true);
        Pg.OpenView();
        Assert.AreEqual('YesB3YesB2', Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Card_Row_OpenEdit_Value()
    var
        Pg: TestPage "TP Lone Shp Get Card Host";
    begin
        Initialize(true);
        Pg.OpenEdit();
        Assert.AreEqual('B2', Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Card_Row_OpenEdit_NextPrevious()
    var
        Pg: TestPage "TP Lone Shp Get Card Host";
    begin
        Initialize(true);
        Pg.OpenEdit();
        Assert.AreEqual('YesB3YesB2', Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Document_NoRow_OpenView_Value()
    var
        Pg: TestPage "TP Lone Shp Get Document Host";
    begin
        Initialize(false);
        Pg.OpenView();
        Assert.AreEqual('B2', Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Document_NoRow_OpenView_NextPrevious()
    var
        Pg: TestPage "TP Lone Shp Get Document Host";
    begin
        Initialize(false);
        Pg.OpenView();
        Assert.AreEqual('YesB3YesB2', Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Document_NoRow_OpenEdit_Value()
    var
        Pg: TestPage "TP Lone Shp Get Document Host";
    begin
        Initialize(false);
        Pg.OpenEdit();
        Assert.AreEqual('B2', Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Document_NoRow_OpenEdit_NextPrevious()
    var
        Pg: TestPage "TP Lone Shp Get Document Host";
    begin
        Initialize(false);
        Pg.OpenEdit();
        Assert.AreEqual('YesB3YesB2', Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Document_Row_OpenView_Value()
    var
        Pg: TestPage "TP Lone Shp Get Document Host";
    begin
        Initialize(true);
        Pg.OpenView();
        Assert.AreEqual('B2', Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Document_Row_OpenView_NextPrevious()
    var
        Pg: TestPage "TP Lone Shp Get Document Host";
    begin
        Initialize(true);
        Pg.OpenView();
        Assert.AreEqual('YesB3YesB2', Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Document_Row_OpenEdit_Value()
    var
        Pg: TestPage "TP Lone Shp Get Document Host";
    begin
        Initialize(true);
        Pg.OpenEdit();
        Assert.AreEqual('B2', Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Document_Row_OpenEdit_NextPrevious()
    var
        Pg: TestPage "TP Lone Shp Get Document Host";
    begin
        Initialize(true);
        Pg.OpenEdit();
        Assert.AreEqual('YesB3YesB2', Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure ListPlus_NoRow_OpenView_Value()
    var
        Pg: TestPage "TP Lone Shp Get ListPlus Host";
    begin
        Initialize(false);
        Pg.OpenView();
        Assert.AreEqual('B2', Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure ListPlus_NoRow_OpenView_NextPrevious()
    var
        Pg: TestPage "TP Lone Shp Get ListPlus Host";
    begin
        Initialize(false);
        Pg.OpenView();
        Assert.AreEqual('YesB3YesB2', Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure ListPlus_NoRow_OpenEdit_Value()
    var
        Pg: TestPage "TP Lone Shp Get ListPlus Host";
    begin
        Initialize(false);
        Pg.OpenEdit();
        Assert.AreEqual('B2', Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure ListPlus_NoRow_OpenEdit_NextPrevious()
    var
        Pg: TestPage "TP Lone Shp Get ListPlus Host";
    begin
        Initialize(false);
        Pg.OpenEdit();
        Assert.AreEqual('YesB3YesB2', Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure ListPlus_Row_OpenView_Value()
    var
        Pg: TestPage "TP Lone Shp Get ListPlus Host";
    begin
        Initialize(true);
        Pg.OpenView();
        Assert.AreEqual('B2', Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure ListPlus_Row_OpenView_NextPrevious()
    var
        Pg: TestPage "TP Lone Shp Get ListPlus Host";
    begin
        Initialize(true);
        Pg.OpenView();
        Assert.AreEqual('YesB3YesB2', Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure ListPlus_Row_OpenEdit_Value()
    var
        Pg: TestPage "TP Lone Shp Get ListPlus Host";
    begin
        Initialize(true);
        Pg.OpenEdit();
        Assert.AreEqual('B2', Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure ListPlus_Row_OpenEdit_NextPrevious()
    var
        Pg: TestPage "TP Lone Shp Get ListPlus Host";
    begin
        Initialize(true);
        Pg.OpenEdit();
        Assert.AreEqual('YesB3YesB2', Format(Pg.Lines.Next()) + Pg.Lines.LineNo.Value() + Format(Pg.Lines.Previous()) + Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Quiet_OpenView_Lines_Visible()
    var
        Line: Record "TP Lone Shp Line";
        Pg: TestPage "TP Lone Shp Quiet Host";
    begin
        Initialize(false);
        Line."No." := 'A1';
        Line.Insert();
        Pg.OpenView();
        Assert.AreEqual('YesYes', Format(Pg.Lines.Visible()) + Format(Pg.Lines.LineNo.Visible()), 'what the page shows and logs');
    end;

    [Test]
    procedure Quiet_OpenView_Lines_Editable()
    var
        Line: Record "TP Lone Shp Line";
        Pg: TestPage "TP Lone Shp Quiet Host";
    begin
        Initialize(false);
        Line."No." := 'A1';
        Line.Insert();
        Pg.OpenView();
        Assert.AreEqual('NoNoYes', Format(Pg.Lines.Editable()) + Format(Pg.Lines.LineNo.Editable()) + Format(Pg.Lines.LineNo.Enabled()), 'what the page shows and logs');
    end;

    [Test]
    procedure Quiet_OpenView_Lines_Value()
    var
        Line: Record "TP Lone Shp Line";
        Pg: TestPage "TP Lone Shp Quiet Host";
    begin
        Initialize(false);
        Line."No." := 'A1';
        Line.Insert();
        Pg.OpenView();
        Assert.AreEqual('A1', Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Quiet_OpenView_Filled_Visible()
    var
        Line: Record "TP Lone Shp Line";
        Pg: TestPage "TP Lone Shp Quiet Host";
    begin
        Initialize(false);
        Line."No." := 'A1';
        Line.Insert();
        Pg.OpenView();
        Assert.AreEqual('YesYes', Format(Pg.Filled.Visible()) + Format(Pg.Filled.LineNo.Visible()), 'what the page shows and logs');
    end;

    [Test]
    procedure Quiet_OpenView_Filled_Editable()
    var
        Line: Record "TP Lone Shp Line";
        Pg: TestPage "TP Lone Shp Quiet Host";
    begin
        Initialize(false);
        Line."No." := 'A1';
        Line.Insert();
        Pg.OpenView();
        Assert.AreEqual('NoNoYes', Format(Pg.Filled.Editable()) + Format(Pg.Filled.LineNo.Editable()) + Format(Pg.Filled.LineNo.Enabled()), 'what the page shows and logs');
    end;

    [Test]
    procedure Quiet_OpenView_Filled_Value()
    var
        Line: Record "TP Lone Shp Line";
        Pg: TestPage "TP Lone Shp Quiet Host";
    begin
        Initialize(false);
        Line."No." := 'A1';
        Line.Insert();
        Pg.OpenView();
        Assert.AreEqual('B2', Pg.Filled.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Quiet_OpenView_HostValueClose()
    var
        Line: Record "TP Lone Shp Line";
        Shown: Text;
        Pg: TestPage "TP Lone Shp Quiet Host";
    begin
        Initialize(false);
        Line."No." := 'A1';
        Line.Insert();
        Pg.OpenView();
        Shown := Pg.HostNo.Value();
        Pg.Close();
        Assert.AreEqual('', Shown, 'what the page shows and logs');
    end;

    [Test]
    procedure Quiet_OpenEdit_Lines_Visible()
    var
        Line: Record "TP Lone Shp Line";
        Pg: TestPage "TP Lone Shp Quiet Host";
    begin
        Initialize(false);
        Line."No." := 'A1';
        Line.Insert();
        Pg.OpenEdit();
        Assert.AreEqual('YesYes', Format(Pg.Lines.Visible()) + Format(Pg.Lines.LineNo.Visible()), 'what the page shows and logs');
    end;

    [Test]
    procedure Quiet_OpenEdit_Lines_Editable()
    var
        Line: Record "TP Lone Shp Line";
        Pg: TestPage "TP Lone Shp Quiet Host";
    begin
        Initialize(false);
        Line."No." := 'A1';
        Line.Insert();
        Pg.OpenEdit();
        Assert.AreEqual('YesYesYes', Format(Pg.Lines.Editable()) + Format(Pg.Lines.LineNo.Editable()) + Format(Pg.Lines.LineNo.Enabled()), 'what the page shows and logs');
    end;

    [Test]
    procedure Quiet_OpenEdit_Lines_Value()
    var
        Line: Record "TP Lone Shp Line";
        Pg: TestPage "TP Lone Shp Quiet Host";
    begin
        Initialize(false);
        Line."No." := 'A1';
        Line.Insert();
        Pg.OpenEdit();
        Assert.AreEqual('A1', Pg.Lines.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Quiet_OpenEdit_Filled_Visible()
    var
        Line: Record "TP Lone Shp Line";
        Pg: TestPage "TP Lone Shp Quiet Host";
    begin
        Initialize(false);
        Line."No." := 'A1';
        Line.Insert();
        Pg.OpenEdit();
        Assert.AreEqual('YesYes', Format(Pg.Filled.Visible()) + Format(Pg.Filled.LineNo.Visible()), 'what the page shows and logs');
    end;

    [Test]
    procedure Quiet_OpenEdit_Filled_Editable()
    var
        Line: Record "TP Lone Shp Line";
        Pg: TestPage "TP Lone Shp Quiet Host";
    begin
        Initialize(false);
        Line."No." := 'A1';
        Line.Insert();
        Pg.OpenEdit();
        Assert.AreEqual('YesYesYes', Format(Pg.Filled.Editable()) + Format(Pg.Filled.LineNo.Editable()) + Format(Pg.Filled.LineNo.Enabled()), 'what the page shows and logs');
    end;

    [Test]
    procedure Quiet_OpenEdit_Filled_Value()
    var
        Line: Record "TP Lone Shp Line";
        Pg: TestPage "TP Lone Shp Quiet Host";
    begin
        Initialize(false);
        Line."No." := 'A1';
        Line.Insert();
        Pg.OpenEdit();
        Assert.AreEqual('B2', Pg.Filled.LineNo.Value(), 'what the page shows and logs');
    end;

    [Test]
    procedure Quiet_OpenEdit_HostValueClose()
    var
        Line: Record "TP Lone Shp Line";
        Shown: Text;
        Pg: TestPage "TP Lone Shp Quiet Host";
    begin
        Initialize(false);
        Line."No." := 'A1';
        Line.Insert();
        Pg.OpenEdit();
        Shown := Pg.HostNo.Value();
        Pg.Close();
        Assert.AreEqual('', Shown, 'what the page shows and logs');
    end;
}
