// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 78031 and 78032 (GetRecordEventTables.al), the pages, log and subscribers of GetRecordEventOtherTypesObjects.al
// Probe: Document, ListPlus, Worksheet, NavigatePage and StandardDialog pages with a page event subscriber: OpenView, OpenEdit, OpenNew, SetValue, GoToRecord, GoToKey, Next, First, Last, Previous, a test filter, an action without an update, with
//   CurrPage.Update(false) and with CurrPage.Update(true), and Close.
// Facts asserted:
//   A test marks a step; the mark holds the subscriber calls since the last mark, in order. G + key = OnAfterGetRecordEvent, C + key =
//   OnAfterGetCurrRecordEvent, t + key = the page's own OnAfterGetRecord, x + key = the OnAfterGetRecord of a page extension; a page over "PGE Host"
//   puts an H before G. "value|calls" is a value the page shows and the calls that reading it caused.
//   - A subscriber of OnAfterGetRecordEvent (or OnAfterGetCurrRecordEvent) runs on a page that does not declare the trigger exactly as on the same page
//     with an empty trigger: the tests _None_ and _Empty_ of one name assert the same calls, the same order, the same shown values and the same errors.
//   - A Worksheet reads all rows at the open, like a List. Next after the last row stands on the new line; OpenNew raises NotSupportedPageViewMode.
//   - An action in area(Processing) of a StandardDialog over a table is not on the page (TestActionNotFound).
// Observed on BC 28.5 with a standalone app of these files.
// BC versions: 27 to 29 (CI matrix)

