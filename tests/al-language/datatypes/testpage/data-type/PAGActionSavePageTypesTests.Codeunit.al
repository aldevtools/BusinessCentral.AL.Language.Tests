// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert (60021), table 69910 "PAG Doc Action Header" with its extension FlowFields,
//   table 69912 "PAG Doc Action Detail"; local objects in PAGActionSavePageTypes.al
// Probe: from al-runner issue 10566. Sibling of "PAG DocumentFlowField Tests" (Document with parts, OpenView).
// Question: after a page action that calculates a FlowField of Rec, how often is the row modified?
// Area: Card, List, Worksheet, ListPlus, ListPart (alone and in a host page) and Document; OpenView and OpenEdit with nothing
//   typed; calculate only, Modify then calculate, change a stored field with and without a calculation, write through another
//   record with and without Commit, assign the FlowField; after GoToKey, Next, a first action; modal and trapped pages;
//   OnModifyRecord of the page. Each test logs the table's OnModify (T) and the page's OnModifyRecord (P.MODR) after the
//   action and after Close. A typed value before the action is in "APH Host Trigger Save Tests".
// Found: an action that only calculates or assigns a FlowField modifies nothing. The action's own write stays, and there is
//   no second Modify. A changed stored field that is not written: saved in OpenEdit, not saved in OpenView. The page's
//   OnModifyRecord runs exactly when the page saves. An action of a ListPart opened on its own is not found on the page.
// Not measured: a changed stored field on List, Worksheet and ListPlus; an action of a ListPart that changes a stored field.
// BC versions: 27.5+

