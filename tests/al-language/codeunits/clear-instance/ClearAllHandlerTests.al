// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the "CTY ..." objects of ClearAllVariableObjects.al
// Probe: written against BC 28.5 (al-runner issue 11920), observed first, then asserted. BC versions: 27, 28, 29
// Facts: ClearAll() in a ConfirmHandler of a Test codeunit does to the globals of that codeunit, and to a
//   codeunit that it holds, what it does in the test method. In a MessageHandler it does the same to the
//   globals of the Test codeunit (a held codeunit: ClearAllVariableKindHandlerTests.al). A ConfirmHandler that
//   calls a plain codeunit that calls ClearAll() gives the same result.

codeunit 62677 "CTY Handler Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        TempRow: Record "CTY Row" temporary;
        TempOther: Record "CTY Row" temporary;
        Pg: Page "CTY Page";
        Rp: Report "CTY Report";
        Dlg: Dialog;
        Num: Integer;
        Store: Codeunit "CTY Store";
        PlainStore: Codeunit "CTY Store";
        Holder: Codeunit "CTY Holder";

    [Test]
    [HandlerFunctions('ClearsInConfirm')]
    procedure PageUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Prepare();
        UseIt(1);
        Store.Prepare();
        Store.UseIt(1);
        O.Observe('before', Before(1));
        O.Observe('before held', Store.Before(1));
        if Confirm('q') then;
        O.Observe('after', After(1));
        O.Observe('after held', Store.After(1));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('before held', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 page: num=0 rows=0 marked again: num=1 rows=1');
        O.Expect('after held', 'rows=1 other=2 num=0 page: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('ClearsInConfirm')]
    procedure PageUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Prepare();
        UseIt(2);
        Store.Prepare();
        Store.UseIt(2);
        O.Observe('before', Before(2));
        O.Observe('before held', Store.Before(2));
        if Confirm('q') then;
        O.Observe('after', After(2));
        O.Observe('after held', Store.After(2));
        O.Expect('before', 'rows=1 other=2 num=7 page: num=1 rows=1');
        O.Expect('before held', 'rows=1 other=2 num=7 page: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 page: num=0 rows=0 marked again: num=1 rows=1');
        O.Expect('after held', 'rows=1 other=2 num=0 page: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('ClearsInConfirm')]
    procedure ReportUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Prepare();
        UseIt(3);
        Store.Prepare();
        Store.UseIt(3);
        O.Observe('before', Before(3));
        O.Observe('before held', Store.Before(3));
        if Confirm('q') then;
        O.Observe('after', After(3));
        O.Observe('after held', Store.After(3));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('before held', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 report: num=0 rows=0 marked again: num=1 rows=1');
        O.Expect('after held', 'rows=1 other=2 num=0 report: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('ClearsInConfirm')]
    procedure ReportUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Prepare();
        UseIt(4);
        Store.Prepare();
        Store.UseIt(4);
        O.Observe('before', Before(4));
        O.Observe('before held', Store.Before(4));
        if Confirm('q') then;
        O.Observe('after', After(4));
        O.Observe('after held', Store.After(4));
        O.Expect('before', 'rows=1 other=2 num=7 report: num=1 rows=1');
        O.Expect('before held', 'rows=1 other=2 num=7 report: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 report: num=0 rows=0 marked again: num=1 rows=1');
        O.Expect('after held', 'rows=1 other=2 num=0 report: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('ClearsInConfirm')]
    procedure DialogUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Prepare();
        UseIt(5);
        Store.Prepare();
        Store.UseIt(5);
        O.Observe('before', Before(5));
        O.Observe('before held', Store.Before(5));
        if Confirm('q') then;
        O.Observe('after', After(5));
        O.Observe('after held', Store.After(5));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('before held', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Expect('after held', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('ClearsInConfirm')]
    procedure DialogOpen()
    var
        O: Codeunit "Probe Observer";
    begin
        Prepare();
        UseIt(6);
        Store.Prepare();
        Store.UseIt(6);
        O.Observe('before', Before(6));
        O.Observe('before held', Store.Before(6));
        if Confirm('q') then;
        O.Observe('after', After(6));
        O.Observe('after held', Store.After(6));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('before held', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Expect('after held', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('ClearsInConfirm')]
    procedure DialogClosed()
    var
        O: Codeunit "Probe Observer";
    begin
        Prepare();
        UseIt(7);
        Store.Prepare();
        Store.UseIt(7);
        O.Observe('before', Before(7));
        O.Observe('before held', Store.Before(7));
        if Confirm('q') then;
        O.Observe('after', After(7));
        O.Observe('after held', Store.After(7));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('before held', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Expect('after held', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('RunsOwners')]
    procedure RunsOwnerPageUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        PlainStore.Prepare();
        PlainStore.UseIt(2);
        Holder.Prepare();
        Holder.UseIt(2);
        O.Observe('before', PlainStore.Before(2));
        O.Observe('before held', Holder.Before(2));
        if Confirm('q') then;
        O.Observe('after', PlainStore.After(2));
        O.Observe('after held', Holder.After(2));
        O.Expect('before', 'rows=1 other=2 num=7 page: num=1 rows=1');
        O.Expect('before held', 'rows=1 other=2 num=7 page: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 page: num=0 rows=0 marked again: num=1 rows=1');
        O.Expect('after held', 'rows=1 other=2 num=0 page: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('ClearsInMessage')]
    procedure MessagePageUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Prepare();
        UseIt(2);
        O.Observe('before', Before(2));
        Message('m');
        O.Observe('after', After(2));
        O.Expect('before', 'rows=1 other=2 num=7 page: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 page: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('RunsOwners')]
    procedure RunsOwnerReportUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        PlainStore.Prepare();
        PlainStore.UseIt(4);
        Holder.Prepare();
        Holder.UseIt(4);
        O.Observe('before', PlainStore.Before(4));
        O.Observe('before held', Holder.Before(4));
        if Confirm('q') then;
        O.Observe('after', PlainStore.After(4));
        O.Observe('after held', Holder.After(4));
        O.Expect('before', 'rows=1 other=2 num=7 report: num=1 rows=1');
        O.Expect('before held', 'rows=1 other=2 num=7 report: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 report: num=0 rows=0 marked again: num=1 rows=1');
        O.Expect('after held', 'rows=1 other=2 num=0 report: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('ClearsInMessage')]
    procedure MessageReportUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Prepare();
        UseIt(4);
        O.Observe('before', Before(4));
        Message('m');
        O.Observe('after', After(4));
        O.Expect('before', 'rows=1 other=2 num=7 report: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 report: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('RunsOwners')]
    procedure RunsOwnerDialogOpen()
    var
        O: Codeunit "Probe Observer";
    begin
        PlainStore.Prepare();
        PlainStore.UseIt(6);
        Holder.Prepare();
        Holder.UseIt(6);
        O.Observe('before', PlainStore.Before(6));
        O.Observe('before held', Holder.Before(6));
        if Confirm('q') then;
        O.Observe('after', PlainStore.After(6));
        O.Observe('after held', Holder.After(6));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('before held', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Expect('after held', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('ClearsInMessage')]
    procedure MessageDialogOpen()
    var
        O: Codeunit "Probe Observer";
    begin
        Prepare();
        UseIt(6);
        O.Observe('before', Before(6));
        Message('m');
        O.Observe('after', After(6));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [ConfirmHandler]
    procedure ClearsInConfirm(Question: Text[1024]; var Reply: Boolean)
    begin
        ClearAll();
        Reply := true;
    end;

    [ConfirmHandler]
    procedure RunsOwners(Question: Text[1024]; var Reply: Boolean)
    begin
        PlainStore.ClearMe();
        Holder.ClearMe();
        Reply := true;
    end;

    [MessageHandler]
    procedure ClearsInMessage(Message: Text[1024])
    begin
        ClearAll();
    end;

    local procedure Prepare()
    begin
        if TryClose() then;
        ClearLastError();
        Clear(Pg);
        Clear(Rp);
        TempRow.Reset();
        TempRow.DeleteAll();
        TempOther.Reset();
        TempOther.DeleteAll();
        TempRow."No." := 1;
        TempRow.Insert();
        TempOther."No." := 1;
        TempOther.Insert();
        TempOther."No." := 2;
        TempOther.Insert();
        Num := 7;
    end;

    local procedure UseIt(What: Integer)
    begin
        case What of
            2:
                Pg.Mark();
            4:
                Rp.Mark();
            6:
                Dlg.Open('x');
            7:
                begin
                    Dlg.Open('x');
                    Dlg.Close();
                end;
        end;
    end;

    local procedure Plain(): Text
    begin
        exit('rows=' + Format(TempRow.Count()) + ' other=' + Format(TempOther.Count()) + ' num=' + Format(Num));
    end;

    local procedure Before(What: Integer): Text
    begin
        case What of
            2:
                exit(Plain() + ' page: ' + Pg.State());
            4:
                exit(Plain() + ' report: ' + Rp.State());
        end;
        exit(Plain());
    end;

    local procedure After(What: Integer): Text
    var
        Result: Text;
    begin
        Result := Plain();
        case What of
            1, 2:
                begin
                    Result += ' page: ' + Pg.State();
                    Pg.Mark();
                    exit(Result + ' marked again: ' + Pg.State());
                end;
            3, 4:
                begin
                    Result += ' report: ' + Rp.State();
                    Rp.Mark();
                    exit(Result + ' marked again: ' + Rp.State());
                end;
        end;
        exit(Result + ' ' + DialogState());
    end;

    local procedure DialogState() Result: Text
    begin
        if TryUpdate() then
            Result := 'update: ok'
        else
            Result := 'update: ' + GetLastErrorText();
        ClearLastError();
        if TryClose() then
            Result += ', close: ok'
        else
            Result += ', close: ' + GetLastErrorText();
        ClearLastError();
    end;

    [TryFunction]
    local procedure TryUpdate()
    begin
        Dlg.Update();
    end;

    [TryFunction]
    local procedure TryClose()
    begin
        Dlg.Close();
    end;
}
