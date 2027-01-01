// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 78031 and 78032 (GetRecordEventTables.al), the pages, log and subscribers of GetRecordEventPartsObjects.al
// Probe: a ListPart or CardPart with a page event subscriber on a host page, and a Card host that has the subscriber itself (with a plain ListPart).
//   The hosts per part type and event:
//   - OnAfterGetRecordEvent, ListPart: Card, Document and ListPlus hosts, and a FactBox of a Card.
//   - OnAfterGetRecordEvent, CardPart: a Card host and a FactBox of a Card.
//   - OnAfterGetCurrRecordEvent, ListPart and CardPart: a Card host only.
//   - The subscriber on the host: OnAfterGetRecordEvent only.
//   Steps: open, moves of the host, moves, filter, actions and edits of the part; which of them run differs by part type and host.
// Facts asserted:
//   A test marks a step; the mark holds the subscriber calls since the last mark, in order. G + key = OnAfterGetRecordEvent, C + key =
//   OnAfterGetCurrRecordEvent, t + key = the page's own OnAfterGetRecord, x + key = the OnAfterGetRecord of a page extension; a page over "PGE Host"
//   puts an H before G. "value|calls" is a value the page shows and the calls that reading it caused.
//   - A subscriber of OnAfterGetRecordEvent (or OnAfterGetCurrRecordEvent) runs on a page that does not declare the trigger exactly as on the same page
//     with an empty trigger: the tests _None_ and _Empty_ of one name assert the same calls, the same order, the same shown values and the same errors.
//   - An error of the subscriber reaches the test: the call that reads the row raises it (code Dialog from OnAfterGetRecordEvent,
//     Dialog:TargetInvocation from OnAfterGetCurrRecordEvent)
// Observed on BC 28.5 with a standalone app of these files.
// BC versions: 27 to 29 (CI matrix)

