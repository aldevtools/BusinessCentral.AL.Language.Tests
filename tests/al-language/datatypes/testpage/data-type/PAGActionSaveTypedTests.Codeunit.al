// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert (60021); local objects in PAGActionSaveHostTriggers.al and PAGActionSaveTypedPages.al
// Probe: from al-runner issue 10566. Sibling of "APH Host Trigger Save Tests" (actions that calculate or write Rec).
// Question: a value is typed and the action changes nothing, or only calls CurrPage.Update. Is the typed value saved
//   before OnAction, and does CurrPage.Update cause a further save or trigger?
// Area: Document; with and without a part; no record trigger, OnAfterGetCurrRecord, OnFindRecord with OnNextRecord,
//   OnModifyRecord; typed field with and without OnValidate (Note logs V); actions Idle (nothing), Stay
//   (CurrPage.Update(false)), Push (CurrPage.Update(true)); OpenEdit and OpenView.
//   The log holds OnModify M(Description|Note), the action's start A(Description|Note of Rec|stored) and the page
//   triggers C, F, V and PM (OnModifyRecord).
// Found: one save before OnAction in every cell. The action and Close add no save.
// Not measured: Note typed with Stay or Push on the OnModifyRecord page; OpenView with other actions, pages or fields;
//   OnModifyRecord without a part or without OnAfterGetCurrRecord; OpenNew; other page types.

