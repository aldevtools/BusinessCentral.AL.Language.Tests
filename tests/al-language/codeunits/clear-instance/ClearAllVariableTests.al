// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the "CTY ..." objects of ClearAllVariableObjects.al
// Probe: written against BC 28.5 (al-runner issue 11920), observed first, then asserted. BC versions: 27, 28, 29
// Facts: ClearAll() keeps the rows of the temporary records and sets the Integer to 0, with any of these in
//   the same globals: a page variable, a report variable or a Dialog, used before or not.
//   - A used page or report variable reads 0 in its own Integer and an empty temporary record afterwards, as
//     one that was never used does. It can be used again.
//   - An open Dialog is not open afterwards: Update() and Close() raise the same error as on a Dialog that
//     was never opened.
//   - The same for the globals of the codeunit that calls ClearAll() (plain, SingleInstance, Test) and for a
//     codeunit that it holds. A ConfirmHandler that calls a SingleInstance codeunit that calls ClearAll()
//     gives the same result (the SingleInstance tests).
// Arrays of these variables, a Dialog with a field and a report with a data item: ClearAllVariableKindTests.al.
// Not measured: a page variable that was run (Run, RunModal) or got a record or a filter, a report variable
//   that was run, an XmlPort variable.

codeunit 62671 "CTY Direct Plain Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Store: Codeunit "CTY Store";

    [Test]
    procedure PageUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(1);
        O.Observe('before', Store.Before(1));
        Store.ClearMe();
        O.Observe('after', Store.After(1));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 page: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure PageUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(2);
        O.Observe('before', Store.Before(2));
        Store.ClearMe();
        O.Observe('after', Store.After(2));
        O.Expect('before', 'rows=1 other=2 num=7 page: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 page: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure ReportUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(3);
        O.Observe('before', Store.Before(3));
        Store.ClearMe();
        O.Observe('after', Store.After(3));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 report: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure ReportUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(4);
        O.Observe('before', Store.Before(4));
        Store.ClearMe();
        O.Observe('after', Store.After(4));
        O.Expect('before', 'rows=1 other=2 num=7 report: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 report: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure DialogUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(5);
        O.Observe('before', Store.Before(5));
        Store.ClearMe();
        O.Observe('after', Store.After(5));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [Test]
    procedure DialogOpen()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(6);
        O.Observe('before', Store.Before(6));
        Store.ClearMe();
        O.Observe('after', Store.After(6));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [Test]
    procedure DialogClosed()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(7);
        O.Observe('before', Store.Before(7));
        Store.ClearMe();
        O.Observe('after', Store.After(7));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [Test]
    procedure DialogUnusedNoClearAll()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(5);
        O.Observe('before', Store.Before(5));
        O.Observe('after', Store.After(5));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=7 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [Test]
    procedure DialogOpenNoClearAll()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(6);
        O.Observe('before', Store.Before(6));
        O.Observe('after', Store.After(6));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=7 update: ok, close: ok');
        O.Verify();
    end;

    [Test]
    procedure DialogClosedNoClearAll()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(7);
        O.Observe('before', Store.Before(7));
        O.Observe('after', Store.After(7));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=7 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;
}

codeunit 62673 "CTY Held Plain Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Holder: Codeunit "CTY Holder";

    [Test]
    procedure PageUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Holder.Prepare();
        Holder.UseIt(1);
        O.Observe('before', Holder.Before(1));
        Holder.ClearMe();
        O.Observe('after', Holder.After(1));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 page: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure PageUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Holder.Prepare();
        Holder.UseIt(2);
        O.Observe('before', Holder.Before(2));
        Holder.ClearMe();
        O.Observe('after', Holder.After(2));
        O.Expect('before', 'rows=1 other=2 num=7 page: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 page: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure ReportUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Holder.Prepare();
        Holder.UseIt(3);
        O.Observe('before', Holder.Before(3));
        Holder.ClearMe();
        O.Observe('after', Holder.After(3));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 report: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure ReportUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Holder.Prepare();
        Holder.UseIt(4);
        O.Observe('before', Holder.Before(4));
        Holder.ClearMe();
        O.Observe('after', Holder.After(4));
        O.Expect('before', 'rows=1 other=2 num=7 report: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 report: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure DialogUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Holder.Prepare();
        Holder.UseIt(5);
        O.Observe('before', Holder.Before(5));
        Holder.ClearMe();
        O.Observe('after', Holder.After(5));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [Test]
    procedure DialogOpen()
    var
        O: Codeunit "Probe Observer";
    begin
        Holder.Prepare();
        Holder.UseIt(6);
        O.Observe('before', Holder.Before(6));
        Holder.ClearMe();
        O.Observe('after', Holder.After(6));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [Test]
    procedure DialogClosed()
    var
        O: Codeunit "Probe Observer";
    begin
        Holder.Prepare();
        Holder.UseIt(7);
        O.Observe('before', Holder.Before(7));
        Holder.ClearMe();
        O.Observe('after', Holder.After(7));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;
}

codeunit 62674 "CTY Single Instance Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Store: Codeunit "CTY SI Store";
        Holder: Codeunit "CTY SI Holder";

    [Test]
    procedure DirectPageUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(1);
        O.Observe('before', Store.Before(1));
        Store.ClearMe();
        O.Observe('after', Store.After(1));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 page: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure DirectPageUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(2);
        O.Observe('before', Store.Before(2));
        Store.ClearMe();
        O.Observe('after', Store.After(2));
        O.Expect('before', 'rows=1 other=2 num=7 page: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 page: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure DirectReportUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(3);
        O.Observe('before', Store.Before(3));
        Store.ClearMe();
        O.Observe('after', Store.After(3));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 report: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure DirectReportUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(4);
        O.Observe('before', Store.Before(4));
        Store.ClearMe();
        O.Observe('after', Store.After(4));
        O.Expect('before', 'rows=1 other=2 num=7 report: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 report: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure DirectDialogUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(5);
        O.Observe('before', Store.Before(5));
        Store.ClearMe();
        O.Observe('after', Store.After(5));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [Test]
    procedure DirectDialogOpen()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(6);
        O.Observe('before', Store.Before(6));
        Store.ClearMe();
        O.Observe('after', Store.After(6));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [Test]
    procedure DirectDialogClosed()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(7);
        O.Observe('before', Store.Before(7));
        Store.ClearMe();
        O.Observe('after', Store.After(7));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [Test]
    procedure HeldPageUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Holder.Prepare();
        Holder.UseIt(1);
        O.Observe('before', Holder.Before(1));
        Holder.ClearMe();
        O.Observe('after', Holder.After(1));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 page: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure HeldPageUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Holder.Prepare();
        Holder.UseIt(2);
        O.Observe('before', Holder.Before(2));
        Holder.ClearMe();
        O.Observe('after', Holder.After(2));
        O.Expect('before', 'rows=1 other=2 num=7 page: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 page: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure HeldReportUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Holder.Prepare();
        Holder.UseIt(3);
        O.Observe('before', Holder.Before(3));
        Holder.ClearMe();
        O.Observe('after', Holder.After(3));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 report: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure HeldReportUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Holder.Prepare();
        Holder.UseIt(4);
        O.Observe('before', Holder.Before(4));
        Holder.ClearMe();
        O.Observe('after', Holder.After(4));
        O.Expect('before', 'rows=1 other=2 num=7 report: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 report: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure HeldDialogUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Holder.Prepare();
        Holder.UseIt(5);
        O.Observe('before', Holder.Before(5));
        Holder.ClearMe();
        O.Observe('after', Holder.After(5));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [Test]
    procedure HeldDialogOpen()
    var
        O: Codeunit "Probe Observer";
    begin
        Holder.Prepare();
        Holder.UseIt(6);
        O.Observe('before', Holder.Before(6));
        Holder.ClearMe();
        O.Observe('after', Holder.After(6));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [Test]
    procedure HeldDialogClosed()
    var
        O: Codeunit "Probe Observer";
    begin
        Holder.Prepare();
        Holder.UseIt(7);
        O.Observe('before', Holder.Before(7));
        Holder.ClearMe();
        O.Observe('after', Holder.After(7));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('ClearsOwnerDirect')]
    procedure HandlerDirectPageUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(2);
        O.Observe('before', Store.Before(2));
        if Confirm('q') then;
        O.Observe('after', Store.After(2));
        O.Expect('before', 'rows=1 other=2 num=7 page: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 page: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('ClearsOwnerHeld')]
    procedure HandlerHeldPageUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Holder.Prepare();
        Holder.UseIt(2);
        O.Observe('before', Holder.Before(2));
        if Confirm('q') then;
        O.Observe('after', Holder.After(2));
        O.Expect('before', 'rows=1 other=2 num=7 page: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 page: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('ClearsOwnerDirect')]
    procedure HandlerDirectReportUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(4);
        O.Observe('before', Store.Before(4));
        if Confirm('q') then;
        O.Observe('after', Store.After(4));
        O.Expect('before', 'rows=1 other=2 num=7 report: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 report: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('ClearsOwnerHeld')]
    procedure HandlerHeldReportUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Holder.Prepare();
        Holder.UseIt(4);
        O.Observe('before', Holder.Before(4));
        if Confirm('q') then;
        O.Observe('after', Holder.After(4));
        O.Expect('before', 'rows=1 other=2 num=7 report: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 report: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('ClearsOwnerDirect')]
    procedure HandlerDirectDialogOpen()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(6);
        O.Observe('before', Store.Before(6));
        if Confirm('q') then;
        O.Observe('after', Store.After(6));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('ClearsOwnerHeld')]
    procedure HandlerHeldDialogOpen()
    var
        O: Codeunit "Probe Observer";
    begin
        Holder.Prepare();
        Holder.UseIt(6);
        O.Observe('before', Holder.Before(6));
        if Confirm('q') then;
        O.Observe('after', Holder.After(6));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [ConfirmHandler]
    procedure ClearsOwnerDirect(Question: Text[1024]; var Reply: Boolean)
    begin
        Store.ClearMe();
        Reply := true;
    end;

    [ConfirmHandler]
    procedure ClearsOwnerHeld(Question: Text[1024]; var Reply: Boolean)
    begin
        Holder.ClearMe();
        Reply := true;
    end;
}

codeunit 62675 "CTY Test Direct Tests"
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

    [Test]
    procedure PageUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Prepare();
        UseIt(1);
        O.Observe('before', Before(1));
        ClearAll();
        O.Observe('after', After(1));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 page: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure PageUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Prepare();
        UseIt(2);
        O.Observe('before', Before(2));
        ClearAll();
        O.Observe('after', After(2));
        O.Expect('before', 'rows=1 other=2 num=7 page: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 page: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure ReportUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Prepare();
        UseIt(3);
        O.Observe('before', Before(3));
        ClearAll();
        O.Observe('after', After(3));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 report: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure ReportUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Prepare();
        UseIt(4);
        O.Observe('before', Before(4));
        ClearAll();
        O.Observe('after', After(4));
        O.Expect('before', 'rows=1 other=2 num=7 report: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 report: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure DialogUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Prepare();
        UseIt(5);
        O.Observe('before', Before(5));
        ClearAll();
        O.Observe('after', After(5));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [Test]
    procedure DialogOpen()
    var
        O: Codeunit "Probe Observer";
    begin
        Prepare();
        UseIt(6);
        O.Observe('before', Before(6));
        ClearAll();
        O.Observe('after', After(6));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [Test]
    procedure DialogClosed()
    var
        O: Codeunit "Probe Observer";
    begin
        Prepare();
        UseIt(7);
        O.Observe('before', Before(7));
        ClearAll();
        O.Observe('after', After(7));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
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

codeunit 62676 "CTY Test Held Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Store: Codeunit "CTY Store";

    [Test]
    procedure PageUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(1);
        O.Observe('before', Store.Before(1));
        ClearAll();
        O.Observe('after', Store.After(1));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 page: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure PageUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(2);
        O.Observe('before', Store.Before(2));
        ClearAll();
        O.Observe('after', Store.After(2));
        O.Expect('before', 'rows=1 other=2 num=7 page: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 page: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure ReportUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(3);
        O.Observe('before', Store.Before(3));
        ClearAll();
        O.Observe('after', Store.After(3));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 report: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure ReportUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(4);
        O.Observe('before', Store.Before(4));
        ClearAll();
        O.Observe('after', Store.After(4));
        O.Expect('before', 'rows=1 other=2 num=7 report: num=1 rows=1');
        O.Expect('after', 'rows=1 other=2 num=0 report: num=0 rows=0 marked again: num=1 rows=1');
        O.Verify();
    end;

    [Test]
    procedure DialogUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(5);
        O.Observe('before', Store.Before(5));
        ClearAll();
        O.Observe('after', Store.After(5));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [Test]
    procedure DialogOpen()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(6);
        O.Observe('before', Store.Before(6));
        ClearAll();
        O.Observe('after', Store.After(6));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;

    [Test]
    procedure DialogClosed()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare();
        Store.UseIt(7);
        O.Observe('before', Store.Before(7));
        ClearAll();
        O.Observe('after', Store.After(7));
        O.Expect('before', 'rows=1 other=2 num=7');
        O.Expect('after', 'rows=1 other=2 num=0 update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open.');
        O.Verify();
    end;
}
