// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert (60021); local objects in PAGActionSaveHostTriggers.al
// Probe: from al-runner issue 10566. Sibling of "APS Page Type Save Tests" (nothing typed).
// Question: a value is typed in a Document header and then an action is invoked. When is the typed value saved, and how
//   often is the row modified? Does the answer depend on the record triggers of the page?
// Area: OpenEdit, GoToRecord, SetValue, one action, read, Close; a Document with a ListPart; host pages with no record
//   trigger, OnAfterGetCurrRecord, OnAfterGetRecord, both, OnFindRecord with OnNextRecord; actions that only calculate,
//   write another field and write the typed field. The log holds the table's OnModify M(Description|Note), the action's
//   start A(Rec|stored) and the page triggers R, C, F, N.
// Found: the typed value is saved before OnAction in all five pages. An action that only calculates causes no further
//   save. An action that writes Rec itself causes its own save and no further one, also when it writes the typed field.
// Not measured: an action that assigns a second field without Modify after a typed value; OpenNew; other page types.
//   OnModifyRecord of the page and a page without a part are in "APH Typed Action Save Tests", with other actions.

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
}
