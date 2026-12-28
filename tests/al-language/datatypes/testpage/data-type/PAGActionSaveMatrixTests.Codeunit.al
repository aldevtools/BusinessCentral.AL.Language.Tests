// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert (60021); local objects in PAGActionSaveMatrix.al and PAGActionSaveHostTriggers.al
// Probe: from al-runner issue 10566. Sibling of "APH Host Trigger Save Tests".
// Question: when does a Document page save its row around an action, by record trigger, OnModifyRecord, open mode and
//   source kind?
// Area: GoToRecord, one action, read, Close.
//   (1) Real source, nothing typed, a part: trigger sets R (OnAfterGetRecord), C (OnAfterGetCurrRecord), RC (both),
//   F (OnFindRecord with OnNextRecord), each without and with (M) OnModifyRecord; OpenEdit and OpenView; actions that
//   calculate, or write a copy of the row with and without Commit.
//   (2) Temporary source, a typed value, with and without (Solo) a part; the table OnModify writes a real table.
// Found: (1) the page saves nothing after the action. (2) the typed value is saved before OnAction in every test.
// Not measured: other page types; OpenNew; a typed value on a temporary source with OnModifyRecord and row triggers
//   other than OnAfterGetCurrRecord.

codeunit 92696 "APH Matrix Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "APH Log";
        H: Record "APH Header";

    local procedure Arm()
    var
        Detail: Record "APH Detail";
        Written: Record "APH Written";
        Id: Integer;
    begin
        Written.DeleteAll();
        Detail.DeleteAll();
        H.DeleteAll();
        for Id := 2 downto 1 do begin
            H.Init();
            H.Id := Id;
            H.Description := 'Original';
            H.Note := 'Old note';
            H.Insert();
            Detail.Id := Id;
            Detail."Related Code" := 'LINKED';
            Detail.Insert();
        end;
        H.Get(1);
        Commit();
        Log.Reset();
    end;

    local procedure CheckStored(Note: Text; Saves: Integer; ExpectedLog: Text)
    var
        Stored: Record "APH Header";
    begin
        Stored.Get(1);
        Assert.AreEqual('Original', Stored.Description, 'stored Description');
        Assert.AreEqual(Note, Stored.Note, 'stored Note');
        Assert.AreEqual(Saves, Stored.Saves, 'saves');
        Assert.AreEqual(ExpectedLog, Log.Get(), 'log');
        Log.Reset();
    end;

    // The action calculates only: no save, the page shows the old row.
    local procedure Calculated(ExpectedLog: Text; PageDescription: Text; PageNote: Text)
    begin
        Assert.AreEqual('Original', PageDescription, 'Description on the page');
        Assert.AreEqual('Old note', PageNote, 'Note on the page');
        CheckStored('Old note', 0, ExpectedLog);
    end;

    // The action writes a copy of the row: that write is the only save, the page shows it.
    local procedure Copied(ExpectedLog: Text; PageDescription: Text; PageNote: Text)
    begin
        Assert.AreEqual('Original', PageDescription, 'Description on the page');
        Assert.AreEqual('By action', PageNote, 'Note on the page');
        CheckStored('By action', 1, ExpectedLog);
    end;

    local procedure RCalc(): Text
    begin
        exit('R(Original|Old note);R(Original|Old note);INV;R(Original|Old note);A(Original|Original);R(Original|Old note);R(Original|Old note);');
    end;

    local procedure RCopy(): Text
    begin
        exit('R(Original|Old note);R(Original|Old note);INV;R(Original|Old note);A(Original|Original);M(Original|By action);R(Original|By action);R(Original|By action);');
    end;

    local procedure CCalc(): Text
    begin
        exit('C(Original|Old note);C(Original|Old note);INV;A(Original|Original);C(Original|Old note);');
    end;

    local procedure CCopy(): Text
    begin
        exit('C(Original|Old note);C(Original|Old note);INV;A(Original|Original);M(Original|By action);C(Original|By action);');
    end;

    local procedure RCCalc(): Text
    begin
        exit('R(Original|Old note);C(Original|Old note);R(Original|Old note);C(Original|Old note);INV;R(Original|Old note);A(Original|Original);R(Original|Old note);R(Original|Old note);C(Original|Old note);');
    end;

    local procedure RCCopy(): Text
    begin
        exit('R(Original|Old note);C(Original|Old note);R(Original|Old note);C(Original|Old note);INV;R(Original|Old note);A(Original|Original);M(Original|By action);R(Original|By action);R(Original|By action);C(Original|By action);');
    end;

    local procedure FCalc(): Text
    begin
        exit('F(=><);F(-);INV;A(Original|Original);F(=);');
    end;

    local procedure FCopy(): Text
    begin
        exit('F(=><);F(-);INV;A(Original|Original);M(Original|By action);F(=);');
    end;

    local procedure TempOpened(ExpectedLog: Text; PageDescription: Text)
    var
        Written: Record "APH Written";
    begin
        Assert.AreEqual('Original', PageDescription, 'Description on the page');
        Assert.AreEqual(0, Written.Count(), 'rows written by OnModify');
        Assert.AreEqual(ExpectedLog, Log.Get(), 'log at open');
        Log.Reset();
    end;

    // The typed value was saved once, before the action.
    local procedure TempActed(ExpectedLog: Text; PageDescription: Text; PageNote: Text)
    begin
        Assert.AreEqual('typed', PageDescription, 'Description on the page');
        Assert.AreEqual('Old note', PageNote, 'Note on the page');
        TempWritten(ExpectedLog);
    end;

    local procedure TempWritten(ExpectedLog: Text)
    var
        Written: Record "APH Written";
    begin
        Assert.AreEqual(1, Written.Count(), 'rows written by OnModify');
        Written.FindFirst();
        Assert.AreEqual('typed', Written.Description, 'row written by OnModify');
        Assert.AreEqual(ExpectedLog, Log.Get(), 'log');
        Log.Reset();
    end;

    local procedure NoneAct(): Text
    begin
        exit('INV;M(typed|Old note);A(typed|Old note);');
    end;

    local procedure CurrAct(): Text
    begin
        exit('INV;M(typed|Old note);A(typed|Old note);C(typed);');
    end;

    local procedure RecAct(): Text
    begin
        exit('INV;M(typed|Old note);R(typed);A(typed|Old note);R(typed);R(typed);');
    end;

    local procedure BothAct(): Text
    begin
        exit('INV;M(typed|Old note);R(typed);A(typed|Old note);R(typed);R(typed);C(typed);');
    end;

    local procedure FindAct(): Text
    begin
        exit('INV;M(typed|Old note);A(typed|Old note);F(=);');
    end;

    local procedure GuardAct(): Text
    begin
        exit('INV;PM;M(typed|Old note);A(typed|Old note);C(typed);');
    end;

    [Test]
    procedure R_Edit_Calc()
    var
        P: TestPage "APH MX R";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CalcOnly.Invoke();
        Calculated(RCalc(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('Old note', 0, '');
    end;

    [Test]
    procedure R_Edit_Commit()
    var
        P: TestPage "APH MX R";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CopyCommit.Invoke();
        Copied(RCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure R_Edit_Open()
    var
        P: TestPage "APH MX R";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CopyOpen.Invoke();
        Copied(RCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure R_View_Calc()
    var
        P: TestPage "APH MX R";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CalcOnly.Invoke();
        Calculated(RCalc(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('Old note', 0, '');
    end;

    [Test]
    procedure R_View_Commit()
    var
        P: TestPage "APH MX R";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CopyCommit.Invoke();
        Copied(RCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure R_View_Open()
    var
        P: TestPage "APH MX R";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CopyOpen.Invoke();
        Copied(RCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure RM_Edit_Calc()
    var
        P: TestPage "APH MX R M";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CalcOnly.Invoke();
        Calculated(RCalc(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('Old note', 0, '');
    end;

    [Test]
    procedure RM_Edit_Commit()
    var
        P: TestPage "APH MX R M";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CopyCommit.Invoke();
        Copied(RCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure RM_Edit_Open()
    var
        P: TestPage "APH MX R M";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CopyOpen.Invoke();
        Copied(RCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure RM_View_Calc()
    var
        P: TestPage "APH MX R M";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CalcOnly.Invoke();
        Calculated(RCalc(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('Old note', 0, '');
    end;

    [Test]
    procedure RM_View_Commit()
    var
        P: TestPage "APH MX R M";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CopyCommit.Invoke();
        Copied(RCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure RM_View_Open()
    var
        P: TestPage "APH MX R M";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CopyOpen.Invoke();
        Copied(RCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure C_Edit_Calc()
    var
        P: TestPage "APH MX C";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CalcOnly.Invoke();
        Calculated(CCalc(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('Old note', 0, '');
    end;

    [Test]
    procedure C_Edit_Commit()
    var
        P: TestPage "APH MX C";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CopyCommit.Invoke();
        Copied(CCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure C_Edit_Open()
    var
        P: TestPage "APH MX C";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CopyOpen.Invoke();
        Copied(CCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure C_View_Calc()
    var
        P: TestPage "APH MX C";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CalcOnly.Invoke();
        Calculated(CCalc(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('Old note', 0, '');
    end;

    [Test]
    procedure C_View_Commit()
    var
        P: TestPage "APH MX C";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CopyCommit.Invoke();
        Copied(CCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure C_View_Open()
    var
        P: TestPage "APH MX C";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CopyOpen.Invoke();
        Copied(CCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure CM_Edit_Calc()
    var
        P: TestPage "APH MX C M";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CalcOnly.Invoke();
        Calculated(CCalc(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('Old note', 0, '');
    end;

    [Test]
    procedure CM_Edit_Commit()
    var
        P: TestPage "APH MX C M";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CopyCommit.Invoke();
        Copied(CCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure CM_Edit_Open()
    var
        P: TestPage "APH MX C M";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CopyOpen.Invoke();
        Copied(CCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure CM_View_Calc()
    var
        P: TestPage "APH MX C M";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CalcOnly.Invoke();
        Calculated(CCalc(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('Old note', 0, '');
    end;

    [Test]
    procedure CM_View_Commit()
    var
        P: TestPage "APH MX C M";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CopyCommit.Invoke();
        Copied(CCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure CM_View_Open()
    var
        P: TestPage "APH MX C M";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CopyOpen.Invoke();
        Copied(CCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure RC_Edit_Calc()
    var
        P: TestPage "APH MX RC";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CalcOnly.Invoke();
        Calculated(RCCalc(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('Old note', 0, '');
    end;

    [Test]
    procedure RC_Edit_Commit()
    var
        P: TestPage "APH MX RC";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CopyCommit.Invoke();
        Copied(RCCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure RC_Edit_Open()
    var
        P: TestPage "APH MX RC";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CopyOpen.Invoke();
        Copied(RCCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure RC_View_Calc()
    var
        P: TestPage "APH MX RC";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CalcOnly.Invoke();
        Calculated(RCCalc(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('Old note', 0, '');
    end;

    [Test]
    procedure RC_View_Commit()
    var
        P: TestPage "APH MX RC";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CopyCommit.Invoke();
        Copied(RCCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure RC_View_Open()
    var
        P: TestPage "APH MX RC";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CopyOpen.Invoke();
        Copied(RCCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure RCM_Edit_Calc()
    var
        P: TestPage "APH MX RC M";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CalcOnly.Invoke();
        Calculated(RCCalc(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('Old note', 0, '');
    end;

    [Test]
    procedure RCM_Edit_Commit()
    var
        P: TestPage "APH MX RC M";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CopyCommit.Invoke();
        Copied(RCCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure RCM_Edit_Open()
    var
        P: TestPage "APH MX RC M";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CopyOpen.Invoke();
        Copied(RCCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure RCM_View_Calc()
    var
        P: TestPage "APH MX RC M";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CalcOnly.Invoke();
        Calculated(RCCalc(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('Old note', 0, '');
    end;

    [Test]
    procedure RCM_View_Commit()
    var
        P: TestPage "APH MX RC M";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CopyCommit.Invoke();
        Copied(RCCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure RCM_View_Open()
    var
        P: TestPage "APH MX RC M";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CopyOpen.Invoke();
        Copied(RCCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure F_Edit_Calc()
    var
        P: TestPage "APH MX F";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CalcOnly.Invoke();
        Calculated(FCalc(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('Old note', 0, '');
    end;

    [Test]
    procedure F_Edit_Commit()
    var
        P: TestPage "APH MX F";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CopyCommit.Invoke();
        Copied(FCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure F_Edit_Open()
    var
        P: TestPage "APH MX F";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CopyOpen.Invoke();
        Copied(FCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure F_View_Calc()
    var
        P: TestPage "APH MX F";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CalcOnly.Invoke();
        Calculated(FCalc(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('Old note', 0, '');
    end;

    [Test]
    procedure F_View_Commit()
    var
        P: TestPage "APH MX F";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CopyCommit.Invoke();
        Copied(FCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure F_View_Open()
    var
        P: TestPage "APH MX F";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CopyOpen.Invoke();
        Copied(FCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure FM_Edit_Calc()
    var
        P: TestPage "APH MX F M";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CalcOnly.Invoke();
        Calculated(FCalc(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('Old note', 0, '');
    end;

    [Test]
    procedure FM_Edit_Commit()
    var
        P: TestPage "APH MX F M";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CopyCommit.Invoke();
        Copied(FCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure FM_Edit_Open()
    var
        P: TestPage "APH MX F M";
    begin
        Arm(); P.OpenEdit(); P.GoToRecord(H); Log.Add('INV'); P.CopyOpen.Invoke();
        Copied(FCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure FM_View_Calc()
    var
        P: TestPage "APH MX F M";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CalcOnly.Invoke();
        Calculated(FCalc(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('Old note', 0, '');
    end;

    [Test]
    procedure FM_View_Commit()
    var
        P: TestPage "APH MX F M";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CopyCommit.Invoke();
        Copied(FCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure FM_View_Open()
    var
        P: TestPage "APH MX F M";
    begin
        Arm(); P.OpenView(); P.GoToRecord(H); Log.Add('INV'); P.CopyOpen.Invoke();
        Copied(FCopy(), P.Description.Value(), P.Note.Value());
        P.Close(); CheckStored('By action', 1, '');
    end;

    [Test]
    procedure Temp_None()
    var
        P: TestPage "APH TP None";
    begin
        Arm(); P.OpenEdit(); TempOpened('', P.Description.Value());
        P.Description.SetValue('typed'); Log.Add('INV'); P.Idle.Invoke();
        TempActed(NoneAct(), P.Description.Value(), P.Note.Value());
        P.Close(); TempWritten('');
    end;

    [Test]
    procedure Temp_NoneSolo()
    var
        P: TestPage "APH TP None Solo";
    begin
        Arm(); P.OpenEdit(); TempOpened('', P.Description.Value());
        P.Description.SetValue('typed'); Log.Add('INV'); P.Idle.Invoke();
        TempActed(NoneAct(), P.Description.Value(), P.Note.Value());
        P.Close(); TempWritten('');
    end;

    [Test]
    procedure Temp_Curr()
    var
        P: TestPage "APH TP Curr";
    begin
        Arm(); P.OpenEdit(); TempOpened('C(Original);', P.Description.Value());
        P.Description.SetValue('typed'); Log.Add('INV'); P.Idle.Invoke();
        TempActed(CurrAct(), P.Description.Value(), P.Note.Value());
        P.Close(); TempWritten('');
    end;

    [Test]
    procedure Temp_CurrSolo()
    var
        P: TestPage "APH TP Curr Solo";
    begin
        Arm(); P.OpenEdit(); TempOpened('C(Original);', P.Description.Value());
        P.Description.SetValue('typed'); Log.Add('INV'); P.Idle.Invoke();
        TempActed(CurrAct(), P.Description.Value(), P.Note.Value());
        P.Close(); TempWritten('');
    end;

    [Test]
    procedure Temp_Rec()
    var
        P: TestPage "APH TP Rec";
    begin
        Arm(); P.OpenEdit(); TempOpened('R(Original);', P.Description.Value());
        P.Description.SetValue('typed'); Log.Add('INV'); P.Idle.Invoke();
        TempActed(RecAct(), P.Description.Value(), P.Note.Value());
        P.Close(); TempWritten('');
    end;

    [Test]
    procedure Temp_RecSolo()
    var
        P: TestPage "APH TP Rec Solo";
    begin
        Arm(); P.OpenEdit(); TempOpened('R(Original);', P.Description.Value());
        P.Description.SetValue('typed'); Log.Add('INV'); P.Idle.Invoke();
        TempActed(RecAct(), P.Description.Value(), P.Note.Value());
        P.Close(); TempWritten('');
    end;

    [Test]
    procedure Temp_Both()
    var
        P: TestPage "APH TP Both";
    begin
        Arm(); P.OpenEdit(); TempOpened('R(Original);C(Original);', P.Description.Value());
        P.Description.SetValue('typed'); Log.Add('INV'); P.Idle.Invoke();
        TempActed(BothAct(), P.Description.Value(), P.Note.Value());
        P.Close(); TempWritten('');
    end;

    [Test]
    procedure Temp_BothSolo()
    var
        P: TestPage "APH TP Both Solo";
    begin
        Arm(); P.OpenEdit(); TempOpened('R(Original);C(Original);', P.Description.Value());
        P.Description.SetValue('typed'); Log.Add('INV'); P.Idle.Invoke();
        TempActed(BothAct(), P.Description.Value(), P.Note.Value());
        P.Close(); TempWritten('');
    end;

    [Test]
    procedure Temp_Find()
    var
        P: TestPage "APH TP Find";
    begin
        Arm(); P.OpenEdit(); TempOpened('F(=);', P.Description.Value());
        P.Description.SetValue('typed'); Log.Add('INV'); P.Idle.Invoke();
        TempActed(FindAct(), P.Description.Value(), P.Note.Value());
        P.Close(); TempWritten('');
    end;

    [Test]
    procedure Temp_FindSolo()
    var
        P: TestPage "APH TP Find Solo";
    begin
        Arm(); P.OpenEdit(); TempOpened('F(=);', P.Description.Value());
        P.Description.SetValue('typed'); Log.Add('INV'); P.Idle.Invoke();
        TempActed(FindAct(), P.Description.Value(), P.Note.Value());
        P.Close(); TempWritten('');
    end;

    [Test]
    procedure Temp_Guard()
    var
        P: TestPage "APH TP Guard";
    begin
        Arm(); P.OpenEdit(); TempOpened('C(Original);', P.Description.Value());
        P.Description.SetValue('typed'); Log.Add('INV'); P.Idle.Invoke();
        TempActed(GuardAct(), P.Description.Value(), P.Note.Value());
        P.Close(); TempWritten('');
    end;

    [Test]
    procedure Temp_GuardSolo()
    var
        P: TestPage "APH TP Guard Solo";
    begin
        Arm(); P.OpenEdit(); TempOpened('C(Original);', P.Description.Value());
        P.Description.SetValue('typed'); Log.Add('INV'); P.Idle.Invoke();
        TempActed(GuardAct(), P.Description.Value(), P.Note.Value());
        P.Close(); TempWritten('');
    end;

    [Test]
    procedure Temp_Curr_OpenView()
    var
        P: TestPage "APH TP Curr";
    begin
        Arm(); P.OpenView(); TempOpened('C(Original);', P.Description.Value());
        P.Description.SetValue('typed'); Log.Add('INV'); P.Idle.Invoke();
        TempActed(CurrAct(), P.Description.Value(), P.Note.Value());
        P.Close(); TempWritten('');
    end;
}