codeunit 92680 "APS Page Type Save Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "APS Log";
        ModalPageValue: Text;

    local procedure Seed(var Header: Record "PAG Doc Action Header")
    var
        Detail: Record "PAG Doc Action Detail";
    begin
        Detail.DeleteAll();
        Header.DeleteAll();
        AddRow(2);
        AddRow(1);
        Header.Get(1);
        Commit();
        Log.Reset();
    end;

    local procedure AddRow(Id: Integer)
    var
        Header: Record "PAG Doc Action Header";
        Detail: Record "PAG Doc Action Detail";
    begin
        Header.Id := Id;
        Header.Description := 'Original';
        Header.Insert();
        Detail.Id := Id;
        Detail."Related Code" := 'LINKED';
        Detail.Insert();
    end;

    // The log, the stored row of Id and what the page shows.
    local procedure Check(Id: Integer; ExpectedLog: Text; ExpectedDescription: Text; ExpectedSaves: Integer; PageValue: Text)
    var
        Header: Record "PAG Doc Action Header";
    begin
        Assert.AreEqual(ExpectedLog, Log.Get(), 'modify log');
        Header.Get(Id);
        Assert.AreEqual(ExpectedDescription, Header.Description, 'stored Description');
        Assert.AreEqual(ExpectedSaves, Header.Saves, 'stored Saves');
        Assert.AreEqual(ExpectedDescription, PageValue, 'Description on the page');
    end;

    // After Close: the log and the stored row again.
    local procedure CheckClosed(Id: Integer; ExpectedLog: Text; ExpectedDescription: Text; ExpectedSaves: Integer)
    begin
        Check(Id, ExpectedLog, ExpectedDescription, ExpectedSaves, ExpectedDescription);
    end;

    // The action only calculates a FlowField that the page does not show: no save.
    [Test]
    procedure CalcOnly_Card_OpenEdit_NoSave()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Card";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.CalcOnly.Invoke();
        Check(1, '', 'Original', 0, Host.Description.Value());
        Host.Close();
        CheckClosed(1, '', 'Original', 0);
    end;

    [Test]
    procedure CalcOnly_List_OpenEdit_NoSave()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS List";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.CalcOnly.Invoke();
        Check(1, '', 'Original', 0, Host.Description.Value());
        Host.Close();
        CheckClosed(1, '', 'Original', 0);
    end;

    [Test]
    procedure CalcOnly_Worksheet_OpenEdit_NoSave()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Worksheet";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.CalcOnly.Invoke();
        Check(1, '', 'Original', 0, Host.Description.Value());
        Host.Close();
        CheckClosed(1, '', 'Original', 0);
    end;

    [Test]
    procedure CalcOnly_ListPlus_OpenEdit_NoSave()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS ListPlus";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.CalcOnly.Invoke();
        Check(1, '', 'Original', 0, Host.Description.Value());
        Host.Close();
        CheckClosed(1, '', 'Original', 0);
    end;

    [Test]
    procedure CalcOnly_ListPartOpenedAlone_OpenEdit()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS ListPart";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        asserterror Host.CalcOnly.Invoke();
        Assert.ExpectedError('is not found on the page');
    end;

    // The same action on the ListPart shown in a host page: no save.
    [Test]
    procedure CalcOnly_ListPartInHost_OpenEdit()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Part Host";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Lines.CalcOnly.Invoke();
        Check(1, '', 'Original', 0, Host.Lines.Description.Value());
        Host.Close();
        CheckClosed(1, '', 'Original', 0);
    end;

    [Test]
    procedure CalcOnly_Card_OpenView_NoSave()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Card";
    begin
        Seed(Header);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.CalcOnly.Invoke();
        Check(1, '', 'Original', 0, Host.Description.Value());
        Host.Close();
        CheckClosed(1, '', 'Original', 0);
    end;

    [Test]
    procedure CalcOnly_List_OpenView_NoSave()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS List";
    begin
        Seed(Header);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.CalcOnly.Invoke();
        Check(1, '', 'Original', 0, Host.Description.Value());
        Host.Close();
        CheckClosed(1, '', 'Original', 0);
    end;

    [Test]
    procedure CalcOnly_Document_OpenView_NoSave()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Document";
    begin
        Seed(Header);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.CalcOnly.Invoke();
        Check(1, '', 'Original', 0, Host.Description.Value());
        Host.Close();
        CheckClosed(1, '', 'Original', 0);
    end;

    // The action modifies Rec and then calculates: only the action's own Modify.
    [Test]
    procedure ModifyAndCalc_Card_OpenEdit_OneModify()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Card";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.ModifyAndCalc.Invoke();
        Check(1, 'T(Modified by action);', 'Modified by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(1, 'T(Modified by action);', 'Modified by action', 1);
    end;

    [Test]
    procedure ModifyAndCalc_List_OpenEdit_OneModify()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS List";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.ModifyAndCalc.Invoke();
        Check(1, 'T(Modified by action);', 'Modified by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(1, 'T(Modified by action);', 'Modified by action', 1);
    end;

    [Test]
    procedure ModifyAndCalc_Card_OpenView_OneModify()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Card";
    begin
        Seed(Header);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.ModifyAndCalc.Invoke();
        Check(1, 'T(Modified by action);', 'Modified by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(1, 'T(Modified by action);', 'Modified by action', 1);
    end;

    [Test]
    procedure ModifyAndCalc_List_OpenView_OneModify()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS List";
    begin
        Seed(Header);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.ModifyAndCalc.Invoke();
        Check(1, 'T(Modified by action);', 'Modified by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(1, 'T(Modified by action);', 'Modified by action', 1);
    end;

    // The action writes the row through another record without Commit: that write stays, no second one.
    [Test]
    procedure WriteNoCommit_Document_OpenView_OneModify()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Document";
    begin
        Seed(Header);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteNoCommit.Invoke();
        Check(1, 'T(Stored by action);', 'Stored by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(1, 'T(Stored by action);', 'Stored by action', 1);
    end;

    [Test]
    procedure WriteNoCommit_Card_OpenView_OneModify()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Card";
    begin
        Seed(Header);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteNoCommit.Invoke();
        Check(1, 'T(Stored by action);', 'Stored by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(1, 'T(Stored by action);', 'Stored by action', 1);
    end;

    [Test]
    procedure WriteNoCommit_Document_OpenEdit_OneModify()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Document";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.WriteNoCommit.Invoke();
        Check(1, 'T(Stored by action);', 'Stored by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(1, 'T(Stored by action);', 'Stored by action', 1);
    end;

    [Test]
    procedure WriteNoCommit_Card_OpenEdit_OneModify()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Card";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.WriteNoCommit.Invoke();
        Check(1, 'T(Stored by action);', 'Stored by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(1, 'T(Stored by action);', 'Stored by action', 1);
    end;

    // Committed write through another record, OpenEdit, nothing typed.
    [Test]
    procedure WriteCommit_Document_OpenEdit_OneModify()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Document";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.WriteCommit.Invoke();
        Check(1, 'T(Stored by action);', 'Stored by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(1, 'T(Stored by action);', 'Stored by action', 1);
    end;

    [Test]
    procedure WriteCommit_Card_OpenEdit_OneModify()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Card";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.WriteCommit.Invoke();
        Check(1, 'T(Stored by action);', 'Stored by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(1, 'T(Stored by action);', 'Stored by action', 1);
    end;

    [Test]
    procedure WriteCommit_List_OpenEdit_OneModify()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS List";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.WriteCommit.Invoke();
        Check(1, 'T(Stored by action);', 'Stored by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(1, 'T(Stored by action);', 'Stored by action', 1);
    end;

    // The action changes a stored field and calculates, and writes nothing itself: saved in OpenEdit, dropped in OpenView.
    [Test]
    procedure ChangeAndCalc_Document_OpenEdit_Saved()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Document";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.ChangeAndCalc.Invoke();
        Check(1, 'T(Changed by action);', 'Changed by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(1, 'T(Changed by action);', 'Changed by action', 1);
    end;

    [Test]
    procedure ChangeAndCalc_Card_OpenEdit_Saved()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Card";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.ChangeAndCalc.Invoke();
        Check(1, 'T(Changed by action);', 'Changed by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(1, 'T(Changed by action);', 'Changed by action', 1);
    end;

    [Test]
    procedure ChangeAndCalc_Document_OpenView_NotSaved()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Document";
    begin
        Seed(Header);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.ChangeAndCalc.Invoke();
        Check(1, '', 'Original', 0, Host.Description.Value());
        Host.Close();
        CheckClosed(1, '', 'Original', 0);
    end;

    [Test]
    procedure ChangeAndCalc_Card_OpenView_NotSaved()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Card";
    begin
        Seed(Header);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.ChangeAndCalc.Invoke();
        Check(1, '', 'Original', 0, Host.Description.Value());
        Host.Close();
        CheckClosed(1, '', 'Original', 0);
    end;

    // Control: a Document without parts, OpenView, committed write ("PAG DocumentFlowField Tests" pins it with parts).
    [Test]
    procedure Control_Document_OpenView_WriteCommit_OneModify()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Document";
    begin
        Seed(Header);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteCommit.Invoke();
        Check(1, 'T(Stored by action);', 'Stored by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(1, 'T(Stored by action);', 'Stored by action', 1);
    end;

    // Other calls before the action.
    [Test]
    procedure Calls_GoToKeyAndRead_WriteCommit_OneModify()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Document";
    begin
        Seed(Header);
        Host.OpenView();
        Host.GoToKey(2);
        Assert.AreEqual('Original', Host.Description.Value(), 'read before the action');
        Host.WriteCommit.Invoke();
        Check(2, 'T(Stored by action);', 'Stored by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(2, 'T(Stored by action);', 'Stored by action', 1);
    end;

    [Test]
    procedure Calls_Next_WriteCommit_OneModify()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Document";
    begin
        Seed(Header);
        Host.OpenView();
        Host.GoToRecord(Header);
        Assert.IsTrue(Host.Next(), 'Next');
        Assert.AreEqual('2', Host.Id.Value(), 'Id after Next');
        Host.WriteCommit.Invoke();
        Check(2, 'T(Stored by action);', 'Stored by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(2, 'T(Stored by action);', 'Stored by action', 1);
    end;

    [Test]
    procedure Calls_SecondAction_WriteCommit_TwoModifies()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Document";
    begin
        Seed(Header);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteCommit.Invoke();
        Assert.AreEqual('T(Stored by action);', Log.Get(), 'log after the first action');
        Host.WriteCommit.Invoke();
        Check(1, 'T(Stored by action);T(Stored by action);', 'Stored by action', 2, Host.Description.Value());
        Host.Close();
        CheckClosed(1, 'T(Stored by action);T(Stored by action);', 'Stored by action', 2);
    end;

    [Test]
    [HandlerFunctions('WriteCommitInModalPage')]
    procedure Modal_Document_WriteCommit_OneModify()
    var
        Header: Record "PAG Doc Action Header";
    begin
        Seed(Header);
        Page.RunModal(Page::"APS Document", Header);
        Check(1, 'T(Stored by action);', 'Stored by action', 1, ModalPageValue);
    end;

    [ModalPageHandler]
    procedure WriteCommitInModalPage(var Host: TestPage "APS Document")
    begin
        Host.WriteCommit.Invoke();
        Check(1, 'T(Stored by action);', 'Stored by action', 1, Host.Description.Value());
        ModalPageValue := Host.Description.Value();
        Host.OK().Invoke();
    end;

    [Test]
    procedure Trap_Document_WriteCommit_OneModify()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Document";
    begin
        Seed(Header);
        Host.Trap();
        Page.Run(Page::"APS Document", Header);
        Host.WriteCommit.Invoke();
        Check(1, 'T(Stored by action);', 'Stored by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(1, 'T(Stored by action);', 'Stored by action', 1);
    end;

    // The action assigns a FlowField of Rec on a Card.
    [Test]
    procedure AssignFlowField_Card_OpenEdit_NoSave()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Card";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.AssignOnly.Invoke();
        Check(1, '', 'Original', 0, Host.Description.Value());
        Host.Close();
        CheckClosed(1, '', 'Original', 0);
    end;

    [Test]
    procedure AssignFlowFieldAndWrite_Card_OpenView_OneModify()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Card";
    begin
        Seed(Header);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.AssignAndWrite.Invoke();
        Check(1, 'T(Stored by action);', 'Stored by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(1, 'T(Stored by action);', 'Stored by action', 1);
    end;

    // The page has OnModifyRecord: it does not run when the action only calculates.
    [Test]
    procedure ModifyTrigger_Document_CalcOnly_NoSave()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Document ModifyTrg";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.CalcOnly.Invoke();
        Check(1, '', 'Original', 0, Host.Description.Value());
        Host.Close();
        CheckClosed(1, '', 'Original', 0);
    end;

    [Test]
    procedure ModifyTrigger_Card_CalcOnly_NoSave()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Card ModifyTrg";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.CalcOnly.Invoke();
        Check(1, '', 'Original', 0, Host.Description.Value());
        Host.Close();
        CheckClosed(1, '', 'Original', 0);
    end;

    // Control for the two tests above: a changed stored field reaches the page's OnModifyRecord.
    [Test]
    procedure ModifyTrigger_Document_ChangeAndCalc_OpenEdit()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Document ModifyTrg";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.ChangeAndCalc.Invoke();
        Check(1, 'P.MODR(Changed by action);T(Changed by action);', 'Changed by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(1, 'P.MODR(Changed by action);T(Changed by action);', 'Changed by action', 1);
    end;

    [Test]
    procedure ModifyTrigger_Card_ChangeAndCalc_OpenEdit()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Card ModifyTrg";
    begin
        Seed(Header);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.ChangeAndCalc.Invoke();
        Check(1, 'P.MODR(Changed by action);T(Changed by action);', 'Changed by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(1, 'P.MODR(Changed by action);T(Changed by action);', 'Changed by action', 1);
    end;

    [Test]
    procedure ModifyTrigger_Document_WriteCommit_OpenView_NotRun()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Document ModifyTrg";
    begin
        Seed(Header);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteCommit.Invoke();
        Check(1, 'T(Stored by action);', 'Stored by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(1, 'T(Stored by action);', 'Stored by action', 1);
    end;

    [Test]
    procedure ModifyTrigger_Card_WriteCommit_OpenView_NotRun()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Card ModifyTrg";
    begin
        Seed(Header);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteCommit.Invoke();
        Check(1, 'T(Stored by action);', 'Stored by action', 1, Host.Description.Value());
        Host.Close();
        CheckClosed(1, 'T(Stored by action);', 'Stored by action', 1);
    end;

    // The same change without a CalcFields, in OpenView.
    [Test]
    procedure ChangeOnly_Document_OpenView()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Document";
    begin
        Seed(Header);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.ChangeOnly.Invoke();
        Check(1, '', 'Original', 0, Host.Description.Value());
        Host.Close();
        CheckClosed(1, '', 'Original', 0);
    end;

    [Test]
    procedure ChangeOnly_Card_OpenView()
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "APS Card";
    begin
        Seed(Header);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.ChangeOnly.Invoke();
        Check(1, '', 'Original', 0, Host.Description.Value());
        Host.Close();
        CheckClosed(1, '', 'Original', 0);
    end;
}
