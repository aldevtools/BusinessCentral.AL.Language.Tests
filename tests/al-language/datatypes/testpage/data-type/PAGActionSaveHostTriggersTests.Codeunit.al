// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert (60021); local objects in PAGActionSaveHostTriggers.al and PAGActionSaveTypedPages.al
// Probe: from al-runner issue 10566. Sibling of "APS Page Type Save Tests" (nothing typed).
// Question: a value is typed in a Document header and then an action is invoked. When is the typed value saved, and how
//   often is the row modified? Does the answer depend on the record triggers of the page, on a part, or on the action?
// Area: GoToRecord, SetValue, one action, read, Close. Two groups.
//   (1) OpenEdit, a ListPart on the page, Description typed; host pages with no record trigger, OnAfterGetCurrRecord,
//   OnAfterGetRecord, both, OnFindRecord with OnNextRecord; actions that only calculate, write another field and write
//   the typed field. The log adds SV (before SetValue) and INV (before the action).
//   (2) actions Idle (nothing), Stay (CurrPage.Update(false)), Push (CurrPage.Update(true)); with and without a part;
//   no record trigger, OnAfterGetCurrRecord, OnFindRecord with OnNextRecord, OnModifyRecord; typed field with and
//   without OnValidate (Note logs V); OpenEdit and OpenView.
//   The log holds OnModify M(Description|Note), the action's start A(Rec|stored: in group 2 Description|Note of each)
//   and the page triggers R, C, F, N, V and PM (OnModifyRecord).
// Found: the typed value is saved before OnAction in every test. An action that changes nothing or calculates causes no
//   further save, nor does CurrPage.Update. An action that writes Rec itself causes its own save and no further one.
// Not measured: an action that assigns a second field without Modify after a typed value; in group 2, Note typed with
//   Stay or Push on the OnModifyRecord page, OpenView with other actions, pages or fields, OnModifyRecord without a part
//   or without OnAfterGetCurrRecord; OpenNew; other page types.