codeunit 78041 "PGE Other Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Record "PGE Row";
        Observer: Codeunit "Probe Observer"; // global: a `_More` test reads the rest of a cut observation from it
        Log: Codeunit "PGE Other Log";

    [Test]
    procedure DocumentGNone_View()
    var
        P: TestPage "PGE Document G None";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGNone_Edit()
    var
        P: TestPage "PGE Document G None";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGNone_New()
    var
        P: TestPage "PGE Document G None";
    begin
        Seed();
        P.OpenNew();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', '');
        Observer.Expect('at', '|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGNone_NewSet()
    var
        P: TestPage "PGE Document G None";
    begin
        Seed();
        P.OpenNew();
        Log.Forget();
        P."No.".SetValue('N');
        Mark('no');
        P.Name.SetValue('n');
        Mark('name');
        P.Close();
        Mark('close');
        Observer.Expect('no', '');
        Observer.Expect('name', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGNone_GoToRec()
    var
        P: TestPage "PGE Document G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        Row.Get('B');
        P.GoToRecord(Row);
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GA GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGNone_GoToKey()
    var
        P: TestPage "PGE Document G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('C');
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GA GB GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGNone_Next()
    var
        P: TestPage "PGE Document G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next1');
        P.Next();
        Mark('next2');
        P.Next();
        Mark('past');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next1', 'GB');
        Observer.Expect('next2', 'GC');
        Observer.Expect('past', '');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGNone_First()
    var
        P: TestPage "PGE Document G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.First();
        Mark('first');
        P.Last();
        Mark('last');
        P.Previous();
        Mark('prev');
        P.First();
        Mark('first2');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('first', 'GA');
        Observer.Expect('last', 'GC');
        Observer.Expect('prev', 'GB');
        Observer.Expect('first2', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGNone_Filter()
    var
        P: TestPage "PGE Document G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Filter.SetFilter("No.", 'B|C');
        Mark('filter');
        MarkText('at', P."No.".Value());
        P.Filter.SetFilter("No.", 'X');
        Mark('none');
        P.Close();
        Mark('close');
        Observer.Expect('filter', 'GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('none', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGNone_Nop()
    var
        P: TestPage "PGE Document G None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Nop.Invoke();
        Mark('nop');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('nop', 'GA GA GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGNone_Upd()
    var
        P: TestPage "PGE Document G None";
    begin
        Seed();
        P.OpenEdit();
        P.Next();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GB GB GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGNone_Save()
    var
        P: TestPage "PGE Document G None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Save.Invoke();
        Mark('save');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('save', 'GA GA GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGNone_SetNext()
    var
        P: TestPage "PGE Document G None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Name.SetValue('x');
        Mark('set');
        P.Next();
        Mark('next');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('set', '');
        Observer.Expect('next', 'GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGNone_NoRows()
    var
        P: TestPage "PGE Document G None";
    begin
        Seed();
        Row.DeleteAll();
        P.OpenView();
        Mark('view');
        P.Close();
        Mark('close view');
        P.OpenEdit();
        Mark('edit');
        P.Close();
        Mark('close');
        Observer.Expect('view', '');
        Observer.Expect('close view', '');
        Observer.Expect('edit', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGEmpty_View()
    var
        P: TestPage "PGE Document G Empty";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGEmpty_Edit()
    var
        P: TestPage "PGE Document G Empty";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGEmpty_New()
    var
        P: TestPage "PGE Document G Empty";
    begin
        Seed();
        P.OpenNew();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', '');
        Observer.Expect('at', '|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGEmpty_NewSet()
    var
        P: TestPage "PGE Document G Empty";
    begin
        Seed();
        P.OpenNew();
        Log.Forget();
        P."No.".SetValue('N');
        Mark('no');
        P.Name.SetValue('n');
        Mark('name');
        P.Close();
        Mark('close');
        Observer.Expect('no', '');
        Observer.Expect('name', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGEmpty_GoToRec()
    var
        P: TestPage "PGE Document G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        Row.Get('B');
        P.GoToRecord(Row);
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GA GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGEmpty_GoToKey()
    var
        P: TestPage "PGE Document G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('C');
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GA GB GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGEmpty_Next()
    var
        P: TestPage "PGE Document G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next1');
        P.Next();
        Mark('next2');
        P.Next();
        Mark('past');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next1', 'GB');
        Observer.Expect('next2', 'GC');
        Observer.Expect('past', '');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGEmpty_First()
    var
        P: TestPage "PGE Document G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.First();
        Mark('first');
        P.Last();
        Mark('last');
        P.Previous();
        Mark('prev');
        P.First();
        Mark('first2');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('first', 'GA');
        Observer.Expect('last', 'GC');
        Observer.Expect('prev', 'GB');
        Observer.Expect('first2', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGEmpty_Filter()
    var
        P: TestPage "PGE Document G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Filter.SetFilter("No.", 'B|C');
        Mark('filter');
        MarkText('at', P."No.".Value());
        P.Filter.SetFilter("No.", 'X');
        Mark('none');
        P.Close();
        Mark('close');
        Observer.Expect('filter', 'GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('none', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGEmpty_Nop()
    var
        P: TestPage "PGE Document G Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Nop.Invoke();
        Mark('nop');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('nop', 'GA GA GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGEmpty_Upd()
    var
        P: TestPage "PGE Document G Empty";
    begin
        Seed();
        P.OpenEdit();
        P.Next();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GB GB GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGEmpty_Save()
    var
        P: TestPage "PGE Document G Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Save.Invoke();
        Mark('save');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('save', 'GA GA GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGEmpty_SetNext()
    var
        P: TestPage "PGE Document G Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Name.SetValue('x');
        Mark('set');
        P.Next();
        Mark('next');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('set', '');
        Observer.Expect('next', 'GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentGEmpty_NoRows()
    var
        P: TestPage "PGE Document G Empty";
    begin
        Seed();
        Row.DeleteAll();
        P.OpenView();
        Mark('view');
        P.Close();
        Mark('close view');
        P.OpenEdit();
        Mark('edit');
        P.Close();
        Mark('close');
        Observer.Expect('view', '');
        Observer.Expect('close view', '');
        Observer.Expect('edit', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentCNone_View()
    var
        P: TestPage "PGE Document C None";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentCNone_New()
    var
        P: TestPage "PGE Document C None";
    begin
        Seed();
        P.OpenNew();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'C');
        Observer.Expect('at', '|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentCNone_Next()
    var
        P: TestPage "PGE Document C None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next1');
        P.Next();
        Mark('next2');
        P.Next();
        Mark('past');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next1', 'CB');
        Observer.Expect('next2', 'CC');
        Observer.Expect('past', '');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentCNone_GoToKey()
    var
        P: TestPage "PGE Document C None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('C');
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'CA CB CC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentCNone_Filter()
    var
        P: TestPage "PGE Document C None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Filter.SetFilter("No.", 'B|C');
        Mark('filter');
        MarkText('at', P."No.".Value());
        P.Filter.SetFilter("No.", 'X');
        Mark('none');
        P.Close();
        Mark('close');
        Observer.Expect('filter', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('none', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentCNone_Upd()
    var
        P: TestPage "PGE Document C None";
    begin
        Seed();
        P.OpenEdit();
        P.Next();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentCNone_SetNext()
    var
        P: TestPage "PGE Document C None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Name.SetValue('x');
        Mark('set');
        P.Next();
        Mark('next');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('set', '');
        Observer.Expect('next', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentCEmpty_View()
    var
        P: TestPage "PGE Document C Empty";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentCEmpty_New()
    var
        P: TestPage "PGE Document C Empty";
    begin
        Seed();
        P.OpenNew();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'C');
        Observer.Expect('at', '|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentCEmpty_Next()
    var
        P: TestPage "PGE Document C Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next1');
        P.Next();
        Mark('next2');
        P.Next();
        Mark('past');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next1', 'CB');
        Observer.Expect('next2', 'CC');
        Observer.Expect('past', '');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentCEmpty_GoToKey()
    var
        P: TestPage "PGE Document C Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('C');
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'CA CB CC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentCEmpty_Filter()
    var
        P: TestPage "PGE Document C Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Filter.SetFilter("No.", 'B|C');
        Mark('filter');
        MarkText('at', P."No.".Value());
        P.Filter.SetFilter("No.", 'X');
        Mark('none');
        P.Close();
        Mark('close');
        Observer.Expect('filter', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('none', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentCEmpty_Upd()
    var
        P: TestPage "PGE Document C Empty";
    begin
        Seed();
        P.OpenEdit();
        P.Next();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentCEmpty_SetNext()
    var
        P: TestPage "PGE Document C Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Name.SetValue('x');
        Mark('set');
        P.Next();
        Mark('next');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('set', '');
        Observer.Expect('next', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGNone_View()
    var
        P: TestPage "PGE ListPlus G None";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGNone_Edit()
    var
        P: TestPage "PGE ListPlus G None";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGNone_New()
    var
        P: TestPage "PGE ListPlus G None";
    begin
        Seed();
        P.OpenNew();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', '');
        Observer.Expect('at', '|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGNone_NewSet()
    var
        P: TestPage "PGE ListPlus G None";
    begin
        Seed();
        P.OpenNew();
        Log.Forget();
        P."No.".SetValue('N');
        Mark('no');
        P.Name.SetValue('n');
        Mark('name');
        P.Close();
        Mark('close');
        Observer.Expect('no', '');
        Observer.Expect('name', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGNone_GoToRec()
    var
        P: TestPage "PGE ListPlus G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        Row.Get('B');
        P.GoToRecord(Row);
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GA GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGNone_GoToKey()
    var
        P: TestPage "PGE ListPlus G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('C');
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GA GB GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGNone_Next()
    var
        P: TestPage "PGE ListPlus G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next1');
        P.Next();
        Mark('next2');
        P.Next();
        Mark('past');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next1', 'GB');
        Observer.Expect('next2', 'GC');
        Observer.Expect('past', '');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGNone_First()
    var
        P: TestPage "PGE ListPlus G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.First();
        Mark('first');
        P.Last();
        Mark('last');
        P.Previous();
        Mark('prev');
        P.First();
        Mark('first2');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('first', 'GA');
        Observer.Expect('last', 'GC');
        Observer.Expect('prev', 'GB');
        Observer.Expect('first2', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGNone_Filter()
    var
        P: TestPage "PGE ListPlus G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Filter.SetFilter("No.", 'B|C');
        Mark('filter');
        MarkText('at', P."No.".Value());
        P.Filter.SetFilter("No.", 'X');
        Mark('none');
        P.Close();
        Mark('close');
        Observer.Expect('filter', 'GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('none', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGNone_Nop()
    var
        P: TestPage "PGE ListPlus G None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Nop.Invoke();
        Mark('nop');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('nop', 'GA GA GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGNone_Upd()
    var
        P: TestPage "PGE ListPlus G None";
    begin
        Seed();
        P.OpenEdit();
        P.Next();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GB GB GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGNone_Save()
    var
        P: TestPage "PGE ListPlus G None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Save.Invoke();
        Mark('save');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('save', 'GA GA GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGNone_SetNext()
    var
        P: TestPage "PGE ListPlus G None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Name.SetValue('x');
        Mark('set');
        P.Next();
        Mark('next');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('set', '');
        Observer.Expect('next', 'GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGNone_NoRows()
    var
        P: TestPage "PGE ListPlus G None";
    begin
        Seed();
        Row.DeleteAll();
        P.OpenView();
        Mark('view');
        P.Close();
        Mark('close view');
        P.OpenEdit();
        Mark('edit');
        P.Close();
        Mark('close');
        Observer.Expect('view', '');
        Observer.Expect('close view', '');
        Observer.Expect('edit', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGEmpty_View()
    var
        P: TestPage "PGE ListPlus G Empty";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGEmpty_Edit()
    var
        P: TestPage "PGE ListPlus G Empty";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGEmpty_New()
    var
        P: TestPage "PGE ListPlus G Empty";
    begin
        Seed();
        P.OpenNew();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', '');
        Observer.Expect('at', '|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGEmpty_NewSet()
    var
        P: TestPage "PGE ListPlus G Empty";
    begin
        Seed();
        P.OpenNew();
        Log.Forget();
        P."No.".SetValue('N');
        Mark('no');
        P.Name.SetValue('n');
        Mark('name');
        P.Close();
        Mark('close');
        Observer.Expect('no', '');
        Observer.Expect('name', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGEmpty_GoToRec()
    var
        P: TestPage "PGE ListPlus G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        Row.Get('B');
        P.GoToRecord(Row);
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GA GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGEmpty_GoToKey()
    var
        P: TestPage "PGE ListPlus G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('C');
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GA GB GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGEmpty_Next()
    var
        P: TestPage "PGE ListPlus G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next1');
        P.Next();
        Mark('next2');
        P.Next();
        Mark('past');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next1', 'GB');
        Observer.Expect('next2', 'GC');
        Observer.Expect('past', '');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGEmpty_First()
    var
        P: TestPage "PGE ListPlus G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.First();
        Mark('first');
        P.Last();
        Mark('last');
        P.Previous();
        Mark('prev');
        P.First();
        Mark('first2');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('first', 'GA');
        Observer.Expect('last', 'GC');
        Observer.Expect('prev', 'GB');
        Observer.Expect('first2', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGEmpty_Filter()
    var
        P: TestPage "PGE ListPlus G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Filter.SetFilter("No.", 'B|C');
        Mark('filter');
        MarkText('at', P."No.".Value());
        P.Filter.SetFilter("No.", 'X');
        Mark('none');
        P.Close();
        Mark('close');
        Observer.Expect('filter', 'GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('none', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGEmpty_Nop()
    var
        P: TestPage "PGE ListPlus G Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Nop.Invoke();
        Mark('nop');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('nop', 'GA GA GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGEmpty_Upd()
    var
        P: TestPage "PGE ListPlus G Empty";
    begin
        Seed();
        P.OpenEdit();
        P.Next();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GB GB GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGEmpty_Save()
    var
        P: TestPage "PGE ListPlus G Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Save.Invoke();
        Mark('save');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('save', 'GA GA GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGEmpty_SetNext()
    var
        P: TestPage "PGE ListPlus G Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Name.SetValue('x');
        Mark('set');
        P.Next();
        Mark('next');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('set', '');
        Observer.Expect('next', 'GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusGEmpty_NoRows()
    var
        P: TestPage "PGE ListPlus G Empty";
    begin
        Seed();
        Row.DeleteAll();
        P.OpenView();
        Mark('view');
        P.Close();
        Mark('close view');
        P.OpenEdit();
        Mark('edit');
        P.Close();
        Mark('close');
        Observer.Expect('view', '');
        Observer.Expect('close view', '');
        Observer.Expect('edit', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusCNone_View()
    var
        P: TestPage "PGE ListPlus C None";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusCNone_New()
    var
        P: TestPage "PGE ListPlus C None";
    begin
        Seed();
        P.OpenNew();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'C');
        Observer.Expect('at', '|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusCNone_Next()
    var
        P: TestPage "PGE ListPlus C None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next1');
        P.Next();
        Mark('next2');
        P.Next();
        Mark('past');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next1', 'CB');
        Observer.Expect('next2', 'CC');
        Observer.Expect('past', '');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusCNone_GoToKey()
    var
        P: TestPage "PGE ListPlus C None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('C');
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'CA CB CC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusCNone_Filter()
    var
        P: TestPage "PGE ListPlus C None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Filter.SetFilter("No.", 'B|C');
        Mark('filter');
        MarkText('at', P."No.".Value());
        P.Filter.SetFilter("No.", 'X');
        Mark('none');
        P.Close();
        Mark('close');
        Observer.Expect('filter', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('none', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusCNone_Upd()
    var
        P: TestPage "PGE ListPlus C None";
    begin
        Seed();
        P.OpenEdit();
        P.Next();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusCNone_SetNext()
    var
        P: TestPage "PGE ListPlus C None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Name.SetValue('x');
        Mark('set');
        P.Next();
        Mark('next');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('set', '');
        Observer.Expect('next', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusCEmpty_View()
    var
        P: TestPage "PGE ListPlus C Empty";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusCEmpty_New()
    var
        P: TestPage "PGE ListPlus C Empty";
    begin
        Seed();
        P.OpenNew();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'C');
        Observer.Expect('at', '|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusCEmpty_Next()
    var
        P: TestPage "PGE ListPlus C Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next1');
        P.Next();
        Mark('next2');
        P.Next();
        Mark('past');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next1', 'CB');
        Observer.Expect('next2', 'CC');
        Observer.Expect('past', '');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusCEmpty_GoToKey()
    var
        P: TestPage "PGE ListPlus C Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('C');
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'CA CB CC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusCEmpty_Filter()
    var
        P: TestPage "PGE ListPlus C Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Filter.SetFilter("No.", 'B|C');
        Mark('filter');
        MarkText('at', P."No.".Value());
        P.Filter.SetFilter("No.", 'X');
        Mark('none');
        P.Close();
        Mark('close');
        Observer.Expect('filter', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('none', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusCEmpty_Upd()
    var
        P: TestPage "PGE ListPlus C Empty";
    begin
        Seed();
        P.OpenEdit();
        P.Next();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusCEmpty_SetNext()
    var
        P: TestPage "PGE ListPlus C Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Name.SetValue('x');
        Mark('set');
        P.Next();
        Mark('next');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('set', '');
        Observer.Expect('next', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGNone_View()
    var
        P: TestPage "PGE Worksheet G None";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGNone_Edit()
    var
        P: TestPage "PGE Worksheet G None";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGNone_New()
    var
        P: TestPage "PGE Worksheet G None";
    begin
        Seed();
        asserterror P.OpenNew();
        Observer.ObserveError('open');
        Mark('log');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''78067''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGNone_GoToRec()
    var
        P: TestPage "PGE Worksheet G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        Row.Get('B');
        P.GoToRecord(Row);
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', '');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', 'GB');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGNone_GoToKey()
    var
        P: TestPage "PGE Worksheet G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('C');
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', '');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', 'GC');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGNone_Next()
    var
        P: TestPage "PGE Worksheet G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next1');
        P.Next();
        Mark('next2');
        P.Next();
        Mark('past');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next1', '');
        Observer.Expect('next2', '');
        Observer.Expect('past', '');
        Observer.Expect('at', '|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGNone_First()
    var
        P: TestPage "PGE Worksheet G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.First();
        Mark('first');
        P.Last();
        Mark('last');
        P.Previous();
        Mark('prev');
        P.First();
        Mark('first2');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('first', '');
        Observer.Expect('last', '');
        Observer.Expect('prev', '');
        Observer.Expect('first2', '');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', 'GA');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGNone_Filter()
    var
        P: TestPage "PGE Worksheet G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Filter.SetFilter("No.", 'B|C');
        Mark('filter');
        MarkText('at', P."No.".Value());
        P.Filter.SetFilter("No.", 'X');
        Mark('none');
        P.Close();
        Mark('close');
        Observer.Expect('filter', 'GB GC');
        Observer.Expect('at', 'B|');
        Observer.Expect('none', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGNone_Nop()
    var
        P: TestPage "PGE Worksheet G None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Nop.Invoke();
        Mark('nop');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('nop', 'GA GA GA GB GC GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGNone_Upd()
    var
        P: TestPage "PGE Worksheet G None";
    begin
        Seed();
        P.OpenEdit();
        P.Next();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GB GB GB GB GC GB GA');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', 'GB');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGNone_Save()
    var
        P: TestPage "PGE Worksheet G None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Save.Invoke();
        Mark('save');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('save', 'GA GA GA GB GC GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGNone_SetNext()
    var
        P: TestPage "PGE Worksheet G None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Name.SetValue('x');
        Mark('set');
        P.Next();
        Mark('next');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('set', '');
        Observer.Expect('next', '');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', 'GB');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGNone_NoRows()
    var
        P: TestPage "PGE Worksheet G None";
    begin
        Seed();
        Row.DeleteAll();
        P.OpenView();
        Mark('view');
        P.Close();
        Mark('close view');
        P.OpenEdit();
        Mark('edit');
        P.Close();
        Mark('close');
        Observer.Expect('view', '');
        Observer.Expect('close view', '');
        Observer.Expect('edit', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGEmpty_View()
    var
        P: TestPage "PGE Worksheet G Empty";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGEmpty_Edit()
    var
        P: TestPage "PGE Worksheet G Empty";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGEmpty_New()
    var
        P: TestPage "PGE Worksheet G Empty";
    begin
        Seed();
        asserterror P.OpenNew();
        Observer.ObserveError('open');
        Mark('log');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''78068''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGEmpty_GoToRec()
    var
        P: TestPage "PGE Worksheet G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        Row.Get('B');
        P.GoToRecord(Row);
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', '');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', 'GB');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGEmpty_GoToKey()
    var
        P: TestPage "PGE Worksheet G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('C');
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', '');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', 'GC');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGEmpty_Next()
    var
        P: TestPage "PGE Worksheet G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next1');
        P.Next();
        Mark('next2');
        P.Next();
        Mark('past');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next1', '');
        Observer.Expect('next2', '');
        Observer.Expect('past', '');
        Observer.Expect('at', '|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGEmpty_First()
    var
        P: TestPage "PGE Worksheet G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.First();
        Mark('first');
        P.Last();
        Mark('last');
        P.Previous();
        Mark('prev');
        P.First();
        Mark('first2');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('first', '');
        Observer.Expect('last', '');
        Observer.Expect('prev', '');
        Observer.Expect('first2', '');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', 'GA');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGEmpty_Filter()
    var
        P: TestPage "PGE Worksheet G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Filter.SetFilter("No.", 'B|C');
        Mark('filter');
        MarkText('at', P."No.".Value());
        P.Filter.SetFilter("No.", 'X');
        Mark('none');
        P.Close();
        Mark('close');
        Observer.Expect('filter', 'GB GC');
        Observer.Expect('at', 'B|');
        Observer.Expect('none', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGEmpty_Nop()
    var
        P: TestPage "PGE Worksheet G Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Nop.Invoke();
        Mark('nop');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('nop', 'GA GA GA GB GC GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGEmpty_Upd()
    var
        P: TestPage "PGE Worksheet G Empty";
    begin
        Seed();
        P.OpenEdit();
        P.Next();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GB GB GB GB GC GB GA');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', 'GB');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGEmpty_Save()
    var
        P: TestPage "PGE Worksheet G Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Save.Invoke();
        Mark('save');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('save', 'GA GA GA GB GC GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGEmpty_SetNext()
    var
        P: TestPage "PGE Worksheet G Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Name.SetValue('x');
        Mark('set');
        P.Next();
        Mark('next');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('set', '');
        Observer.Expect('next', '');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', 'GB');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetGEmpty_NoRows()
    var
        P: TestPage "PGE Worksheet G Empty";
    begin
        Seed();
        Row.DeleteAll();
        P.OpenView();
        Mark('view');
        P.Close();
        Mark('close view');
        P.OpenEdit();
        Mark('edit');
        P.Close();
        Mark('close');
        Observer.Expect('view', '');
        Observer.Expect('close view', '');
        Observer.Expect('edit', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetCNone_View()
    var
        P: TestPage "PGE Worksheet C None";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetCNone_New()
    var
        P: TestPage "PGE Worksheet C None";
    begin
        Seed();
        asserterror P.OpenNew();
        Observer.ObserveError('open');
        Mark('log');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''78069''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetCNone_Next()
    var
        P: TestPage "PGE Worksheet C None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next1');
        P.Next();
        Mark('next2');
        P.Next();
        Mark('past');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next1', 'CB');
        Observer.Expect('next2', 'CC');
        Observer.Expect('past', 'C');
        Observer.Expect('at', '|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetCNone_GoToKey()
    var
        P: TestPage "PGE Worksheet C None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('C');
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'CB CC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetCNone_Filter()
    var
        P: TestPage "PGE Worksheet C None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Filter.SetFilter("No.", 'B|C');
        Mark('filter');
        MarkText('at', P."No.".Value());
        P.Filter.SetFilter("No.", 'X');
        Mark('none');
        P.Close();
        Mark('close');
        Observer.Expect('filter', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('none', 'CX CX');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetCNone_Upd()
    var
        P: TestPage "PGE Worksheet C None";
    begin
        Seed();
        P.OpenEdit();
        P.Next();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetCNone_SetNext()
    var
        P: TestPage "PGE Worksheet C None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Name.SetValue('x');
        Mark('set');
        P.Next();
        Mark('next');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('set', '');
        Observer.Expect('next', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetCEmpty_View()
    var
        P: TestPage "PGE Worksheet C Empty";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetCEmpty_New()
    var
        P: TestPage "PGE Worksheet C Empty";
    begin
        Seed();
        asserterror P.OpenNew();
        Observer.ObserveError('open');
        Mark('log');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''78070''.');
        Observer.Expect('open|code', 'NotSupportedPageViewMode');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetCEmpty_Next()
    var
        P: TestPage "PGE Worksheet C Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next1');
        P.Next();
        Mark('next2');
        P.Next();
        Mark('past');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next1', 'CB');
        Observer.Expect('next2', 'CC');
        Observer.Expect('past', 'C');
        Observer.Expect('at', '|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetCEmpty_GoToKey()
    var
        P: TestPage "PGE Worksheet C Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('C');
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'CB CC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetCEmpty_Filter()
    var
        P: TestPage "PGE Worksheet C Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Filter.SetFilter("No.", 'B|C');
        Mark('filter');
        MarkText('at', P."No.".Value());
        P.Filter.SetFilter("No.", 'X');
        Mark('none');
        P.Close();
        Mark('close');
        Observer.Expect('filter', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('none', 'CX CX');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetCEmpty_Upd()
    var
        P: TestPage "PGE Worksheet C Empty";
    begin
        Seed();
        P.OpenEdit();
        P.Next();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure WorksheetCEmpty_SetNext()
    var
        P: TestPage "PGE Worksheet C Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Name.SetValue('x');
        Mark('set');
        P.Next();
        Mark('next');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('set', '');
        Observer.Expect('next', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NavigateGNone_View()
    var
        P: TestPage "PGE Navigate G None";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NavigateGNone_Edit()
    var
        P: TestPage "PGE Navigate G None";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NavigateGNone_Next()
    var
        P: TestPage "PGE Navigate G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next1');
        P.Next();
        Mark('next2');
        P.Next();
        Mark('past');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next1', 'GB');
        Observer.Expect('next2', 'GC');
        Observer.Expect('past', '');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NavigateGNone_GoToKey()
    var
        P: TestPage "PGE Navigate G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('C');
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GA GB GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NavigateGNone_Upd()
    var
        P: TestPage "PGE Navigate G None";
    begin
        Seed();
        P.OpenEdit();
        P.Next();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GB GB GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NavigateGEmpty_View()
    var
        P: TestPage "PGE Navigate G Empty";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NavigateGEmpty_Edit()
    var
        P: TestPage "PGE Navigate G Empty";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NavigateGEmpty_Next()
    var
        P: TestPage "PGE Navigate G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next1');
        P.Next();
        Mark('next2');
        P.Next();
        Mark('past');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next1', 'GB');
        Observer.Expect('next2', 'GC');
        Observer.Expect('past', '');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NavigateGEmpty_GoToKey()
    var
        P: TestPage "PGE Navigate G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('C');
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GA GB GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NavigateGEmpty_Upd()
    var
        P: TestPage "PGE Navigate G Empty";
    begin
        Seed();
        P.OpenEdit();
        P.Next();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GB GB GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DialogGNone_View()
    var
        P: TestPage "PGE Dialog G None";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DialogGNone_Edit()
    var
        P: TestPage "PGE Dialog G None";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DialogGNone_Next()
    var
        P: TestPage "PGE Dialog G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next1');
        P.Next();
        Mark('next2');
        P.Next();
        Mark('past');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next1', 'GB');
        Observer.Expect('next2', 'GC');
        Observer.Expect('past', '');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DialogGNone_GoToKey()
    var
        P: TestPage "PGE Dialog G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('C');
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GA GB GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DialogGNone_Upd()
    var
        P: TestPage "PGE Dialog G None";
    begin
        Seed();
        P.OpenEdit();
        P.Next();
        Log.Forget();
        asserterror P.Upd.Invoke();
        Observer.ObserveError('upd');
        Mark('log');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd|text', 'The action with ID = n is not found on the page.');
        Observer.Expect('upd|code', 'TestActionNotFound');
        Observer.Expect('log', '');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DialogGEmpty_View()
    var
        P: TestPage "PGE Dialog G Empty";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DialogGEmpty_Edit()
    var
        P: TestPage "PGE Dialog G Empty";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DialogGEmpty_Next()
    var
        P: TestPage "PGE Dialog G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next1');
        P.Next();
        Mark('next2');
        P.Next();
        Mark('past');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next1', 'GB');
        Observer.Expect('next2', 'GC');
        Observer.Expect('past', '');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DialogGEmpty_GoToKey()
    var
        P: TestPage "PGE Dialog G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('C');
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GA GB GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DialogGEmpty_Upd()
    var
        P: TestPage "PGE Dialog G Empty";
    begin
        Seed();
        P.OpenEdit();
        P.Next();
        Log.Forget();
        asserterror P.Upd.Invoke();
        Observer.ObserveError('upd');
        Mark('log');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd|text', 'The action with ID = n is not found on the page.');
        Observer.Expect('upd|code', 'TestActionNotFound');
        Observer.Expect('log', '');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Observer.Discard();
        Row.DeleteAll();
        AddRow('A', 'H1', 1);
        AddRow('B', 'H1', 2);
        AddRow('C', 'H2', 3);
        Log.Reset();
    end;

    local procedure AddRow(No: Code[10]; HostNo: Code[10]; Qty: Integer)
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := 'n' + No;
        Row."Host No." := HostNo;
        Row.Qty := Qty;
        Row.Insert();
    end;

    // The subscriber calls since the last mark, in order: the tag of the event (or trigger) and the key of Rec.
    local procedure Mark(Name: Text)
    begin
        Observer.Observe(Name, Log.Take());
    end;

    // A value the page shows, and the subscriber calls that reading it caused.
    local procedure MarkText(Name: Text; Shown: Text)
    begin
        Observer.Observe(Name, Shown + '|' + Log.Take());
    end;
}
