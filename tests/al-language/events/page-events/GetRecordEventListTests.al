// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 78031 and 78032 (GetRecordEventTables.al), the pages, log and subscribers of GetRecordEventListObjects.al
// Probe: a List page with a page event subscriber: OpenView, OpenEdit, OpenNew, SetValue, GoToRecord, GoToKey, Next, First, Last, Previous, a test filter, an action without an update, with
//   CurrPage.Update(false) and with CurrPage.Update(true), and Close;
//   also a temporary source table, Page.Run and Page.RunModal with a handler, a page extension with the trigger, both events at once.
// Facts asserted:
//   A test marks a step; the mark holds the subscriber calls since the last mark, in order. G + key = OnAfterGetRecordEvent, C + key =
//   OnAfterGetCurrRecordEvent, t + key = the page's own OnAfterGetRecord, x + key = the OnAfterGetRecord of a page extension; a page over "PGE Host"
//   puts an H before G. "value|calls" is a value the page shows and the calls that reading it caused.
//   - A subscriber of OnAfterGetRecordEvent (or OnAfterGetCurrRecordEvent) runs on a page that does not declare the trigger exactly as on the same page
//     with an empty trigger: the tests _None_ and _Empty_ of one name assert the same calls, the same order, the same shown values and the same errors.
//   - A page with a repeater reads all rows at the open. Next, GoToRecord and GoToKey then raise no OnAfterGetRecordEvent; Close raises it for the current
//     row when the last row the page read is another row, and not when the view is empty.
//   - An error of the subscriber reaches the test: the call that reads the row raises it (code Dialog from OnAfterGetRecordEvent,
//     Dialog:TargetInvocation from OnAfterGetCurrRecordEvent) and the page is closed; GoToKey, which reads on, raises 'The TestPage is not open.'
//   - A page extension's OnAfterGetRecord runs before the event, also when the page itself has no trigger.
//   - An error of the subscriber at the read of Close has the text 'One or more errors occurred while closing the page.' in front and the code TestWrapped.
//   - A value the subscriber writes into Rec is shown, and is stored when the test then edits the row.
// Observed on BC 28.5 with a standalone app of these files.
// BC versions: 27 to 29 (CI matrix)

