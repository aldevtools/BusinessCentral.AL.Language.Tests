// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 75065 and 75066 and log codeunit 75415 (CloseReadsCellFixtures.al), the pages of CloseReadsCellObjects.al
// local object: the tables and the log codeunit are in CloseReadsCellFixtures.al and only the CloseReadsCell tests use them.
// local object: the trigger declarations of the pages are what the tests check.
// Probe: a Worksheet: First, Last, Previous, New and the new line, then close.
// Facts asserted:
//   A test logs the page triggers in the order BC runs them: a letter for the trigger and the page, then the key of Rec.
//   The log taken after Close() or after the closing action holds what the close ran.
//   A close on the new line reads no row (Q X). After First from the new line the close reads the first row (GA QA XA).
//   With InsertAllowed = false, the close after Next past the last row reads that row (GC QC XC).
// Observed on BC 28.5 with a standalone app of these cells.
// BC versions: 27 to 29 (CI matrix)

codeunit 75425 "CRN Sheet Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Record "CRN Row";
        Host: Record "CRN Host";
        Observer: Codeunit "Probe Observer"; // global: a `_More` test reads the rest of a cut observation from it
        Log: Codeunit "CRN Log";
        i: Integer;

    [Test]
    procedure Sheet_View_NextPastEnd()
    var
        P: TestPage "CRN Sheet G";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', '');
        Observer.Expect('close', 'Q X');
        Observer.Verify();
    end;

    [Test]
    procedure Sheet_View_NextPastEnd_First()
    var
        P: TestPage "CRN Sheet G";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('first', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'A');
        Observer.Expect('close', 'GA QA XA');
        Observer.Verify();
    end;

    [Test]
    procedure SheetNew_View_NextPastEnd()
    var
        P: TestPage "CRN Sheet New";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', 'W');
        Observer.Expect('at', '');
        Observer.Expect('close', 'Q X');
        Observer.Verify();
    end;

    [Test]
    procedure SheetNew_View_NextPastEnd_First()
    var
        P: TestPage "CRN Sheet New";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('first', 'Yes');
        Observer.Expect('calls', 'W');
        Observer.Expect('at', 'A');
        Observer.Expect('close', 'GA QA XA');
        Observer.Verify();
    end;

    [Test]
    procedure SheetNoIns_View_NextPastEnd()
    var
        P: TestPage "CRN Sheet NoIns";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'No');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'C');
        Observer.Expect('close', 'GC QC XC');
        Observer.Verify();
    end;

    [Test]
    procedure SheetNoIns_View_NextPastEnd_First()
    var
        P: TestPage "CRN Sheet NoIns";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'No');
        Observer.Expect('first', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'A');
        Observer.Expect('close', 'QA XA');
        Observer.Verify();
    end;

    [Test]
    procedure Sheet_View_NextToLast()
    var
        P: TestPage "CRN Sheet G";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'C');
        Observer.Expect('close', 'GC QC XC');
        Observer.Verify();
    end;

    [Test]
    procedure Sheet_View_NextPastEnd_Previous()
    var
        P: TestPage "CRN Sheet G";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('previous', Format(P.Previous()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'C');
        Observer.Expect('close', 'GC QC XC');
        Observer.Verify();
    end;

    [Test]
    procedure Sheet_View_NextPrevious()
    var
        P: TestPage "CRN Sheet G";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('previous', Format(P.Previous()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'A');
        Observer.Expect('close', 'QA XA');
        Observer.Verify();
    end;

    [Test]
    procedure Sheet_View_First()
    var
        P: TestPage "CRN Sheet G";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('first', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'A');
        Observer.Expect('close', 'QA XA');
        Observer.Verify();
    end;

    [Test]
    procedure Sheet_View_Last()
    var
        P: TestPage "CRN Sheet G";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('last', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'C');
        Observer.Expect('close', 'GC QC XC');
        Observer.Verify();
    end;

    [Test]
    procedure Sheet_View_Last_First()
    var
        P: TestPage "CRN Sheet G";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('last', 'Yes');
        Observer.Expect('first', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'A');
        Observer.Expect('close', 'GA QA XA');
        Observer.Verify();
    end;

    [Test]
    procedure Sheet_Edit_NextPastEnd()
    var
        P: TestPage "CRN Sheet G";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', '');
        Observer.Expect('close', 'Q X');
        Observer.Verify();
    end;

    [Test]
    procedure Sheet_Edit_NextPastEnd_First()
    var
        P: TestPage "CRN Sheet G";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('first', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'A');
        Observer.Expect('close', 'GA QA XA');
        Observer.Verify();
    end;

    [Test]
    procedure List_Edit_NextPastEnd()
    var
        P: TestPage "CRN List G";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', '');
        Observer.Expect('close', 'Q X');
        Observer.Verify();
    end;

    [Test]
    procedure List_Edit_NextPastEnd_First()
    var
        P: TestPage "CRN List G";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('first', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'A');
        Observer.Expect('close', 'GA QA XA');
        Observer.Verify();
    end;

    [Test]
    procedure List_Edit_Last_First()
    var
        P: TestPage "CRN List G";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('last', 'Yes');
        Observer.Expect('first', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'A');
        Observer.Expect('close', 'GA QA XA');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Observer.Discard();
        Row.DeleteAll();
        Host.DeleteAll();
        AddRow('A', 'H1');
        AddRow('B', 'H1');
        AddRow('C', 'H1');
        AddHost('H1');
        AddHost('H2');
        Log.Take();
    end;

    local procedure AddRow(No: Code[10]; HostNo: Code[10])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := 'n' + No;
        Row."Host No." := HostNo;
        Row.Insert();
    end;

    local procedure AddHost(No: Code[10])
    begin
        Host.Init();
        Host."No." := No;
        Host.Insert();
    end;
}
