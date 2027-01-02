// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); "CTY Row", "CTY Page" and "CTY Report" of ClearAllVariableObjects.al;
//   the "CTZ ..." objects of ClearAllVariableKindObjects.al
// Probe: written against BC 28.5 (al-runner issue 11920), observed first, then asserted. BC versions: 27, 28, 29
// Facts: ClearAll() keeps the rows of the temporary record and sets the Integer to 0, with any of these in the
//   same globals (one codeunit per kind, and one that holds many kinds):
//   - An array of report variables or of page variables, no element, one or both used: each element reads 0 in its own
//     Integer and an empty temporary record afterwards. A call on the first element does not change the second one.
//   - A report variable whose report has a data item: the field value and the filter of the data item are gone too.
//   - A Dialog opened with a field: it is not open afterwards (Update(1, 5) and Close() raise an error). It can be opened,
//     updated and closed again.
//   - List of [Boolean] and Dictionary of [Integer, Boolean], [Text, Boolean] and [Code[20], Boolean]: empty.
//   The same when a Test codeunit that holds the codeunit calls ClearAll(), and when the codeunit calls it itself.
// Not measured: a page variable that was run (Run, RunModal) or got a record or a filter, a report variable that was
//   run or got a filter, an XmlPort variable.

codeunit 62687 "CTZ Test Held Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Reports: Codeunit "CTZ Report Array Store";
        Pages: Codeunit "CTZ Page Array Store";
        Lines: Codeunit "CTZ Line Report Store";
        Dialogs: Codeunit "CTZ Dialog Store";
        Booleans: Codeunit "CTZ Boolean Store";
        Mixed: Codeunit "CTZ Mixed Store";

    [Test]
    procedure ReportsUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Reports.UseIt(0);
        O.Observe('before', Reports.State());
        ClearAll();
        O.Observe('after', Reports.State());
        O.Observe('again', Reports.Again());
        O.Expect('before', 'rows=2 num=7 first: num=0 rows=0 second: num=0 rows=0');
        O.Expect('after', 'rows=2 num=0 first: num=0 rows=0 second: num=0 rows=0');
        O.Expect('again', 'rows=2 num=0 first: num=1 rows=1 second: num=0 rows=0');
        O.Verify();
    end;

    [Test]
    procedure ReportsFirstUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Reports.UseIt(1);
        O.Observe('before', Reports.State());
        ClearAll();
        O.Observe('after', Reports.State());
        O.Observe('again', Reports.Again());
        O.Expect('before', 'rows=2 num=7 first: num=1 rows=1 second: num=0 rows=0');
        O.Expect('after', 'rows=2 num=0 first: num=0 rows=0 second: num=0 rows=0');
        O.Expect('again', 'rows=2 num=0 first: num=1 rows=1 second: num=0 rows=0');
        O.Verify();
    end;

    [Test]
    procedure ReportsBothUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Reports.UseIt(2);
        O.Observe('before', Reports.State());
        ClearAll();
        O.Observe('after', Reports.State());
        O.Observe('again', Reports.Again());
        O.Expect('before', 'rows=2 num=7 first: num=1 rows=1 second: num=1 rows=1');
        O.Expect('after', 'rows=2 num=0 first: num=0 rows=0 second: num=0 rows=0');
        O.Expect('again', 'rows=2 num=0 first: num=1 rows=1 second: num=0 rows=0');
        O.Verify();
    end;

    [Test]
    procedure PagesUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Pages.UseIt(0);
        O.Observe('before', Pages.State());
        ClearAll();
        O.Observe('after', Pages.State());
        O.Observe('again', Pages.Again());
        O.Expect('before', 'rows=2 num=7 first: num=0 rows=0 second: num=0 rows=0');
        O.Expect('after', 'rows=2 num=0 first: num=0 rows=0 second: num=0 rows=0');
        O.Expect('again', 'rows=2 num=0 first: num=1 rows=1 second: num=0 rows=0');
        O.Verify();
    end;

    [Test]
    procedure PagesFirstUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Pages.UseIt(1);
        O.Observe('before', Pages.State());
        ClearAll();
        O.Observe('after', Pages.State());
        O.Observe('again', Pages.Again());
        O.Expect('before', 'rows=2 num=7 first: num=1 rows=1 second: num=0 rows=0');
        O.Expect('after', 'rows=2 num=0 first: num=0 rows=0 second: num=0 rows=0');
        O.Expect('again', 'rows=2 num=0 first: num=1 rows=1 second: num=0 rows=0');
        O.Verify();
    end;

    [Test]
    procedure PagesBothUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Pages.UseIt(2);
        O.Observe('before', Pages.State());
        ClearAll();
        O.Observe('after', Pages.State());
        O.Observe('again', Pages.Again());
        O.Expect('before', 'rows=2 num=7 first: num=1 rows=1 second: num=1 rows=1');
        O.Expect('after', 'rows=2 num=0 first: num=0 rows=0 second: num=0 rows=0');
        O.Expect('again', 'rows=2 num=0 first: num=1 rows=1 second: num=0 rows=0');
        O.Verify();
    end;

    [Test]
    procedure LineReportUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Lines.UseIt(0);
        O.Observe('before', Lines.State());
        ClearAll();
        O.Observe('after', Lines.State());
        O.Observe('again', Lines.Again());
        O.Expect('before', 'rows=2 num=7 report: num=0 rows=0 line=0 filter=');
        O.Expect('after', 'rows=2 num=0 report: num=0 rows=0 line=0 filter=');
        O.Expect('again', 'rows=2 num=0 report: num=1 rows=1 line=11 filter=No.: 1..3');
        O.Verify();
    end;

    [Test]
    procedure LineReportUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Lines.UseIt(1);
        O.Observe('before', Lines.State());
        ClearAll();
        O.Observe('after', Lines.State());
        O.Observe('again', Lines.Again());
        O.Expect('before', 'rows=2 num=7 report: num=1 rows=1 line=11 filter=No.: 1..3');
        O.Expect('after', 'rows=2 num=0 report: num=0 rows=0 line=0 filter=');
        O.Expect('again', 'rows=2 num=0 report: num=1 rows=1 line=11 filter=No.: 1..3');
        O.Verify();
    end;

    [Test]
    procedure DialogField()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Dialogs.UseIt(0);
        O.Observe('before', Dialogs.State());
        ClearAll();
        O.Observe('after', Dialogs.State());
        O.Observe('dialog', Dialogs.DialogState());
        O.Expect('before', 'rows=2 num=7');
        O.Expect('after', 'rows=2 num=0');
        O.Expect('dialog', 'update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open., open: ok, update: ok, close: ok');
        O.Verify();
    end;

    [Test]
    procedure BooleansUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Booleans.UseIt(0);
        O.Observe('before', Booleans.State());
        ClearAll();
        O.Observe('after', Booleans.State());
        O.Observe('again', Booleans.Again());
        O.Expect('before', 'rows=2 num=7 list=2 by number=1 by text=1 by code=1');
        O.Expect('after', 'rows=2 num=0 list=0 by number=0 by text=0 by code=0');
        O.Expect('again', 'rows=2 num=0 list=1 by number=1 by text=1 by code=1');
        O.Verify();
    end;

    [Test]
    procedure MixedUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Mixed.UseIt(0);
        O.Observe('before', Mixed.State());
        ClearAll();
        O.Observe('after', Mixed.State());
        O.Observe('dialog', Mixed.DialogState());
        O.Expect('before', 'rows=2 num=7 label=store first: num=0 rows=0 second: num=1 rows=1 report: num=1 rows=1 line=11 filter=No.: 1..3 page: num=1 rows=1 list=1 by code=1 ref=62604 name=x');
        O.Expect('after', 'rows=2 num=0 label=store first: num=0 rows=0 second: num=0 rows=0 report: num=0 rows=0 line=0 filter= page: num=0 rows=0 list=0 by code=0 ref=0 name=');
        O.Expect('dialog', 'update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open., open: ok, update: ok, close: ok');
        O.Verify();
    end;

    [Test]
    procedure DialogFieldNoClearAll()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Dialogs.UseIt(0);
        O.Observe('before', Dialogs.State());
        O.Observe('dialog', Dialogs.DialogState());
        O.Expect('before', 'rows=2 num=7');
        O.Expect('dialog', 'update: ok, close: ok, open: ok, update: ok, close: ok');
        O.Verify();
    end;

    local procedure Fresh()
    begin
        Clear(Reports);
        Clear(Pages);
        Clear(Lines);
        Clear(Dialogs);
        Clear(Booleans);
        Clear(Mixed);
    end;
}