codeunit 78035 "PGE List Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Record "PGE Row";
        Observer: Codeunit "Probe Observer"; // global: a `_More` test reads the rest of a cut observation from it
        Log: Codeunit "PGE List Log";

    [Test]
    procedure GNone_View()
    var
        P: TestPage "PGE List G None";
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
    procedure GNone_Edit()
    var
        P: TestPage "PGE List G None";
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
    procedure GNone_New()
    var
        P: TestPage "PGE List G None";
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
    procedure GNone_NewSet()
    var
        P: TestPage "PGE List G None";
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
    procedure GNone_GoToRec()
    var
        P: TestPage "PGE List G None";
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
    procedure GNone_GoToKey()
    var
        P: TestPage "PGE List G None";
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
    procedure GNone_Next()
    var
        P: TestPage "PGE List G None";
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
        Observer.Expect('at', 'C|');
        Observer.Expect('close', 'GC');
        Observer.Verify();
    end;

    [Test]
    procedure GNone_First()
    var
        P: TestPage "PGE List G None";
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
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure GNone_Filter()
    var
        P: TestPage "PGE List G None";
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
    procedure GNone_Nop()
    var
        P: TestPage "PGE List G None";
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
    procedure GNone_Upd()
    var
        P: TestPage "PGE List G None";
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
    procedure GNone_Save()
    var
        P: TestPage "PGE List G None";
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
    procedure GNone_SetNext()
    var
        P: TestPage "PGE List G None";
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
    procedure GNone_NoRows()
    var
        P: TestPage "PGE List G None";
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
    procedure GEmpty_View()
    var
        P: TestPage "PGE List G Empty";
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
    procedure GEmpty_Edit()
    var
        P: TestPage "PGE List G Empty";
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
    procedure GEmpty_New()
    var
        P: TestPage "PGE List G Empty";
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
    procedure GEmpty_NewSet()
    var
        P: TestPage "PGE List G Empty";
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
    procedure GEmpty_GoToRec()
    var
        P: TestPage "PGE List G Empty";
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
    procedure GEmpty_GoToKey()
    var
        P: TestPage "PGE List G Empty";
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
    procedure GEmpty_Next()
    var
        P: TestPage "PGE List G Empty";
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
        Observer.Expect('at', 'C|');
        Observer.Expect('close', 'GC');
        Observer.Verify();
    end;

    [Test]
    procedure GEmpty_First()
    var
        P: TestPage "PGE List G Empty";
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
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure GEmpty_Filter()
    var
        P: TestPage "PGE List G Empty";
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
    procedure GEmpty_Nop()
    var
        P: TestPage "PGE List G Empty";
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
    procedure GEmpty_Upd()
    var
        P: TestPage "PGE List G Empty";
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
    procedure GEmpty_Save()
    var
        P: TestPage "PGE List G Empty";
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
    procedure GEmpty_SetNext()
    var
        P: TestPage "PGE List G Empty";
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
    procedure GEmpty_NoRows()
    var
        P: TestPage "PGE List G Empty";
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
    procedure CNone_View()
    var
        P: TestPage "PGE List C None";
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
    procedure CNone_Edit()
    var
        P: TestPage "PGE List C None";
    begin
        Seed();
        P.OpenEdit();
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
    procedure CNone_New()
    var
        P: TestPage "PGE List C None";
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
    procedure CNone_NewSet()
    var
        P: TestPage "PGE List C None";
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
    procedure CNone_GoToRec()
    var
        P: TestPage "PGE List C None";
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
        Observer.Expect('goto', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CNone_GoToKey()
    var
        P: TestPage "PGE List C None";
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
    procedure CNone_Next()
    var
        P: TestPage "PGE List C None";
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
    procedure CNone_First()
    var
        P: TestPage "PGE List C None";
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
        Observer.Expect('last', 'CC');
        Observer.Expect('prev', 'CB');
        Observer.Expect('first2', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CNone_Filter()
    var
        P: TestPage "PGE List C None";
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
    procedure CNone_Nop()
    var
        P: TestPage "PGE List C None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Nop.Invoke();
        Mark('nop');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('nop', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CNone_Upd()
    var
        P: TestPage "PGE List C None";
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
    procedure CNone_Save()
    var
        P: TestPage "PGE List C None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Save.Invoke();
        Mark('save');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('save', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CNone_SetNext()
    var
        P: TestPage "PGE List C None";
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
    procedure CNone_NoRows()
    var
        P: TestPage "PGE List C None";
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
        Observer.Expect('edit', 'C C');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CEmpty_View()
    var
        P: TestPage "PGE List C Empty";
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
    procedure CEmpty_Edit()
    var
        P: TestPage "PGE List C Empty";
    begin
        Seed();
        P.OpenEdit();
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
    procedure CEmpty_New()
    var
        P: TestPage "PGE List C Empty";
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
    procedure CEmpty_NewSet()
    var
        P: TestPage "PGE List C Empty";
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
    procedure CEmpty_GoToRec()
    var
        P: TestPage "PGE List C Empty";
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
        Observer.Expect('goto', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CEmpty_GoToKey()
    var
        P: TestPage "PGE List C Empty";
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
    procedure CEmpty_Next()
    var
        P: TestPage "PGE List C Empty";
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
    procedure CEmpty_First()
    var
        P: TestPage "PGE List C Empty";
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
        Observer.Expect('last', 'CC');
        Observer.Expect('prev', 'CB');
        Observer.Expect('first2', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CEmpty_Filter()
    var
        P: TestPage "PGE List C Empty";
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
    procedure CEmpty_Nop()
    var
        P: TestPage "PGE List C Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Nop.Invoke();
        Mark('nop');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('nop', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CEmpty_Upd()
    var
        P: TestPage "PGE List C Empty";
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
    procedure CEmpty_Save()
    var
        P: TestPage "PGE List C Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Save.Invoke();
        Mark('save');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('save', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CEmpty_SetNext()
    var
        P: TestPage "PGE List C Empty";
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
    procedure CEmpty_NoRows()
    var
        P: TestPage "PGE List C Empty";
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
        Observer.Expect('edit', 'C C');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure GLog_View()
    var
        P: TestPage "PGE List G Log";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'tA GA tB GB tC GC tA GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure GLog_Edit()
    var
        P: TestPage "PGE List G Log";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'tA GA tB GB tC GC tA GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure GLog_New()
    var
        P: TestPage "PGE List G Log";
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
    procedure GLog_NewSet()
    var
        P: TestPage "PGE List G Log";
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
    procedure GLog_GoToRec()
    var
        P: TestPage "PGE List G Log";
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
        Observer.Expect('close', 'tB GB');
        Observer.Verify();
    end;

    [Test]
    procedure GLog_GoToKey()
    var
        P: TestPage "PGE List G Log";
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
        Observer.Expect('close', 'tC GC');
        Observer.Verify();
    end;

    [Test]
    procedure GLog_Next()
    var
        P: TestPage "PGE List G Log";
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
        Observer.Expect('at', 'C|');
        Observer.Expect('close', 'tC GC');
        Observer.Verify();
    end;

    [Test]
    procedure GLog_First()
    var
        P: TestPage "PGE List G Log";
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
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure GLog_Filter()
    var
        P: TestPage "PGE List G Log";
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
        Observer.Expect('filter', 'tB GB tC GC');
        Observer.Expect('at', 'B|');
        Observer.Expect('none', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure GLog_Nop()
    var
        P: TestPage "PGE List G Log";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Nop.Invoke();
        Mark('nop');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('nop', 'tA GA tA GA tA GA tB GB tC GC tA GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure GLog_Upd()
    var
        P: TestPage "PGE List G Log";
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
        Observer.Expect('upd', 'tB GB tB GB tB GB tB GB tC GC tB GB tA GA');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', 'tB GB');
        Observer.Verify();
    end;

    [Test]
    procedure GLog_Save()
    var
        P: TestPage "PGE List G Log";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Save.Invoke();
        Mark('save');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('save', 'tA GA tA GA tA GA tB GB tC GC tA GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure GLog_SetNext()
    var
        P: TestPage "PGE List G Log";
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
        Observer.Expect('close', 'tB GB');
        Observer.Verify();
    end;

    [Test]
    procedure GLog_NoRows()
    var
        P: TestPage "PGE List G Log";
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
    procedure GExt_View()
    var
        P: TestPage "PGE List G Ext";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'xA GA xB GB xC GC xA GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure GExt_New()
    var
        P: TestPage "PGE List G Ext";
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
    procedure GExt_Next()
    var
        P: TestPage "PGE List G Ext";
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
        Observer.Expect('at', 'C|');
        Observer.Expect('close', 'xC GC');
        Observer.Verify();
    end;

    [Test]
    procedure GExt_GoToKey()
    var
        P: TestPage "PGE List G Ext";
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
        Observer.Expect('close', 'xC GC');
        Observer.Verify();
    end;

    [Test]
    procedure GExt_Filter()
    var
        P: TestPage "PGE List G Ext";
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
        Observer.Expect('filter', 'xB GB xC GC');
        Observer.Expect('at', 'B|');
        Observer.Expect('none', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure GExt_Upd()
    var
        P: TestPage "PGE List G Ext";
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
        Observer.Expect('upd', 'xB GB xB GB xB GB xB GB xC GC xB GB xA GA');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', 'xB GB');
        Observer.Verify();
    end;

    [Test]
    procedure GExt_SetNext()
    var
        P: TestPage "PGE List G Ext";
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
        Observer.Expect('close', 'xB GB');
        Observer.Verify();
    end;

    [Test]
    procedure BothNone_View()
    var
        P: TestPage "PGE List Both None";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA GB GC GA GA CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothNone_New()
    var
        P: TestPage "PGE List Both None";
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
    procedure BothNone_Next()
    var
        P: TestPage "PGE List Both None";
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
        Observer.Expect('next1', 'GB GB CB');
        Observer.Expect('next2', 'GC GC CC');
        Observer.Expect('past', '');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothNone_GoToKey()
    var
        P: TestPage "PGE List Both None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('C');
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GB GB CB GC GC CC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothNone_Filter()
    var
        P: TestPage "PGE List Both None";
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
        Observer.Expect('filter', 'GB GC GB GB CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('none', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothNone_Upd()
    var
        P: TestPage "PGE List Both None";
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
        Observer.Expect('upd', 'GB GB GB GC GB GA GB GB CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothNone_SetNext()
    var
        P: TestPage "PGE List Both None";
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
        Observer.Expect('next', 'GB GB CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure MixNone_View()
    var
        P: TestPage "PGE List Mix None";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA GB GC GA GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure MixNone_New()
    var
        P: TestPage "PGE List Mix None";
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
    procedure MixNone_Next()
    var
        P: TestPage "PGE List Mix None";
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
        Observer.Expect('next1', 'GB GB');
        Observer.Expect('next2', 'GC GC');
        Observer.Expect('past', '');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure MixNone_GoToKey()
    var
        P: TestPage "PGE List Mix None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('C');
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GB GB GC GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure MixNone_Filter()
    var
        P: TestPage "PGE List Mix None";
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
        Observer.Expect('filter', 'GB GC GB GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('none', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure MixNone_Upd()
    var
        P: TestPage "PGE List Mix None";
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
        Observer.Expect('upd', 'GB GB GB GC GB GA GB GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure MixNone_SetNext()
    var
        P: TestPage "PGE List Mix None";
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
        Observer.Expect('next', 'GB GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CalcNone_Shown()
    var
        P: TestPage "PGE List Calc None";
    begin
        Seed();
        P.OpenView();
        MarkText('open', P.Shown.Value());
        P.Next();
        MarkText('next', P.Shown.Value());
        P.GoToKey('C');
        MarkText('goto', P.Shown.Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA|GA GB GC GA');
        Observer.Expect('next', 'GB|');
        Observer.Expect('goto', 'GC|');
        Observer.Expect('close', 'GC');
        Observer.Verify();
    end;

    [Test]
    procedure GNone_SetShown()
    var
        P: TestPage "PGE List G None";
    begin
        Seed();
        Log.SetMode('set', '');
        P.OpenView();
        MarkText('open', P.Qty.Value());
        P.Next();
        MarkText('next', P.Qty.Value());
        P.Close();
        Row.Get('A');
        Observer.Observe('stored', Format(Row.Qty));
        Observer.Expect('open', '99|GA GB GC GA');
        Observer.Expect('next', '99|');
        Observer.Expect('stored', '1');
        Observer.Verify();
    end;

    [Test]
    procedure GNone_SetThenEdit()
    var
        P: TestPage "PGE List G None";
    begin
        Seed();
        Log.SetMode('set', '');
        P.OpenEdit();
        P.Name.SetValue('x');
        MarkText('qty', P.Qty.Value());
        P.Close();
        Row.Get('A');
        Observer.Observe('stored', Row.Name + ' ' + Format(Row.Qty));
        Observer.Expect('qty', '99|GA GB GC GA');
        Observer.Expect('stored', 'x 99');
        Observer.Verify();
    end;

    [Test]
    procedure GNone_ErrOpenA()
    var
        P: TestPage "PGE List G None";
    begin
        Seed();
        Log.SetMode('err', 'A');
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Mark('log');
        Observer.Expect('open|text', 'Raised for A');
        Observer.Expect('open|code', 'Dialog');
        Observer.Expect('log', 'GA');
        Observer.Verify();
    end;

    [Test]
    procedure GNone_ErrOpenB()
    var
        P: TestPage "PGE List G None";
    begin
        Seed();
        Log.SetMode('err', 'B');
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Mark('log');
        Observer.Expect('open|text', 'Raised for B');
        Observer.Expect('open|code', 'Dialog');
        Observer.Expect('log', 'GA GB');
        Observer.Verify();
    end;

    [Test]
    procedure GNone_ErrArmedGoTo()
    var
        P: TestPage "PGE List G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        Log.SetMode('err', 'C');
        P.GoToKey('C');
        Mark('goto');
        Log.SetMode('', '');
        P.Close();
        Mark('close');
        Observer.Expect('goto', '');
        Observer.Expect('close', 'GC');
        Observer.Verify();
    end;

    [Test]
    procedure GNone_ErrClose()
    var
        P: TestPage "PGE List G None";
    begin
        Seed();
        P.OpenView();
        P.Next();
        Log.Forget();
        Log.SetMode('err', 'B');
        asserterror begin
            P.Close();
            Error('(no error)');
        end;
        Observer.ObserveError('close');
        Mark('log');
        Observer.Expect('close|text', 'One or more errors occurred while closing the page.\\Raised for B');
        Observer.Expect('close|code', 'TestWrapped');
        Observer.Expect('log', 'GB');
        Observer.Verify();
    end;

    [Test]
    procedure CNone_ErrOpenA()
    var
        P: TestPage "PGE List C None";
    begin
        Seed();
        Log.SetMode('err', 'A');
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Mark('log');
        Observer.Expect('open|text', 'Raised for A');
        Observer.Expect('open|code', 'Dialog:TargetInvocation');
        Observer.Expect('log', 'CA');
        Observer.Verify();
    end;

    [Test]
    procedure CNone_ErrNext()
    var
        P: TestPage "PGE List C None";
    begin
        Seed();
        Log.SetMode('err', 'B');
        P.OpenView();
        Mark('open');
        asserterror P.Next();
        Observer.ObserveError('next');
        Mark('log');
        asserterror MarkText('at', P."No.".Value());
        Observer.ObserveError('at');
        Mark('log at');
        Observer.Expect('open', 'CA');
        Observer.Expect('next|text', 'Raised for B');
        Observer.Expect('next|code', 'Dialog:TargetInvocation');
        Observer.Expect('log', 'CB');
        Observer.Expect('at|text', 'The TestPage is not open.');
        Observer.Expect('at|code', 'TestPageNotOpened');
        Observer.Expect('log at', '');
        Observer.Verify();
    end;

    [Test]
    procedure CNone_ErrGoTo()
    var
        P: TestPage "PGE List C None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        Log.SetMode('err', 'C');
        asserterror P.GoToKey('C');
        Observer.ObserveError('goto');
        Mark('log');
        Observer.Expect('goto|text', 'The TestPage is not open.');
        Observer.Expect('goto|code', 'TestPageNotOpened');
        Observer.Expect('log', 'CB CC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalNoneHandler')]
    procedure GNone_Modal()
    begin
        Seed();
        Row.Get('B');
        Page.RunModal(Page::"PGE List G None");
        Mark('closed');
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('next', '');
        Observer.Expect('closed', 'GB');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalNoneHandler')]
    procedure GNone_ModalRec()
    begin
        Seed();
        Row.Get('B');
        Page.RunModal(Page::"PGE List G None", Row);
        Mark('closed');
        Observer.Expect('open', 'GB GC GB GA');
        Observer.Expect('at', 'B|');
        Observer.Expect('next', '');
        Observer.Expect('closed', 'GC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunNoneHandler')]
    procedure GNone_Run()
    begin
        Seed();
        Row.Get('B');
        Page.Run(Page::"PGE List G None");
        Mark('closed');
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('next', '');
        Observer.Expect('closed', 'GB');
        Observer.Verify();
    end;

    [Test]
    procedure BothEmpty_View()
    var
        P: TestPage "PGE List Both Empty";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA GB GC GA GA CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothEmpty_New()
    var
        P: TestPage "PGE List Both Empty";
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
    procedure BothEmpty_Next()
    var
        P: TestPage "PGE List Both Empty";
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
        Observer.Expect('next1', 'GB GB CB');
        Observer.Expect('next2', 'GC GC CC');
        Observer.Expect('past', '');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothEmpty_GoToKey()
    var
        P: TestPage "PGE List Both Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('C');
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GB GB CB GC GC CC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothEmpty_Filter()
    var
        P: TestPage "PGE List Both Empty";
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
        Observer.Expect('filter', 'GB GC GB GB CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('none', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothEmpty_Upd()
    var
        P: TestPage "PGE List Both Empty";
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
        Observer.Expect('upd', 'GB GB GB GC GB GA GB GB CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothEmpty_SetNext()
    var
        P: TestPage "PGE List Both Empty";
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
        Observer.Expect('next', 'GB GB CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure MixEmpty_View()
    var
        P: TestPage "PGE List Mix Empty";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA GB GC GA GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure MixEmpty_New()
    var
        P: TestPage "PGE List Mix Empty";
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
    procedure MixEmpty_Next()
    var
        P: TestPage "PGE List Mix Empty";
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
        Observer.Expect('next1', 'GB GB');
        Observer.Expect('next2', 'GC GC');
        Observer.Expect('past', '');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure MixEmpty_GoToKey()
    var
        P: TestPage "PGE List Mix Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('C');
        Mark('goto');
        MarkText('at', P."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GB GB GC GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure MixEmpty_Filter()
    var
        P: TestPage "PGE List Mix Empty";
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
        Observer.Expect('filter', 'GB GC GB GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('none', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure MixEmpty_Upd()
    var
        P: TestPage "PGE List Mix Empty";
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
        Observer.Expect('upd', 'GB GB GB GC GB GA GB GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure MixEmpty_SetNext()
    var
        P: TestPage "PGE List Mix Empty";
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
        Observer.Expect('next', 'GB GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CalcEmpty_Shown()
    var
        P: TestPage "PGE List Calc Empty";
    begin
        Seed();
        P.OpenView();
        MarkText('open', P.Shown.Value());
        P.Next();
        MarkText('next', P.Shown.Value());
        P.GoToKey('C');
        MarkText('goto', P.Shown.Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA|GA GB GC GA');
        Observer.Expect('next', 'GB|');
        Observer.Expect('goto', 'GC|');
        Observer.Expect('close', 'GC');
        Observer.Verify();
    end;

    [Test]
    procedure GEmpty_SetShown()
    var
        P: TestPage "PGE List G Empty";
    begin
        Seed();
        Log.SetMode('set', '');
        P.OpenView();
        MarkText('open', P.Qty.Value());
        P.Next();
        MarkText('next', P.Qty.Value());
        P.Close();
        Row.Get('A');
        Observer.Observe('stored', Format(Row.Qty));
        Observer.Expect('open', '99|GA GB GC GA');
        Observer.Expect('next', '99|');
        Observer.Expect('stored', '1');
        Observer.Verify();
    end;

    [Test]
    procedure GEmpty_SetThenEdit()
    var
        P: TestPage "PGE List G Empty";
    begin
        Seed();
        Log.SetMode('set', '');
        P.OpenEdit();
        P.Name.SetValue('x');
        MarkText('qty', P.Qty.Value());
        P.Close();
        Row.Get('A');
        Observer.Observe('stored', Row.Name + ' ' + Format(Row.Qty));
        Observer.Expect('qty', '99|GA GB GC GA');
        Observer.Expect('stored', 'x 99');
        Observer.Verify();
    end;

    [Test]
    procedure GEmpty_ErrOpenA()
    var
        P: TestPage "PGE List G Empty";
    begin
        Seed();
        Log.SetMode('err', 'A');
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Mark('log');
        Observer.Expect('open|text', 'Raised for A');
        Observer.Expect('open|code', 'Dialog');
        Observer.Expect('log', 'GA');
        Observer.Verify();
    end;

    [Test]
    procedure GEmpty_ErrOpenB()
    var
        P: TestPage "PGE List G Empty";
    begin
        Seed();
        Log.SetMode('err', 'B');
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Mark('log');
        Observer.Expect('open|text', 'Raised for B');
        Observer.Expect('open|code', 'Dialog');
        Observer.Expect('log', 'GA GB');
        Observer.Verify();
    end;

    [Test]
    procedure GEmpty_ErrArmedGoTo()
    var
        P: TestPage "PGE List G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        Log.SetMode('err', 'C');
        P.GoToKey('C');
        Mark('goto');
        Log.SetMode('', '');
        P.Close();
        Mark('close');
        Observer.Expect('goto', '');
        Observer.Expect('close', 'GC');
        Observer.Verify();
    end;

    [Test]
    procedure GEmpty_ErrClose()
    var
        P: TestPage "PGE List G Empty";
    begin
        Seed();
        P.OpenView();
        P.Next();
        Log.Forget();
        Log.SetMode('err', 'B');
        asserterror begin
            P.Close();
            Error('(no error)');
        end;
        Observer.ObserveError('close');
        Mark('log');
        Observer.Expect('close|text', 'One or more errors occurred while closing the page.\\Raised for B');
        Observer.Expect('close|code', 'TestWrapped');
        Observer.Expect('log', 'GB');
        Observer.Verify();
    end;

    [Test]
    procedure CEmpty_ErrOpenA()
    var
        P: TestPage "PGE List C Empty";
    begin
        Seed();
        Log.SetMode('err', 'A');
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Mark('log');
        Observer.Expect('open|text', 'Raised for A');
        Observer.Expect('open|code', 'Dialog:TargetInvocation');
        Observer.Expect('log', 'CA');
        Observer.Verify();
    end;

    [Test]
    procedure CEmpty_ErrNext()
    var
        P: TestPage "PGE List C Empty";
    begin
        Seed();
        Log.SetMode('err', 'B');
        P.OpenView();
        Mark('open');
        asserterror P.Next();
        Observer.ObserveError('next');
        Mark('log');
        asserterror MarkText('at', P."No.".Value());
        Observer.ObserveError('at');
        Mark('log at');
        Observer.Expect('open', 'CA');
        Observer.Expect('next|text', 'Raised for B');
        Observer.Expect('next|code', 'Dialog:TargetInvocation');
        Observer.Expect('log', 'CB');
        Observer.Expect('at|text', 'The TestPage is not open.');
        Observer.Expect('at|code', 'TestPageNotOpened');
        Observer.Expect('log at', '');
        Observer.Verify();
    end;

    [Test]
    procedure CEmpty_ErrGoTo()
    var
        P: TestPage "PGE List C Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        Log.SetMode('err', 'C');
        asserterror P.GoToKey('C');
        Observer.ObserveError('goto');
        Mark('log');
        Observer.Expect('goto|text', 'The TestPage is not open.');
        Observer.Expect('goto|code', 'TestPageNotOpened');
        Observer.Expect('log', 'CB CC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalEmptyHandler')]
    procedure GEmpty_Modal()
    begin
        Seed();
        Row.Get('B');
        Page.RunModal(Page::"PGE List G Empty");
        Mark('closed');
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('next', '');
        Observer.Expect('closed', 'GB');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalEmptyHandler')]
    procedure GEmpty_ModalRec()
    begin
        Seed();
        Row.Get('B');
        Page.RunModal(Page::"PGE List G Empty", Row);
        Mark('closed');
        Observer.Expect('open', 'GB GC GB GA');
        Observer.Expect('at', 'B|');
        Observer.Expect('next', '');
        Observer.Expect('closed', 'GC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunEmptyHandler')]
    procedure GEmpty_Run()
    begin
        Seed();
        Row.Get('B');
        Page.Run(Page::"PGE List G Empty");
        Mark('closed');
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('next', '');
        Observer.Expect('closed', 'GB');
        Observer.Verify();
    end;

    [Test]
    procedure TempNone_View()
    var
        P: TestPage "PGE List Temp None";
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
    procedure TempNone_New()
    var
        P: TestPage "PGE List Temp None";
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
    procedure TempNone_Next()
    var
        P: TestPage "PGE List Temp None";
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
        Observer.Expect('at', 'C|');
        Observer.Expect('close', 'GC');
        Observer.Verify();
    end;

    [Test]
    procedure TempNone_GoToKey()
    var
        P: TestPage "PGE List Temp None";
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
    procedure TempNone_Filter()
    var
        P: TestPage "PGE List Temp None";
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
    procedure TempNone_Upd()
    var
        P: TestPage "PGE List Temp None";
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
    procedure TempNone_SetNext()
    var
        P: TestPage "PGE List Temp None";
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
    procedure TempEmpty_View()
    var
        P: TestPage "PGE List Temp Empty";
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
    procedure TempEmpty_New()
    var
        P: TestPage "PGE List Temp Empty";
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
    procedure TempEmpty_Next()
    var
        P: TestPage "PGE List Temp Empty";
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
        Observer.Expect('at', 'C|');
        Observer.Expect('close', 'GC');
        Observer.Verify();
    end;

    [Test]
    procedure TempEmpty_GoToKey()
    var
        P: TestPage "PGE List Temp Empty";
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
    procedure TempEmpty_Filter()
    var
        P: TestPage "PGE List Temp Empty";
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
    procedure TempEmpty_Upd()
    var
        P: TestPage "PGE List Temp Empty";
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
    procedure TempEmpty_SetNext()
    var
        P: TestPage "PGE List Temp Empty";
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

    [ModalPageHandler]
    procedure ModalNoneHandler(var P: TestPage "PGE List G None")
    begin
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Next();
        Mark('next');
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure RunNoneHandler(var P: TestPage "PGE List G None")
    begin
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Next();
        Mark('next');
        P.Close();
    end;

    [ModalPageHandler]
    procedure ModalEmptyHandler(var P: TestPage "PGE List G Empty")
    begin
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Next();
        Mark('next');
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure RunEmptyHandler(var P: TestPage "PGE List G Empty")
    begin
        Mark('open');
        MarkText('at', P."No.".Value());
        P.Next();
        Mark('next');
        P.Close();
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