codeunit 92696 "APH Typed Action Save Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "APH Log";

    local procedure Seed(var Header: Record "APH Header")
    var
        Detail: Record "APH Detail";
        Id: Integer;
    begin
        Detail.DeleteAll();
        Header.DeleteAll();
        for Id := 2 downto 1 do begin
            Header.Init();
            Header.Id := Id;
            Header.Description := 'Original';
            Header.Note := 'Old note';
            Header.Insert();
            Detail.Id := Id;
            Detail."Related Code" := 'LINKED';
            Detail.Insert();
        end;
        Header.Get(1);
        Commit();
        Log.Reset();
    end;

    // After the action, Description was typed: what the page shows, the stored row and the log. The log is emptied.
    local procedure CheckDescription(ExpectedLog: Text; PageValue: Text)
    begin
        Assert.AreEqual('typed', PageValue, 'Description on the page');
        CheckStored('typed', 'Old note');
        Assert.AreEqual(ExpectedLog, Log.Get(), 'log');
        Log.Reset();
    end;

    // The same when Note was typed.
    local procedure CheckNote(ExpectedLog: Text; PageValue: Text)
    begin
        Assert.AreEqual('typed', PageValue, 'Note on the page');
        CheckStored('Original', 'typed');
        Assert.AreEqual(ExpectedLog, Log.Get(), 'log');
        Log.Reset();
    end;

    // After Close: the stored row again, and no trigger or write since the last check.
    local procedure CheckClosed(ExpectedDescription: Text; ExpectedNote: Text)
    begin
        CheckStored(ExpectedDescription, ExpectedNote);
        Assert.AreEqual('', Log.Get(), 'log of Close');
    end;

    local procedure CheckStored(ExpectedDescription: Text; ExpectedNote: Text)
    var
        Header: Record "APH Header";
    begin
        Header.Get(1);
        Assert.AreEqual(ExpectedDescription, Header.Description, 'stored Description');
        Assert.AreEqual(ExpectedNote, Header.Note, 'stored Note');
        Assert.AreEqual(1, Header.Saves, 'stored Saves');
    end;

    [Test]
    procedure None_Idle_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host None";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Idle.Invoke();
        CheckDescription('M(typed|Old note);A(typed|Old note|typed|Old note);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure None_Idle_Note()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host None";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Note.SetValue('typed');
        Host.Idle.Invoke();
        CheckNote('V;M(Original|typed);A(Original|typed|Original|typed);', Host.Note.Value());
        Host.Close();
        CheckClosed('Original', 'typed');
    end;

    [Test]
    procedure None_Stay_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host None";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Stay.Invoke();
        CheckDescription('M(typed|Old note);A(typed|Old note|typed|Old note);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure None_Stay_Note()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host None";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Note.SetValue('typed');
        Host.Stay.Invoke();
        CheckNote('V;M(Original|typed);A(Original|typed|Original|typed);', Host.Note.Value());
        Host.Close();
        CheckClosed('Original', 'typed');
    end;

    [Test]
    procedure None_Push_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host None";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Push.Invoke();
        CheckDescription('M(typed|Old note);A(typed|Old note|typed|Old note);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure None_Push_Note()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host None";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Note.SetValue('typed');
        Host.Push.Invoke();
        CheckNote('V;M(Original|typed);A(Original|typed|Original|typed);', Host.Note.Value());
        Host.Close();
        CheckClosed('Original', 'typed');
    end;

    [Test]
    procedure Curr_Idle_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Curr";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Idle.Invoke();
        CheckDescription('C(Original);C(Original);M(typed|Old note);A(typed|Old note|typed|Old note);C(typed);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure Curr_Idle_Note()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Curr";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Note.SetValue('typed');
        Host.Idle.Invoke();
        CheckNote('C(Original);C(Original);V;M(Original|typed);A(Original|typed|Original|typed);C(Original);', Host.Note.Value());
        Host.Close();
        CheckClosed('Original', 'typed');
    end;

    [Test]
    procedure Curr_Stay_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Curr";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Stay.Invoke();
        CheckDescription('C(Original);C(Original);M(typed|Old note);A(typed|Old note|typed|Old note);C(typed);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure Curr_Stay_Note()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Curr";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Note.SetValue('typed');
        Host.Stay.Invoke();
        CheckNote('C(Original);C(Original);V;M(Original|typed);A(Original|typed|Original|typed);C(Original);', Host.Note.Value());
        Host.Close();
        CheckClosed('Original', 'typed');
    end;

    [Test]
    procedure Curr_Push_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Curr";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Push.Invoke();
        CheckDescription('C(Original);C(Original);M(typed|Old note);A(typed|Old note|typed|Old note);C(typed);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure Curr_Push_Note()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Curr";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Note.SetValue('typed');
        Host.Push.Invoke();
        CheckNote('C(Original);C(Original);V;M(Original|typed);A(Original|typed|Original|typed);C(Original);', Host.Note.Value());
        Host.Close();
        CheckClosed('Original', 'typed');
    end;

    [Test]
    procedure Find_Idle_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Find";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Idle.Invoke();
        CheckDescription('F(=><);F(-);M(typed|Old note);A(typed|Old note|typed|Old note);F(=);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure Find_Idle_Note()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Find";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Note.SetValue('typed');
        Host.Idle.Invoke();
        CheckNote('F(=><);F(-);V;M(Original|typed);A(Original|typed|Original|typed);F(=);', Host.Note.Value());
        Host.Close();
        CheckClosed('Original', 'typed');
    end;

    [Test]
    procedure Find_Stay_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Find";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Stay.Invoke();
        CheckDescription('F(=><);F(-);M(typed|Old note);A(typed|Old note|typed|Old note);F(=);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure Find_Stay_Note()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Find";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Note.SetValue('typed');
        Host.Stay.Invoke();
        CheckNote('F(=><);F(-);V;M(Original|typed);A(Original|typed|Original|typed);F(=);', Host.Note.Value());
        Host.Close();
        CheckClosed('Original', 'typed');
    end;

    [Test]
    procedure Find_Push_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Find";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Push.Invoke();
        CheckDescription('F(=><);F(-);M(typed|Old note);A(typed|Old note|typed|Old note);F(=);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure Find_Push_Note()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Find";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Note.SetValue('typed');
        Host.Push.Invoke();
        CheckNote('F(=><);F(-);V;M(Original|typed);A(Original|typed|Original|typed);F(=);', Host.Note.Value());
        Host.Close();
        CheckClosed('Original', 'typed');
    end;

    [Test]
    procedure SoloNone_Idle_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Solo None";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Idle.Invoke();
        CheckDescription('M(typed|Old note);A(typed|Old note|typed|Old note);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure SoloNone_Idle_Note()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Solo None";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Note.SetValue('typed');
        Host.Idle.Invoke();
        CheckNote('V;M(Original|typed);A(Original|typed|Original|typed);', Host.Note.Value());
        Host.Close();
        CheckClosed('Original', 'typed');
    end;

    [Test]
    procedure SoloNone_Stay_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Solo None";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Stay.Invoke();
        CheckDescription('M(typed|Old note);A(typed|Old note|typed|Old note);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure SoloNone_Stay_Note()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Solo None";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Note.SetValue('typed');
        Host.Stay.Invoke();
        CheckNote('V;M(Original|typed);A(Original|typed|Original|typed);', Host.Note.Value());
        Host.Close();
        CheckClosed('Original', 'typed');
    end;

    [Test]
    procedure SoloNone_Push_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Solo None";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Push.Invoke();
        CheckDescription('M(typed|Old note);A(typed|Old note|typed|Old note);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure SoloNone_Push_Note()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Solo None";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Note.SetValue('typed');
        Host.Push.Invoke();
        CheckNote('V;M(Original|typed);A(Original|typed|Original|typed);', Host.Note.Value());
        Host.Close();
        CheckClosed('Original', 'typed');
    end;

    [Test]
    procedure SoloCurr_Idle_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Solo Curr";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Idle.Invoke();
        CheckDescription('C(Original);C(Original);M(typed|Old note);A(typed|Old note|typed|Old note);C(typed);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure SoloCurr_Idle_Note()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Solo Curr";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Note.SetValue('typed');
        Host.Idle.Invoke();
        CheckNote('C(Original);C(Original);V;M(Original|typed);A(Original|typed|Original|typed);C(Original);', Host.Note.Value());
        Host.Close();
        CheckClosed('Original', 'typed');
    end;

    [Test]
    procedure SoloCurr_Stay_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Solo Curr";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Stay.Invoke();
        CheckDescription('C(Original);C(Original);M(typed|Old note);A(typed|Old note|typed|Old note);C(typed);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure SoloCurr_Stay_Note()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Solo Curr";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Note.SetValue('typed');
        Host.Stay.Invoke();
        CheckNote('C(Original);C(Original);V;M(Original|typed);A(Original|typed|Original|typed);C(Original);', Host.Note.Value());
        Host.Close();
        CheckClosed('Original', 'typed');
    end;

    [Test]
    procedure SoloCurr_Push_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Solo Curr";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Push.Invoke();
        CheckDescription('C(Original);C(Original);M(typed|Old note);A(typed|Old note|typed|Old note);C(typed);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure SoloCurr_Push_Note()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Solo Curr";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Note.SetValue('typed');
        Host.Push.Invoke();
        CheckNote('C(Original);C(Original);V;M(Original|typed);A(Original|typed|Original|typed);C(Original);', Host.Note.Value());
        Host.Close();
        CheckClosed('Original', 'typed');
    end;

    [Test]
    procedure SoloFind_Idle_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Solo Find";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Idle.Invoke();
        CheckDescription('F(=><);F(-);M(typed|Old note);A(typed|Old note|typed|Old note);F(=);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure SoloFind_Idle_Note()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Solo Find";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Note.SetValue('typed');
        Host.Idle.Invoke();
        CheckNote('F(=><);F(-);V;M(Original|typed);A(Original|typed|Original|typed);F(=);', Host.Note.Value());
        Host.Close();
        CheckClosed('Original', 'typed');
    end;

    [Test]
    procedure SoloFind_Stay_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Solo Find";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Stay.Invoke();
        CheckDescription('F(=><);F(-);M(typed|Old note);A(typed|Old note|typed|Old note);F(=);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure SoloFind_Stay_Note()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Solo Find";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Note.SetValue('typed');
        Host.Stay.Invoke();
        CheckNote('F(=><);F(-);V;M(Original|typed);A(Original|typed|Original|typed);F(=);', Host.Note.Value());
        Host.Close();
        CheckClosed('Original', 'typed');
    end;

    [Test]
    procedure SoloFind_Push_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Solo Find";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Push.Invoke();
        CheckDescription('F(=><);F(-);M(typed|Old note);A(typed|Old note|typed|Old note);F(=);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure SoloFind_Push_Note()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Solo Find";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Note.SetValue('typed');
        Host.Push.Invoke();
        CheckNote('F(=><);F(-);V;M(Original|typed);A(Original|typed|Original|typed);F(=);', Host.Note.Value());
        Host.Close();
        CheckClosed('Original', 'typed');
    end;

    [Test]
    procedure Guard_Idle_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Guard";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Idle.Invoke();
        CheckDescription('C(Original);C(Original);PM;M(typed|Old note);A(typed|Old note|typed|Old note);C(typed);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure Guard_Idle_Note()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Guard";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Note.SetValue('typed');
        Host.Idle.Invoke();
        CheckNote('C(Original);C(Original);V;PM;M(Original|typed);A(Original|typed|Original|typed);C(Original);', Host.Note.Value());
        Host.Close();
        CheckClosed('Original', 'typed');
    end;

    [Test]
    procedure Guard_Stay_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Guard";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Stay.Invoke();
        CheckDescription('C(Original);C(Original);PM;M(typed|Old note);A(typed|Old note|typed|Old note);C(typed);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure Guard_Push_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Guard";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Push.Invoke();
        CheckDescription('C(Original);C(Original);PM;M(typed|Old note);A(typed|Old note|typed|Old note);C(typed);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure Curr_OpenView_Idle_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Curr";
    begin
        Seed(Header);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Idle.Invoke();
        CheckDescription('C(Original);C(Original);M(typed|Old note);A(typed|Old note|typed|Old note);C(typed);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;

    [Test]
    procedure None_OpenView_Idle_Description()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host None";
    begin
        Seed(Header);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.Description.SetValue('typed');
        Host.Idle.Invoke();
        CheckDescription('M(typed|Old note);A(typed|Old note|typed|Old note);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note');
    end;
}