codeunit 92695 "APH Host Trigger Save Tests"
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

    // After the action: what the page shows, the stored row and the log. The log is emptied.
    local procedure Check(ExpectedDescription: Text; ExpectedNote: Text; ExpectedSaves: Integer; ExpectedLog: Text; PageValue: Text)
    begin
        Assert.AreEqual(ExpectedDescription, PageValue, 'Description on the page');
        CheckStored(ExpectedDescription, ExpectedNote, ExpectedSaves);
        Assert.AreEqual(ExpectedLog, Log.Get(), 'log');
        Log.Reset();
    end;

    // The same for the actions that change nothing, after Description was typed.
    local procedure CheckDescription(ExpectedLog: Text; PageValue: Text)
    begin
        Assert.AreEqual('typed', PageValue, 'Description on the page');
        CheckStored('typed', 'Old note', 1);
        Assert.AreEqual(ExpectedLog, Log.Get(), 'log');
        Log.Reset();
    end;

    // The same when Note was typed.
    local procedure CheckNote(ExpectedLog: Text; PageValue: Text)
    begin
        Assert.AreEqual('typed', PageValue, 'Note on the page');
        CheckStored('Original', 'typed', 1);
        Assert.AreEqual(ExpectedLog, Log.Get(), 'log');
        Log.Reset();
    end;

    // After Close: the stored row again, and no trigger or write since the last check.
    local procedure CheckClosed(ExpectedDescription: Text; ExpectedNote: Text; ExpectedSaves: Integer)
    begin
        CheckStored(ExpectedDescription, ExpectedNote, ExpectedSaves);
        Assert.AreEqual('', Log.Get(), 'log of Close');
    end;

    local procedure CheckStored(ExpectedDescription: Text; ExpectedNote: Text; ExpectedSaves: Integer)
    var
        Header: Record "APH Header";
    begin
        Header.Get(1);
        Assert.AreEqual(ExpectedDescription, Header.Description, 'stored Description');
        Assert.AreEqual(ExpectedNote, Header.Note, 'stored Note');
        Assert.AreEqual(ExpectedSaves, Header.Saves, 'stored Saves');
    end;

    [Test]
    procedure None_CalcOnly()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host None";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Log.Add('SV');
        Host.Description.SetValue('typed');
        Log.Add('INV');
        Host.CalcOnly.Invoke();
        Check('typed', 'Old note', 1, 'SV;INV;M(typed|Old note);A(typed|typed);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note', 1);
    end;

    [Test]
    procedure None_WriteOther()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host None";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Log.Add('SV');
        Host.Description.SetValue('typed');
        Log.Add('INV');
        Host.WriteOther.Invoke();
        Check('typed', 'By action', 2, 'SV;INV;M(typed|Old note);A(typed|typed);M(typed|By action);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'By action', 2);
    end;

    [Test]
    procedure None_WriteTyped()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host None";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Log.Add('SV');
        Host.Description.SetValue('typed');
        Log.Add('INV');
        Host.WriteTyped.Invoke();
        Check('By action', 'Old note', 2, 'SV;INV;M(typed|Old note);A(typed|typed);M(By action|Old note);', Host.Description.Value());
        Host.Close();
        CheckClosed('By action', 'Old note', 2);
    end;

    [Test]
    procedure Curr_CalcOnly()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Curr";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Log.Add('SV');
        Host.Description.SetValue('typed');
        Log.Add('INV');
        Host.CalcOnly.Invoke();
        Check('typed', 'Old note', 1, 'C(Original);C(Original);SV;INV;M(typed|Old note);A(typed|typed);C(typed);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note', 1);
    end;

    [Test]
    procedure Curr_WriteOther()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Curr";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Log.Add('SV');
        Host.Description.SetValue('typed');
        Log.Add('INV');
        Host.WriteOther.Invoke();
        Check('typed', 'By action', 2, 'C(Original);C(Original);SV;INV;M(typed|Old note);A(typed|typed);M(typed|By action);C(typed);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'By action', 2);
    end;

    [Test]
    procedure Curr_WriteTyped()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Curr";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Log.Add('SV');
        Host.Description.SetValue('typed');
        Log.Add('INV');
        Host.WriteTyped.Invoke();
        Check('By action', 'Old note', 2, 'C(Original);C(Original);SV;INV;M(typed|Old note);A(typed|typed);M(By action|Old note);C(By action);', Host.Description.Value());
        Host.Close();
        CheckClosed('By action', 'Old note', 2);
    end;

    [Test]
    procedure Rec_CalcOnly()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Rec";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Log.Add('SV');
        Host.Description.SetValue('typed');
        Log.Add('INV');
        Host.CalcOnly.Invoke();
        Check('typed', 'Old note', 1, 'R(Original);R(Original);SV;INV;M(typed|Old note);R(typed);A(typed|typed);R(typed);R(typed);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note', 1);
    end;

    [Test]
    procedure Rec_WriteOther()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Rec";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Log.Add('SV');
        Host.Description.SetValue('typed');
        Log.Add('INV');
        Host.WriteOther.Invoke();
        Check('typed', 'By action', 2, 'R(Original);R(Original);SV;INV;M(typed|Old note);R(typed);A(typed|typed);M(typed|By action);R(typed);R(typed);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'By action', 2);
    end;

    [Test]
    procedure Rec_WriteTyped()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Rec";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Log.Add('SV');
        Host.Description.SetValue('typed');
        Log.Add('INV');
        Host.WriteTyped.Invoke();
        Check('By action', 'Old note', 2, 'R(Original);R(Original);SV;INV;M(typed|Old note);R(typed);A(typed|typed);M(By action|Old note);R(By action);R(By action);', Host.Description.Value());
        Host.Close();
        CheckClosed('By action', 'Old note', 2);
    end;

    [Test]
    procedure Both_CalcOnly()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Both";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Log.Add('SV');
        Host.Description.SetValue('typed');
        Log.Add('INV');
        Host.CalcOnly.Invoke();
        Check('typed', 'Old note', 1, 'R(Original);C(Original);R(Original);C(Original);SV;INV;M(typed|Old note);R(typed);A(typed|typed);R(typed);R(typed);C(typed);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note', 1);
    end;

    [Test]
    procedure Both_WriteOther()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Both";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Log.Add('SV');
        Host.Description.SetValue('typed');
        Log.Add('INV');
        Host.WriteOther.Invoke();
        Check('typed', 'By action', 2, 'R(Original);C(Original);R(Original);C(Original);SV;INV;M(typed|Old note);R(typed);A(typed|typed);M(typed|By action);R(typed);R(typed);C(typed);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'By action', 2);
    end;

    [Test]
    procedure Both_WriteTyped()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Both";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Log.Add('SV');
        Host.Description.SetValue('typed');
        Log.Add('INV');
        Host.WriteTyped.Invoke();
        Check('By action', 'Old note', 2, 'R(Original);C(Original);R(Original);C(Original);SV;INV;M(typed|Old note);R(typed);A(typed|typed);M(By action|Old note);R(By action);R(By action);C(By action);', Host.Description.Value());
        Host.Close();
        CheckClosed('By action', 'Old note', 2);
    end;

    [Test]
    procedure Find_CalcOnly()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Find";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Log.Add('SV');
        Host.Description.SetValue('typed');
        Log.Add('INV');
        Host.CalcOnly.Invoke();
        Check('typed', 'Old note', 1, 'F(=><);F(-);SV;INV;M(typed|Old note);A(typed|typed);F(=);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'Old note', 1);
    end;

    [Test]
    procedure Find_WriteOther()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Find";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Log.Add('SV');
        Host.Description.SetValue('typed');
        Log.Add('INV');
        Host.WriteOther.Invoke();
        Check('typed', 'By action', 2, 'F(=><);F(-);SV;INV;M(typed|Old note);A(typed|typed);M(typed|By action);F(=);', Host.Description.Value());
        Host.Close();
        CheckClosed('typed', 'By action', 2);
    end;

    [Test]
    procedure Find_WriteTyped()
    var
        Header: Record "APH Header";
        Host: TestPage "APH Host Find";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Log.Add('SV');
        Host.Description.SetValue('typed');
        Log.Add('INV');
        Host.WriteTyped.Invoke();
        Check('By action', 'Old note', 2, 'F(=><);F(-);SV;INV;M(typed|Old note);A(typed|typed);M(By action|Old note);F(=);', Host.Description.Value());
        Host.Close();
        CheckClosed('By action', 'Old note', 2);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('Original', 'typed', 1);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('Original', 'typed', 1);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('Original', 'typed', 1);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('Original', 'typed', 1);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('Original', 'typed', 1);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('Original', 'typed', 1);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('Original', 'typed', 1);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('Original', 'typed', 1);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('Original', 'typed', 1);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('Original', 'typed', 1);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('Original', 'typed', 1);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('Original', 'typed', 1);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('Original', 'typed', 1);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('Original', 'typed', 1);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('Original', 'typed', 1);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('Original', 'typed', 1);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('Original', 'typed', 1);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('Original', 'typed', 1);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('Original', 'typed', 1);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('typed', 'Old note', 1);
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
        CheckClosed('typed', 'Old note', 1);
    end;
}