codeunit 78094 "PGE Part Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Record "PGE Row";
        Observer: Codeunit "Probe Observer"; // global: a `_More` test reads the rest of a cut observation from it
        Log: Codeunit "PGE Part Log";

    [Test]
    procedure ListGNone_View()
    var
        P: TestPage "PGE Host LP G None";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA GB GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGNone_Edit()
    var
        P: TestPage "PGE Host LP G None";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA GB GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGNone_New()
    var
        P: TestPage "PGE Host LP G None";
    begin
        Seed();
        P.OpenNew();
        Mark('open');
        P."No.".SetValue('H3');
        Mark('no');
        P.Name.SetValue('n');
        Mark('name');
        P.Close();
        Mark('close');
        Observer.Expect('open', '');
        Observer.Expect('no', '');
        Observer.Expect('name', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGNone_HostNext()
    var
        P: TestPage "PGE Host LP G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next', 'GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGNone_HostGoTo()
    var
        P: TestPage "PGE Host LP G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('H2');
        Mark('goto');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGNone_HostUpd()
    var
        P: TestPage "PGE Host LP G None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GA GB GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGNone_PartMove()
    var
        P: TestPage "PGE Host LP G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Lines.First();
        Mark('first');
        P.Lines.Next();
        Mark('next');
        P.Lines.Next();
        Mark('past');
        P.Lines.GoToKey('A');
        Mark('goto');
        P.Close();
        Mark('close');
        Observer.Expect('first', '');
        Observer.Expect('next', '');
        Observer.Expect('past', '');
        Observer.Expect('goto', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGNone_PartFilter()
    var
        P: TestPage "PGE Host LP G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Lines.Filter.SetFilter("No.", 'B');
        Mark('filter');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('filter', 'GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGNone_PartUpd()
    var
        P: TestPage "PGE Host LP G None";
    begin
        Seed();
        P.OpenEdit();
        P.Lines.Next();
        Log.Forget();
        P.Lines.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GB GB GB GB GA');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', 'GB');
        Observer.Verify();
    end;

    [Test]
    procedure ListGNone_PartSet()
    var
        P: TestPage "PGE Host LP G None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Lines.Name.SetValue('x');
        Mark('set');
        P.Lines.Next();
        Mark('next');
        P.Close();
        Mark('close');
        Observer.Expect('set', '');
        Observer.Expect('next', '');
        Observer.Expect('close', 'GB');
        Observer.Verify();
    end;

    [Test]
    procedure ListGNone_ErrOpen()
    var
        P: TestPage "PGE Host LP G None";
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
    procedure ListGNone_ErrHostNext()
    var
        P: TestPage "PGE Host LP G None";
    begin
        Seed();
        Log.SetMode('err', 'C');
        P.OpenView();
        Mark('open');
        asserterror P.Next();
        Observer.ObserveError('next');
        Mark('log');
        Observer.Expect('open', 'GA GB GA');
        Observer.Expect('next|text', 'Raised for C');
        Observer.Expect('next|code', 'Dialog');
        Observer.Expect('log', 'GC');
        Observer.Verify();
    end;

    [Test]
    procedure ListGNone_SetShown()
    var
        P: TestPage "PGE Host LP G None";
    begin
        Seed();
        Log.SetMode('set', '');
        P.OpenView();
        MarkText('open', P.Lines.Qty.Value());
        P.Lines.Next();
        MarkText('next', P.Lines.Qty.Value());
        P.Next();
        MarkText('host next', P.Lines.Qty.Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', '99|GA GB GA');
        Observer.Expect('next', '99|');
        Observer.Expect('host next', '99|GC');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentListNone_View()
    var
        P: TestPage "PGE Host Document None";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA GB GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentListNone_HostNext()
    var
        P: TestPage "PGE Host Document None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next', 'GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentListNone_HostUpd()
    var
        P: TestPage "PGE Host Document None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GA GB GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentListNone_PartMove()
    var
        P: TestPage "PGE Host Document None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Lines.First();
        Mark('first');
        P.Lines.Next();
        Mark('next');
        P.Lines.Next();
        Mark('past');
        P.Lines.GoToKey('A');
        Mark('goto');
        P.Close();
        Mark('close');
        Observer.Expect('first', '');
        Observer.Expect('next', '');
        Observer.Expect('past', '');
        Observer.Expect('goto', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentListNone_PartUpd()
    var
        P: TestPage "PGE Host Document None";
    begin
        Seed();
        P.OpenEdit();
        P.Lines.Next();
        Log.Forget();
        P.Lines.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GB GB GB GB GA');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', 'GB');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusListNone_View()
    var
        P: TestPage "PGE Host ListPlus None";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA GB GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusListNone_HostNext()
    var
        P: TestPage "PGE Host ListPlus None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next', 'GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusListNone_HostUpd()
    var
        P: TestPage "PGE Host ListPlus None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GA GB GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusListNone_PartMove()
    var
        P: TestPage "PGE Host ListPlus None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Lines.First();
        Mark('first');
        P.Lines.Next();
        Mark('next');
        P.Lines.Next();
        Mark('past');
        P.Lines.GoToKey('A');
        Mark('goto');
        P.Close();
        Mark('close');
        Observer.Expect('first', '');
        Observer.Expect('next', '');
        Observer.Expect('past', '');
        Observer.Expect('goto', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusListNone_PartUpd()
    var
        P: TestPage "PGE Host ListPlus None";
    begin
        Seed();
        P.OpenEdit();
        P.Lines.Next();
        Log.Forget();
        P.Lines.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GB GB GB GB GA');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', 'GB');
        Observer.Verify();
    end;

    [Test]
    procedure FactListNone_View()
    var
        P: TestPage "PGE Host FactList None";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA GB GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure FactListNone_HostNext()
    var
        P: TestPage "PGE Host FactList None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next', 'GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure FactListNone_HostUpd()
    var
        P: TestPage "PGE Host FactList None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GA GB GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure FactListNone_PartMove()
    var
        P: TestPage "PGE Host FactList None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Lines.First();
        Mark('first');
        P.Lines.Next();
        Mark('next');
        P.Lines.Next();
        Mark('past');
        P.Lines.GoToKey('A');
        Mark('goto');
        P.Close();
        Mark('close');
        Observer.Expect('first', '');
        Observer.Expect('next', '');
        Observer.Expect('past', '');
        Observer.Expect('goto', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure FactListNone_PartUpd()
    var
        P: TestPage "PGE Host FactList None";
    begin
        Seed();
        P.OpenEdit();
        P.Lines.Next();
        Log.Forget();
        P.Lines.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GB GB GB GB GA');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', 'GB');
        Observer.Verify();
    end;

    [Test]
    procedure HostNone_View()
    var
        P: TestPage "PGE Host Own None";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'HGH1');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostNone_Edit()
    var
        P: TestPage "PGE Host Own None";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'HGH1');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostNone_New()
    var
        P: TestPage "PGE Host Own None";
    begin
        Seed();
        P.OpenNew();
        Mark('open');
        P."No.".SetValue('H3');
        Mark('no');
        P.Name.SetValue('n');
        Mark('name');
        P.Close();
        Mark('close');
        Observer.Expect('open', '');
        Observer.Expect('no', '');
        Observer.Expect('name', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostNone_HostNext()
    var
        P: TestPage "PGE Host Own None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next', 'HGH2');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostNone_HostGoTo()
    var
        P: TestPage "PGE Host Own None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('H2');
        Mark('goto');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'HGH1 HGH2');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostNone_HostUpd()
    var
        P: TestPage "PGE Host Own None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'HGH1 HGH1 HGH1');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostNone_PartMove()
    var
        P: TestPage "PGE Host Own None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Lines.First();
        Mark('first');
        P.Lines.Next();
        Mark('next');
        P.Lines.Next();
        Mark('past');
        P.Lines.GoToKey('A');
        Mark('goto');
        P.Close();
        Mark('close');
        Observer.Expect('first', '');
        Observer.Expect('next', '');
        Observer.Expect('past', '');
        Observer.Expect('goto', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostNone_PartFilter()
    var
        P: TestPage "PGE Host Own None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Lines.Filter.SetFilter("No.", 'B');
        Mark('filter');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('filter', '');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostNone_PartUpd()
    var
        P: TestPage "PGE Host Own None";
    begin
        Seed();
        P.OpenEdit();
        P.Lines.Next();
        Log.Forget();
        P.Lines.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', '');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostNone_PartSet()
    var
        P: TestPage "PGE Host Own None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Lines.Name.SetValue('x');
        Mark('set');
        P.Lines.Next();
        Mark('next');
        P.Close();
        Mark('close');
        Observer.Expect('set', '');
        Observer.Expect('next', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGEmpty_View()
    var
        P: TestPage "PGE Host LP G Empty";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA GB GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGEmpty_Edit()
    var
        P: TestPage "PGE Host LP G Empty";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA GB GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGEmpty_New()
    var
        P: TestPage "PGE Host LP G Empty";
    begin
        Seed();
        P.OpenNew();
        Mark('open');
        P."No.".SetValue('H3');
        Mark('no');
        P.Name.SetValue('n');
        Mark('name');
        P.Close();
        Mark('close');
        Observer.Expect('open', '');
        Observer.Expect('no', '');
        Observer.Expect('name', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGEmpty_HostNext()
    var
        P: TestPage "PGE Host LP G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next', 'GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGEmpty_HostGoTo()
    var
        P: TestPage "PGE Host LP G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('H2');
        Mark('goto');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGEmpty_HostUpd()
    var
        P: TestPage "PGE Host LP G Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GA GB GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGEmpty_PartMove()
    var
        P: TestPage "PGE Host LP G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Lines.First();
        Mark('first');
        P.Lines.Next();
        Mark('next');
        P.Lines.Next();
        Mark('past');
        P.Lines.GoToKey('A');
        Mark('goto');
        P.Close();
        Mark('close');
        Observer.Expect('first', '');
        Observer.Expect('next', '');
        Observer.Expect('past', '');
        Observer.Expect('goto', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGEmpty_PartFilter()
    var
        P: TestPage "PGE Host LP G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Lines.Filter.SetFilter("No.", 'B');
        Mark('filter');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('filter', 'GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGEmpty_PartUpd()
    var
        P: TestPage "PGE Host LP G Empty";
    begin
        Seed();
        P.OpenEdit();
        P.Lines.Next();
        Log.Forget();
        P.Lines.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GB GB GB GB GA');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', 'GB');
        Observer.Verify();
    end;

    [Test]
    procedure ListGEmpty_PartSet()
    var
        P: TestPage "PGE Host LP G Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Lines.Name.SetValue('x');
        Mark('set');
        P.Lines.Next();
        Mark('next');
        P.Close();
        Mark('close');
        Observer.Expect('set', '');
        Observer.Expect('next', '');
        Observer.Expect('close', 'GB');
        Observer.Verify();
    end;

    [Test]
    procedure ListGEmpty_ErrOpen()
    var
        P: TestPage "PGE Host LP G Empty";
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
    procedure ListGEmpty_ErrHostNext()
    var
        P: TestPage "PGE Host LP G Empty";
    begin
        Seed();
        Log.SetMode('err', 'C');
        P.OpenView();
        Mark('open');
        asserterror P.Next();
        Observer.ObserveError('next');
        Mark('log');
        Observer.Expect('open', 'GA GB GA');
        Observer.Expect('next|text', 'Raised for C');
        Observer.Expect('next|code', 'Dialog');
        Observer.Expect('log', 'GC');
        Observer.Verify();
    end;

    [Test]
    procedure ListGEmpty_SetShown()
    var
        P: TestPage "PGE Host LP G Empty";
    begin
        Seed();
        Log.SetMode('set', '');
        P.OpenView();
        MarkText('open', P.Lines.Qty.Value());
        P.Lines.Next();
        MarkText('next', P.Lines.Qty.Value());
        P.Next();
        MarkText('host next', P.Lines.Qty.Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', '99|GA GB GA');
        Observer.Expect('next', '99|');
        Observer.Expect('host next', '99|GC');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentListEmpty_View()
    var
        P: TestPage "PGE Host Document Empty";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA GB GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentListEmpty_HostNext()
    var
        P: TestPage "PGE Host Document Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next', 'GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentListEmpty_HostUpd()
    var
        P: TestPage "PGE Host Document Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GA GB GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentListEmpty_PartMove()
    var
        P: TestPage "PGE Host Document Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Lines.First();
        Mark('first');
        P.Lines.Next();
        Mark('next');
        P.Lines.Next();
        Mark('past');
        P.Lines.GoToKey('A');
        Mark('goto');
        P.Close();
        Mark('close');
        Observer.Expect('first', '');
        Observer.Expect('next', '');
        Observer.Expect('past', '');
        Observer.Expect('goto', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentListEmpty_PartUpd()
    var
        P: TestPage "PGE Host Document Empty";
    begin
        Seed();
        P.OpenEdit();
        P.Lines.Next();
        Log.Forget();
        P.Lines.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GB GB GB GB GA');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', 'GB');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusListEmpty_View()
    var
        P: TestPage "PGE Host ListPlus Empty";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA GB GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusListEmpty_HostNext()
    var
        P: TestPage "PGE Host ListPlus Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next', 'GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusListEmpty_HostUpd()
    var
        P: TestPage "PGE Host ListPlus Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GA GB GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusListEmpty_PartMove()
    var
        P: TestPage "PGE Host ListPlus Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Lines.First();
        Mark('first');
        P.Lines.Next();
        Mark('next');
        P.Lines.Next();
        Mark('past');
        P.Lines.GoToKey('A');
        Mark('goto');
        P.Close();
        Mark('close');
        Observer.Expect('first', '');
        Observer.Expect('next', '');
        Observer.Expect('past', '');
        Observer.Expect('goto', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusListEmpty_PartUpd()
    var
        P: TestPage "PGE Host ListPlus Empty";
    begin
        Seed();
        P.OpenEdit();
        P.Lines.Next();
        Log.Forget();
        P.Lines.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GB GB GB GB GA');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', 'GB');
        Observer.Verify();
    end;

    [Test]
    procedure FactListEmpty_View()
    var
        P: TestPage "PGE Host FactList Empty";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA GB GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure FactListEmpty_HostNext()
    var
        P: TestPage "PGE Host FactList Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next', 'GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure FactListEmpty_HostUpd()
    var
        P: TestPage "PGE Host FactList Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GA GB GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure FactListEmpty_PartMove()
    var
        P: TestPage "PGE Host FactList Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Lines.First();
        Mark('first');
        P.Lines.Next();
        Mark('next');
        P.Lines.Next();
        Mark('past');
        P.Lines.GoToKey('A');
        Mark('goto');
        P.Close();
        Mark('close');
        Observer.Expect('first', '');
        Observer.Expect('next', '');
        Observer.Expect('past', '');
        Observer.Expect('goto', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure FactListEmpty_PartUpd()
    var
        P: TestPage "PGE Host FactList Empty";
    begin
        Seed();
        P.OpenEdit();
        P.Lines.Next();
        Log.Forget();
        P.Lines.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GB GB GB GB GA');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', 'GB');
        Observer.Verify();
    end;

    [Test]
    procedure HostEmpty_View()
    var
        P: TestPage "PGE Host Own Empty";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'HGH1');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostEmpty_Edit()
    var
        P: TestPage "PGE Host Own Empty";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'HGH1');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostEmpty_New()
    var
        P: TestPage "PGE Host Own Empty";
    begin
        Seed();
        P.OpenNew();
        Mark('open');
        P."No.".SetValue('H3');
        Mark('no');
        P.Name.SetValue('n');
        Mark('name');
        P.Close();
        Mark('close');
        Observer.Expect('open', '');
        Observer.Expect('no', '');
        Observer.Expect('name', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostEmpty_HostNext()
    var
        P: TestPage "PGE Host Own Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next', 'HGH2');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostEmpty_HostGoTo()
    var
        P: TestPage "PGE Host Own Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('H2');
        Mark('goto');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'HGH1 HGH2');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostEmpty_HostUpd()
    var
        P: TestPage "PGE Host Own Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'HGH1 HGH1 HGH1');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostEmpty_PartMove()
    var
        P: TestPage "PGE Host Own Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Lines.First();
        Mark('first');
        P.Lines.Next();
        Mark('next');
        P.Lines.Next();
        Mark('past');
        P.Lines.GoToKey('A');
        Mark('goto');
        P.Close();
        Mark('close');
        Observer.Expect('first', '');
        Observer.Expect('next', '');
        Observer.Expect('past', '');
        Observer.Expect('goto', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostEmpty_PartFilter()
    var
        P: TestPage "PGE Host Own Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Lines.Filter.SetFilter("No.", 'B');
        Mark('filter');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('filter', '');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostEmpty_PartUpd()
    var
        P: TestPage "PGE Host Own Empty";
    begin
        Seed();
        P.OpenEdit();
        P.Lines.Next();
        Log.Forget();
        P.Lines.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', '');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure HostEmpty_PartSet()
    var
        P: TestPage "PGE Host Own Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Lines.Name.SetValue('x');
        Mark('set');
        P.Lines.Next();
        Mark('next');
        P.Close();
        Mark('close');
        Observer.Expect('set', '');
        Observer.Expect('next', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGLog_View()
    var
        P: TestPage "PGE Host LP G Log";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'tA GA tB GB tA GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGLog_Edit()
    var
        P: TestPage "PGE Host LP G Log";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'tA GA tB GB tA GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGLog_New()
    var
        P: TestPage "PGE Host LP G Log";
    begin
        Seed();
        P.OpenNew();
        Mark('open');
        P."No.".SetValue('H3');
        Mark('no');
        P.Name.SetValue('n');
        Mark('name');
        P.Close();
        Mark('close');
        Observer.Expect('open', '');
        Observer.Expect('no', '');
        Observer.Expect('name', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGLog_HostNext()
    var
        P: TestPage "PGE Host LP G Log";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next', 'tC GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGLog_HostGoTo()
    var
        P: TestPage "PGE Host LP G Log";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('H2');
        Mark('goto');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'tC GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGLog_HostUpd()
    var
        P: TestPage "PGE Host LP G Log";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'tA GA tB GB tA GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGLog_PartMove()
    var
        P: TestPage "PGE Host LP G Log";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Lines.First();
        Mark('first');
        P.Lines.Next();
        Mark('next');
        P.Lines.Next();
        Mark('past');
        P.Lines.GoToKey('A');
        Mark('goto');
        P.Close();
        Mark('close');
        Observer.Expect('first', '');
        Observer.Expect('next', '');
        Observer.Expect('past', '');
        Observer.Expect('goto', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGLog_PartFilter()
    var
        P: TestPage "PGE Host LP G Log";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Lines.Filter.SetFilter("No.", 'B');
        Mark('filter');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('filter', 'tB GB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListGLog_PartUpd()
    var
        P: TestPage "PGE Host LP G Log";
    begin
        Seed();
        P.OpenEdit();
        P.Lines.Next();
        Log.Forget();
        P.Lines.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'tB GB tB GB tB GB tB GB tA GA');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', 'tB GB');
        Observer.Verify();
    end;

    [Test]
    procedure ListGLog_PartSet()
    var
        P: TestPage "PGE Host LP G Log";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Lines.Name.SetValue('x');
        Mark('set');
        P.Lines.Next();
        Mark('next');
        P.Close();
        Mark('close');
        Observer.Expect('set', '');
        Observer.Expect('next', '');
        Observer.Expect('close', 'tB GB');
        Observer.Verify();
    end;

    [Test]
    procedure CardGNone_View()
    var
        P: TestPage "PGE Host CP G None";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardGNone_Edit()
    var
        P: TestPage "PGE Host CP G None";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardGNone_New()
    var
        P: TestPage "PGE Host CP G None";
    begin
        Seed();
        P.OpenNew();
        Mark('open');
        P."No.".SetValue('H3');
        Mark('no');
        P.Name.SetValue('n');
        Mark('name');
        P.Close();
        Mark('close');
        Observer.Expect('open', '');
        Observer.Expect('no', '');
        Observer.Expect('name', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardGNone_HostNext()
    var
        P: TestPage "PGE Host CP G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next', 'GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardGNone_HostGoTo()
    var
        P: TestPage "PGE Host CP G None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('H2');
        Mark('goto');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardGNone_HostUpd()
    var
        P: TestPage "PGE Host CP G None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure FactCardNone_View()
    var
        P: TestPage "PGE Host FactCard None";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure FactCardNone_Edit()
    var
        P: TestPage "PGE Host FactCard None";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure FactCardNone_New()
    var
        P: TestPage "PGE Host FactCard None";
    begin
        Seed();
        P.OpenNew();
        Mark('open');
        P."No.".SetValue('H3');
        Mark('no');
        P.Name.SetValue('n');
        Mark('name');
        P.Close();
        Mark('close');
        Observer.Expect('open', '');
        Observer.Expect('no', '');
        Observer.Expect('name', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure FactCardNone_HostNext()
    var
        P: TestPage "PGE Host FactCard None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next', 'GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure FactCardNone_HostGoTo()
    var
        P: TestPage "PGE Host FactCard None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('H2');
        Mark('goto');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure FactCardNone_HostUpd()
    var
        P: TestPage "PGE Host FactCard None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardGEmpty_View()
    var
        P: TestPage "PGE Host CP G Empty";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardGEmpty_Edit()
    var
        P: TestPage "PGE Host CP G Empty";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardGEmpty_New()
    var
        P: TestPage "PGE Host CP G Empty";
    begin
        Seed();
        P.OpenNew();
        Mark('open');
        P."No.".SetValue('H3');
        Mark('no');
        P.Name.SetValue('n');
        Mark('name');
        P.Close();
        Mark('close');
        Observer.Expect('open', '');
        Observer.Expect('no', '');
        Observer.Expect('name', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardGEmpty_HostNext()
    var
        P: TestPage "PGE Host CP G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next', 'GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardGEmpty_HostGoTo()
    var
        P: TestPage "PGE Host CP G Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('H2');
        Mark('goto');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardGEmpty_HostUpd()
    var
        P: TestPage "PGE Host CP G Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure FactCardEmpty_View()
    var
        P: TestPage "PGE Host FactCard Empty";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure FactCardEmpty_Edit()
    var
        P: TestPage "PGE Host FactCard Empty";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure FactCardEmpty_New()
    var
        P: TestPage "PGE Host FactCard Empty";
    begin
        Seed();
        P.OpenNew();
        Mark('open');
        P."No.".SetValue('H3');
        Mark('no');
        P.Name.SetValue('n');
        Mark('name');
        P.Close();
        Mark('close');
        Observer.Expect('open', '');
        Observer.Expect('no', '');
        Observer.Expect('name', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure FactCardEmpty_HostNext()
    var
        P: TestPage "PGE Host FactCard Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next', 'GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure FactCardEmpty_HostGoTo()
    var
        P: TestPage "PGE Host FactCard Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('H2');
        Mark('goto');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'GC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure FactCardEmpty_HostUpd()
    var
        P: TestPage "PGE Host FactCard Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'GA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListCNone_View()
    var
        P: TestPage "PGE Host LP C None";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListCNone_Edit()
    var
        P: TestPage "PGE Host LP C None";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListCNone_New()
    var
        P: TestPage "PGE Host LP C None";
    begin
        Seed();
        P.OpenNew();
        Mark('open');
        P."No.".SetValue('H3');
        Mark('no');
        P.Name.SetValue('n');
        Mark('name');
        P.Close();
        Mark('close');
        Observer.Expect('open', 'C C C');
        Observer.Expect('no', 'C C C');
        Observer.Expect('name', 'C C C');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListCNone_HostNext()
    var
        P: TestPage "PGE Host LP C None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next', 'CC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListCNone_HostGoTo()
    var
        P: TestPage "PGE Host LP C None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('H2');
        Mark('goto');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'CC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListCNone_HostUpd()
    var
        P: TestPage "PGE Host LP C None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListCNone_PartMove()
    var
        P: TestPage "PGE Host LP C None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Lines.First();
        Mark('first');
        P.Lines.Next();
        Mark('next');
        P.Lines.Next();
        Mark('past');
        P.Lines.GoToKey('A');
        Mark('goto');
        P.Close();
        Mark('close');
        Observer.Expect('first', '');
        Observer.Expect('next', 'CB');
        Observer.Expect('past', '');
        Observer.Expect('goto', 'CA');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListCNone_PartFilter()
    var
        P: TestPage "PGE Host LP C None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Lines.Filter.SetFilter("No.", 'B');
        Mark('filter');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('filter', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListCNone_PartUpd()
    var
        P: TestPage "PGE Host LP C None";
    begin
        Seed();
        P.OpenEdit();
        P.Lines.Next();
        Log.Forget();
        P.Lines.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListCNone_PartSet()
    var
        P: TestPage "PGE Host LP C None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Lines.Name.SetValue('x');
        Mark('set');
        P.Lines.Next();
        Mark('next');
        P.Close();
        Mark('close');
        Observer.Expect('set', '');
        Observer.Expect('next', 'CB');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListCNone_ErrOpen()
    var
        P: TestPage "PGE Host LP C None";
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
    procedure ListCNone_ErrHostNext()
    var
        P: TestPage "PGE Host LP C None";
    begin
        Seed();
        Log.SetMode('err', 'C');
        P.OpenView();
        Mark('open');
        asserterror P.Next();
        Observer.ObserveError('next');
        Mark('log');
        Observer.Expect('open', 'CA');
        Observer.Expect('next|text', 'Raised for C');
        Observer.Expect('next|code', 'Dialog:TargetInvocation');
        Observer.Expect('log', 'CC');
        Observer.Verify();
    end;

    [Test]
    procedure ListCEmpty_View()
    var
        P: TestPage "PGE Host LP C Empty";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListCEmpty_Edit()
    var
        P: TestPage "PGE Host LP C Empty";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListCEmpty_New()
    var
        P: TestPage "PGE Host LP C Empty";
    begin
        Seed();
        P.OpenNew();
        Mark('open');
        P."No.".SetValue('H3');
        Mark('no');
        P.Name.SetValue('n');
        Mark('name');
        P.Close();
        Mark('close');
        Observer.Expect('open', 'C C C');
        Observer.Expect('no', 'C C C');
        Observer.Expect('name', 'C C C');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListCEmpty_HostNext()
    var
        P: TestPage "PGE Host LP C Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next', 'CC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListCEmpty_HostGoTo()
    var
        P: TestPage "PGE Host LP C Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('H2');
        Mark('goto');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'CC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListCEmpty_HostUpd()
    var
        P: TestPage "PGE Host LP C Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListCEmpty_PartMove()
    var
        P: TestPage "PGE Host LP C Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Lines.First();
        Mark('first');
        P.Lines.Next();
        Mark('next');
        P.Lines.Next();
        Mark('past');
        P.Lines.GoToKey('A');
        Mark('goto');
        P.Close();
        Mark('close');
        Observer.Expect('first', '');
        Observer.Expect('next', 'CB');
        Observer.Expect('past', '');
        Observer.Expect('goto', 'CA');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListCEmpty_PartFilter()
    var
        P: TestPage "PGE Host LP C Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Lines.Filter.SetFilter("No.", 'B');
        Mark('filter');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('filter', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListCEmpty_PartUpd()
    var
        P: TestPage "PGE Host LP C Empty";
    begin
        Seed();
        P.OpenEdit();
        P.Lines.Next();
        Log.Forget();
        P.Lines.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'CB');
        Observer.Expect('at', 'B|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListCEmpty_PartSet()
    var
        P: TestPage "PGE Host LP C Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Lines.Name.SetValue('x');
        Mark('set');
        P.Lines.Next();
        Mark('next');
        P.Close();
        Mark('close');
        Observer.Expect('set', '');
        Observer.Expect('next', 'CB');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ListCEmpty_ErrOpen()
    var
        P: TestPage "PGE Host LP C Empty";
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
    procedure ListCEmpty_ErrHostNext()
    var
        P: TestPage "PGE Host LP C Empty";
    begin
        Seed();
        Log.SetMode('err', 'C');
        P.OpenView();
        Mark('open');
        asserterror P.Next();
        Observer.ObserveError('next');
        Mark('log');
        Observer.Expect('open', 'CA');
        Observer.Expect('next|text', 'Raised for C');
        Observer.Expect('next|code', 'Dialog:TargetInvocation');
        Observer.Expect('log', 'CC');
        Observer.Verify();
    end;

    [Test]
    procedure CardCNone_View()
    var
        P: TestPage "PGE Host CP C None";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardCNone_Edit()
    var
        P: TestPage "PGE Host CP C None";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardCNone_New()
    var
        P: TestPage "PGE Host CP C None";
    begin
        Seed();
        P.OpenNew();
        Mark('open');
        P."No.".SetValue('H3');
        Mark('no');
        P.Name.SetValue('n');
        Mark('name');
        P.Close();
        Mark('close');
        Observer.Expect('open', 'C C');
        Observer.Expect('no', 'C C');
        Observer.Expect('name', 'C C');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardCNone_HostNext()
    var
        P: TestPage "PGE Host CP C None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next', 'CC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardCNone_HostGoTo()
    var
        P: TestPage "PGE Host CP C None";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('H2');
        Mark('goto');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'CC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardCNone_HostUpd()
    var
        P: TestPage "PGE Host CP C None";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardCEmpty_View()
    var
        P: TestPage "PGE Host CP C Empty";
    begin
        Seed();
        P.OpenView();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardCEmpty_Edit()
    var
        P: TestPage "PGE Host CP C Empty";
    begin
        Seed();
        P.OpenEdit();
        Mark('open');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('open', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardCEmpty_New()
    var
        P: TestPage "PGE Host CP C Empty";
    begin
        Seed();
        P.OpenNew();
        Mark('open');
        P."No.".SetValue('H3');
        Mark('no');
        P.Name.SetValue('n');
        Mark('name');
        P.Close();
        Mark('close');
        Observer.Expect('open', 'C C');
        Observer.Expect('no', 'C C');
        Observer.Expect('name', 'C C');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardCEmpty_HostNext()
    var
        P: TestPage "PGE Host CP C Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.Next();
        Mark('next');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('next', 'CC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardCEmpty_HostGoTo()
    var
        P: TestPage "PGE Host CP C Empty";
    begin
        Seed();
        P.OpenView();
        Log.Forget();
        P.GoToKey('H2');
        Mark('goto');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('goto', 'CC');
        Observer.Expect('at', 'C|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardCEmpty_HostUpd()
    var
        P: TestPage "PGE Host CP C Empty";
    begin
        Seed();
        P.OpenEdit();
        Log.Forget();
        P.Upd.Invoke();
        Mark('upd');
        MarkText('at', P.Lines."No.".Value());
        P.Close();
        Mark('close');
        Observer.Expect('upd', 'CA');
        Observer.Expect('at', 'A|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    local procedure Seed()
    var
        Host: Record "PGE Host";
    begin
        Observer.Discard();
        Row.DeleteAll();
        AddRow('A', 'H1', 1);
        AddRow('B', 'H1', 2);
        AddRow('C', 'H2', 3);
        Host.DeleteAll();
        Host."No." := 'H1';
        Host.Insert();
        Host."No." := 'H2';
        Host.Insert();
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