codeunit 62688 "CTZ Direct Plain Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Reports: Codeunit "CTZ Report Array Store";
        Pages: Codeunit "CTZ Page Array Store";
        Lines: Codeunit "CTZ Line Report Store";
        Dialogs: Codeunit "CTZ Dialog Store";
        Booleans: Codeunit "CTZ Boolean Store";
        Mixed: Codeunit "CTZ Mixed Store";

    [Test]
    procedure ReportsUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Reports.UseIt(0);
        O.Observe('before', Reports.State());
        Reports.ClearMe();
        O.Observe('after', Reports.State());
        O.Observe('again', Reports.Again());
        O.Expect('before', 'rows=2 num=7 first: num=0 rows=0 second: num=0 rows=0');
        O.Expect('after', 'rows=2 num=0 first: num=0 rows=0 second: num=0 rows=0');
        O.Expect('again', 'rows=2 num=0 first: num=1 rows=1 second: num=0 rows=0');
        O.Verify();
    end;

    [Test]
    procedure ReportsFirstUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Reports.UseIt(1);
        O.Observe('before', Reports.State());
        Reports.ClearMe();
        O.Observe('after', Reports.State());
        O.Observe('again', Reports.Again());
        O.Expect('before', 'rows=2 num=7 first: num=1 rows=1 second: num=0 rows=0');
        O.Expect('after', 'rows=2 num=0 first: num=0 rows=0 second: num=0 rows=0');
        O.Expect('again', 'rows=2 num=0 first: num=1 rows=1 second: num=0 rows=0');
        O.Verify();
    end;

    [Test]
    procedure ReportsBothUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Reports.UseIt(2);
        O.Observe('before', Reports.State());
        Reports.ClearMe();
        O.Observe('after', Reports.State());
        O.Observe('again', Reports.Again());
        O.Expect('before', 'rows=2 num=7 first: num=1 rows=1 second: num=1 rows=1');
        O.Expect('after', 'rows=2 num=0 first: num=0 rows=0 second: num=0 rows=0');
        O.Expect('again', 'rows=2 num=0 first: num=1 rows=1 second: num=0 rows=0');
        O.Verify();
    end;

    [Test]
    procedure PagesUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Pages.UseIt(0);
        O.Observe('before', Pages.State());
        Pages.ClearMe();
        O.Observe('after', Pages.State());
        O.Observe('again', Pages.Again());
        O.Expect('before', 'rows=2 num=7 first: num=0 rows=0 second: num=0 rows=0');
        O.Expect('after', 'rows=2 num=0 first: num=0 rows=0 second: num=0 rows=0');
        O.Expect('again', 'rows=2 num=0 first: num=1 rows=1 second: num=0 rows=0');
        O.Verify();
    end;

    [Test]
    procedure PagesFirstUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Pages.UseIt(1);
        O.Observe('before', Pages.State());
        Pages.ClearMe();
        O.Observe('after', Pages.State());
        O.Observe('again', Pages.Again());
        O.Expect('before', 'rows=2 num=7 first: num=1 rows=1 second: num=0 rows=0');
        O.Expect('after', 'rows=2 num=0 first: num=0 rows=0 second: num=0 rows=0');
        O.Expect('again', 'rows=2 num=0 first: num=1 rows=1 second: num=0 rows=0');
        O.Verify();
    end;

    [Test]
    procedure PagesBothUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Pages.UseIt(2);
        O.Observe('before', Pages.State());
        Pages.ClearMe();
        O.Observe('after', Pages.State());
        O.Observe('again', Pages.Again());
        O.Expect('before', 'rows=2 num=7 first: num=1 rows=1 second: num=1 rows=1');
        O.Expect('after', 'rows=2 num=0 first: num=0 rows=0 second: num=0 rows=0');
        O.Expect('again', 'rows=2 num=0 first: num=1 rows=1 second: num=0 rows=0');
        O.Verify();
    end;

    [Test]
    procedure LineReportUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Lines.UseIt(0);
        O.Observe('before', Lines.State());
        Lines.ClearMe();
        O.Observe('after', Lines.State());
        O.Observe('again', Lines.Again());
        O.Expect('before', 'rows=2 num=7 report: num=0 rows=0 line=0 filter=');
        O.Expect('after', 'rows=2 num=0 report: num=0 rows=0 line=0 filter=');
        O.Expect('again', 'rows=2 num=0 report: num=1 rows=1 line=11 filter=No.: 1..3');
        O.Verify();
    end;

    [Test]
    procedure LineReportUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Lines.UseIt(1);
        O.Observe('before', Lines.State());
        Lines.ClearMe();
        O.Observe('after', Lines.State());
        O.Observe('again', Lines.Again());
        O.Expect('before', 'rows=2 num=7 report: num=1 rows=1 line=11 filter=No.: 1..3');
        O.Expect('after', 'rows=2 num=0 report: num=0 rows=0 line=0 filter=');
        O.Expect('again', 'rows=2 num=0 report: num=1 rows=1 line=11 filter=No.: 1..3');
        O.Verify();
    end;

    [Test]
    procedure DialogField()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Dialogs.UseIt(0);
        O.Observe('before', Dialogs.State());
        Dialogs.ClearMe();
        O.Observe('after', Dialogs.State());
        O.Observe('dialog', Dialogs.DialogState());
        O.Expect('before', 'rows=2 num=7');
        O.Expect('after', 'rows=2 num=0');
        O.Expect('dialog', 'update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open., open: ok, update: ok, close: ok');
        O.Verify();
    end;

    [Test]
    procedure BooleansUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Booleans.UseIt(0);
        O.Observe('before', Booleans.State());
        Booleans.ClearMe();
        O.Observe('after', Booleans.State());
        O.Observe('again', Booleans.Again());
        O.Expect('before', 'rows=2 num=7 list=2 by number=1 by text=1 by code=1');
        O.Expect('after', 'rows=2 num=0 list=0 by number=0 by text=0 by code=0');
        O.Expect('again', 'rows=2 num=0 list=1 by number=1 by text=1 by code=1');
        O.Verify();
    end;

    [Test]
    procedure MixedUsed()
    var
        O: Codeunit "Probe Observer";
    begin
        Fresh();
        Mixed.UseIt(0);
        O.Observe('before', Mixed.State());
        Mixed.ClearMe();
        O.Observe('after', Mixed.State());
        O.Observe('dialog', Mixed.DialogState());
        O.Expect('before', 'rows=2 num=7 label=store first: num=0 rows=0 second: num=1 rows=1 report: num=1 rows=1 line=11 filter=No.: 1..3 page: num=1 rows=1 list=1 by code=1 ref=62604 name=x');
        O.Expect('after', 'rows=2 num=0 label=store first: num=0 rows=0 second: num=0 rows=0 report: num=0 rows=0 line=0 filter= page: num=0 rows=0 list=0 by code=0 ref=0 name=');
        O.Expect('dialog', 'update: The operation failed because the dialog box is not open., close: The operation failed because the dialog box is not open., open: ok, update: ok, close: ok');
        O.Verify();
    end;

    local procedure Fresh()
    begin
        Clear(Reports);
        Clear(Pages);
        Clear(Lines);
        Clear(Dialogs);
        Clear(Booleans);
        Clear(Mixed);
    end;
}
