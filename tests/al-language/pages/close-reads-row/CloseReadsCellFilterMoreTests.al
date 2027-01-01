// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 75065 and log codeunit 75415 (CloseReadsCellFixtures.al), the pages of CloseReadsCellFilterObjects.al
// local object: the pages are in CloseReadsCellFilterObjects.al and only these tests use them.
// Probe: a Worksheet over two rows, a test filter that empties or keeps the view, then First, Next, Previous and Close.
// Facts asserted:
//   A test logs the page triggers in the order BC runs them: a letter for the trigger, then the key of Rec.
//   After a filter that empties a view opened with OpenView, the page stands on the new line: OnNewRecord and
//   OnAfterGetCurrRecord run twice each. Next past the last row reaches the new line.
//   The controls InsertAllowed = false and Editable = false have no new line.
// Observed on BC 28.5 with a standalone app of these cells.
// BC versions: 27 to 29 (CI matrix)

codeunit 75429 "CRN Filter Other Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Record "CRN Row";
        Observer: Codeunit "Probe Observer"; // global: a `_More` test reads the rest of a cut observation from it
        Log: Codeunit "CRN Log";

    [Test]
    procedure Filter_D_View_N_Next()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        Observer.Observe('next1', Format(P.Next()));
        Observer.Observe('log1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        Observer.Observe('next2', Format(P.Next()));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('next3', Format(P.Next()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('next1', 'Yes');
        Observer.Expect('log1', 'GB GB CB');
        Observer.Expect('at1', 'B');
        Observer.Expect('next2', 'Yes');
        Observer.Expect('log2', 'N C');
        Observer.Expect('at2', '');
        Observer.Expect('next3', 'No');
        Observer.Expect('log3', '');
        Observer.Expect('at3', '');
        Observer.Expect('close', 'Q X');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_N_First()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        Observer.Observe('first1', Format(P.First()));
        Observer.Observe('log1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        Observer.Observe('next2', Format(P.Next()));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('next3', Format(P.Next()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('first1', 'Yes');
        Observer.Expect('log1', '');
        Observer.Expect('at1', 'A');
        Observer.Expect('next2', 'Yes');
        Observer.Expect('log2', 'GB GB CB');
        Observer.Expect('at2', 'B');
        Observer.Expect('next3', 'Yes');
        Observer.Expect('log3', 'N C');
        Observer.Expect('at3', '');
        Observer.Expect('close', 'Q X');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_N_Prev()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        Observer.Observe('previous1', Format(P.Previous()));
        Observer.Observe('log1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        Observer.Observe('next2', Format(P.Next()));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('previous1', 'No');
        Observer.Expect('log1', '');
        Observer.Expect('at1', 'A');
        Observer.Expect('next2', 'Yes');
        Observer.Expect('log2', 'GB GB CB');
        Observer.Expect('at2', 'B');
        Observer.Expect('close', 'QB XB');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_N_Close()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('close', 'QA XA');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_Emp_Next()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'Z');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        Observer.Observe('next2', Format(P.Next()));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('next3', Format(P.Next()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        Observer.Observe('next4', Format(P.Next()));
        Observer.Observe('log4', Log.Take());
        Observer.Observe('at4', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'N CZ N CZ');
        Observer.Expect('at1', 'Z');
        Observer.Expect('next2', 'No');
        Observer.Expect('log2', '');
        Observer.Expect('at2', 'Z');
        Observer.Expect('next3', 'No');
        Observer.Expect('log3', '');
        Observer.Expect('at3', 'Z');
        Observer.Expect('next4', 'No');
        Observer.Expect('log4', '');
        Observer.Expect('at4', 'Z');
        Observer.Expect('close', 'QZ XZ');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_Emp_First()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'Z');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        Observer.Observe('first2', Format(P.First()));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('next3', Format(P.Next()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        Observer.Observe('next4', Format(P.Next()));
        Observer.Observe('log4', Log.Take());
        Observer.Observe('at4', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'N CZ N CZ');
        Observer.Expect('at1', 'Z');
        Observer.Expect('first2', 'No');
        Observer.Expect('log2', '');
        Observer.Expect('at2', 'Z');
        Observer.Expect('next3', 'No');
        Observer.Expect('log3', '');
        Observer.Expect('at3', 'Z');
        Observer.Expect('next4', 'No');
        Observer.Expect('log4', '');
        Observer.Expect('at4', 'Z');
        Observer.Expect('close', 'QZ XZ');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_Emp_Prev()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'Z');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        Observer.Observe('previous2', Format(P.Previous()));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('next3', Format(P.Next()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'N CZ N CZ');
        Observer.Expect('at1', 'Z');
        Observer.Expect('previous2', 'No');
        Observer.Expect('log2', '');
        Observer.Expect('at2', 'Z');
        Observer.Expect('next3', 'No');
        Observer.Expect('log3', '');
        Observer.Expect('at3', 'Z');
        Observer.Expect('close', 'QZ XZ');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_Emp_Close()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'Z');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'N CZ N CZ');
        Observer.Expect('at1', 'Z');
        Observer.Expect('close', 'QZ XZ');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_EmpOff_Next()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'Z');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        P.Filter.SetFilter("No.", '');
        Observer.Observe('set2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('next3', Format(P.Next()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        Observer.Observe('next4', Format(P.Next()));
        Observer.Observe('log4', Log.Take());
        Observer.Observe('at4', P."No.".Value());
        Observer.Observe('next5', Format(P.Next()));
        Observer.Observe('log5', Log.Take());
        Observer.Observe('at5', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'N CZ N CZ');
        Observer.Expect('at1', 'Z');
        Observer.Expect('set2', 'GA GB GA GA CA');
        Observer.Expect('at2', 'A');
        Observer.Expect('next3', 'Yes');
        Observer.Expect('log3', 'GB GB CB');
        Observer.Expect('at3', 'B');
        Observer.Expect('next4', 'Yes');
        Observer.Expect('log4', 'N C');
        Observer.Expect('at4', '');
        Observer.Expect('next5', 'No');
        Observer.Expect('log5', '');
        Observer.Expect('at5', '');
        Observer.Expect('close', 'Q X');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_EmpOff_First()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'Z');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        P.Filter.SetFilter("No.", '');
        Observer.Observe('set2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('first3', Format(P.First()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        Observer.Observe('next4', Format(P.Next()));
        Observer.Observe('log4', Log.Take());
        Observer.Observe('at4', P."No.".Value());
        Observer.Observe('next5', Format(P.Next()));
        Observer.Observe('log5', Log.Take());
        Observer.Observe('at5', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'N CZ N CZ');
        Observer.Expect('at1', 'Z');
        Observer.Expect('set2', 'GA GB GA GA CA');
        Observer.Expect('at2', 'A');
        Observer.Expect('first3', 'Yes');
        Observer.Expect('log3', '');
        Observer.Expect('at3', 'A');
        Observer.Expect('next4', 'Yes');
        Observer.Expect('log4', 'GB GB CB');
        Observer.Expect('at4', 'B');
        Observer.Expect('next5', 'Yes');
        Observer.Expect('log5', 'N C');
        Observer.Expect('at5', '');
        Observer.Expect('close', 'Q X');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_EmpOff_Prev()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'Z');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        P.Filter.SetFilter("No.", '');
        Observer.Observe('set2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('previous3', Format(P.Previous()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        Observer.Observe('next4', Format(P.Next()));
        Observer.Observe('log4', Log.Take());
        Observer.Observe('at4', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'N CZ N CZ');
        Observer.Expect('at1', 'Z');
        Observer.Expect('set2', 'GA GB GA GA CA');
        Observer.Expect('at2', 'A');
        Observer.Expect('previous3', 'No');
        Observer.Expect('log3', '');
        Observer.Expect('at3', 'A');
        Observer.Expect('next4', 'Yes');
        Observer.Expect('log4', 'GB GB CB');
        Observer.Expect('at4', 'B');
        Observer.Expect('close', 'QB XB');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_EmpOff_Close()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'Z');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        P.Filter.SetFilter("No.", '');
        Observer.Observe('set2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'N CZ N CZ');
        Observer.Expect('at1', 'Z');
        Observer.Expect('set2', 'GA GB GA GA CA');
        Observer.Expect('at2', 'A');
        Observer.Expect('close', 'QA XA');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_Rows_Next()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'B');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        Observer.Observe('next2', Format(P.Next()));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('next3', Format(P.Next()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        Observer.Observe('next4', Format(P.Next()));
        Observer.Observe('log4', Log.Take());
        Observer.Observe('at4', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'GB GB CB');
        Observer.Expect('at1', 'B');
        Observer.Expect('next2', 'Yes');
        Observer.Expect('log2', 'N CB');
        Observer.Expect('at2', 'B');
        Observer.Expect('next3', 'No');
        Observer.Expect('log3', '');
        Observer.Expect('at3', 'B');
        Observer.Expect('next4', 'No');
        Observer.Expect('log4', '');
        Observer.Expect('at4', 'B');
        Observer.Expect('close', 'QB XB');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_Rows_First()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'B');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        Observer.Observe('first2', Format(P.First()));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('next3', Format(P.Next()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        Observer.Observe('next4', Format(P.Next()));
        Observer.Observe('log4', Log.Take());
        Observer.Observe('at4', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'GB GB CB');
        Observer.Expect('at1', 'B');
        Observer.Expect('first2', 'Yes');
        Observer.Expect('log2', '');
        Observer.Expect('at2', 'B');
        Observer.Expect('next3', 'Yes');
        Observer.Expect('log3', 'N CB');
        Observer.Expect('at3', 'B');
        Observer.Expect('next4', 'No');
        Observer.Expect('log4', '');
        Observer.Expect('at4', 'B');
        Observer.Expect('close', 'QB XB');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_Rows_Prev()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'B');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        Observer.Observe('previous2', Format(P.Previous()));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('next3', Format(P.Next()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'GB GB CB');
        Observer.Expect('at1', 'B');
        Observer.Expect('previous2', 'No');
        Observer.Expect('log2', '');
        Observer.Expect('at2', 'B');
        Observer.Expect('next3', 'Yes');
        Observer.Expect('log3', 'N CB');
        Observer.Expect('at3', 'B');
        Observer.Expect('close', 'QB XB');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_Rows_Close()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'B');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'GB GB CB');
        Observer.Expect('at1', 'B');
        Observer.Expect('close', 'QB XB');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_RowsOff_Next()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'B');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        P.Filter.SetFilter("No.", '');
        Observer.Observe('set2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('next3', Format(P.Next()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        Observer.Observe('next4', Format(P.Next()));
        Observer.Observe('log4', Log.Take());
        Observer.Observe('at4', P."No.".Value());
        Observer.Observe('next5', Format(P.Next()));
        Observer.Observe('log5', Log.Take());
        Observer.Observe('at5', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'GB GB CB');
        Observer.Expect('at1', 'B');
        Observer.Expect('set2', 'GA GB GA GA CA');
        Observer.Expect('at2', 'A');
        Observer.Expect('next3', 'Yes');
        Observer.Expect('log3', 'GB GB CB');
        Observer.Expect('at3', 'B');
        Observer.Expect('next4', 'Yes');
        Observer.Expect('log4', 'N C');
        Observer.Expect('at4', '');
        Observer.Expect('next5', 'No');
        Observer.Expect('log5', '');
        Observer.Expect('at5', '');
        Observer.Expect('close', 'Q X');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_RowsOff_First()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'B');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        P.Filter.SetFilter("No.", '');
        Observer.Observe('set2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('first3', Format(P.First()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        Observer.Observe('next4', Format(P.Next()));
        Observer.Observe('log4', Log.Take());
        Observer.Observe('at4', P."No.".Value());
        Observer.Observe('next5', Format(P.Next()));
        Observer.Observe('log5', Log.Take());
        Observer.Observe('at5', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'GB GB CB');
        Observer.Expect('at1', 'B');
        Observer.Expect('set2', 'GA GB GA GA CA');
        Observer.Expect('at2', 'A');
        Observer.Expect('first3', 'Yes');
        Observer.Expect('log3', '');
        Observer.Expect('at3', 'A');
        Observer.Expect('next4', 'Yes');
        Observer.Expect('log4', 'GB GB CB');
        Observer.Expect('at4', 'B');
        Observer.Expect('next5', 'Yes');
        Observer.Expect('log5', 'N C');
        Observer.Expect('at5', '');
        Observer.Expect('close', 'Q X');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_RowsOff_Prev()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'B');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        P.Filter.SetFilter("No.", '');
        Observer.Observe('set2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('previous3', Format(P.Previous()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        Observer.Observe('next4', Format(P.Next()));
        Observer.Observe('log4', Log.Take());
        Observer.Observe('at4', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'GB GB CB');
        Observer.Expect('at1', 'B');
        Observer.Expect('set2', 'GA GB GA GA CA');
        Observer.Expect('at2', 'A');
        Observer.Expect('previous3', 'No');
        Observer.Expect('log3', '');
        Observer.Expect('at3', 'A');
        Observer.Expect('next4', 'Yes');
        Observer.Expect('log4', 'GB GB CB');
        Observer.Expect('at4', 'B');
        Observer.Expect('close', 'QB XB');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_RowsOff_Close()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'B');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        P.Filter.SetFilter("No.", '');
        Observer.Observe('set2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'GB GB CB');
        Observer.Expect('at1', 'B');
        Observer.Expect('set2', 'GA GB GA GA CA');
        Observer.Expect('at2', 'A');
        Observer.Expect('close', 'QA XA');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_EmpRows_Next()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'Z');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        P.Filter.SetFilter("No.", 'A');
        Observer.Observe('set2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('next3', Format(P.Next()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        Observer.Observe('next4', Format(P.Next()));
        Observer.Observe('log4', Log.Take());
        Observer.Observe('at4', P."No.".Value());
        Observer.Observe('next5', Format(P.Next()));
        Observer.Observe('log5', Log.Take());
        Observer.Observe('at5', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'N CZ N CZ');
        Observer.Expect('at1', 'Z');
        Observer.Expect('set2', 'GA GA CA');
        Observer.Expect('at2', 'A');
        Observer.Expect('next3', 'Yes');
        Observer.Expect('log3', 'N CA');
        Observer.Expect('at3', 'A');
        Observer.Expect('next4', 'No');
        Observer.Expect('log4', '');
        Observer.Expect('at4', 'A');
        Observer.Expect('next5', 'No');
        Observer.Expect('log5', '');
        Observer.Expect('at5', 'A');
        Observer.Expect('close', 'QA XA');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_EmpRows_First()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'Z');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        P.Filter.SetFilter("No.", 'A');
        Observer.Observe('set2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('first3', Format(P.First()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        Observer.Observe('next4', Format(P.Next()));
        Observer.Observe('log4', Log.Take());
        Observer.Observe('at4', P."No.".Value());
        Observer.Observe('next5', Format(P.Next()));
        Observer.Observe('log5', Log.Take());
        Observer.Observe('at5', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'N CZ N CZ');
        Observer.Expect('at1', 'Z');
        Observer.Expect('set2', 'GA GA CA');
        Observer.Expect('at2', 'A');
        Observer.Expect('first3', 'Yes');
        Observer.Expect('log3', '');
        Observer.Expect('at3', 'A');
        Observer.Expect('next4', 'Yes');
        Observer.Expect('log4', 'N CA');
        Observer.Expect('at4', 'A');
        Observer.Expect('next5', 'No');
        Observer.Expect('log5', '');
        Observer.Expect('at5', 'A');
        Observer.Expect('close', 'QA XA');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_EmpRows_Prev()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'Z');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        P.Filter.SetFilter("No.", 'A');
        Observer.Observe('set2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('previous3', Format(P.Previous()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        Observer.Observe('next4', Format(P.Next()));
        Observer.Observe('log4', Log.Take());
        Observer.Observe('at4', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'N CZ N CZ');
        Observer.Expect('at1', 'Z');
        Observer.Expect('set2', 'GA GA CA');
        Observer.Expect('at2', 'A');
        Observer.Expect('previous3', 'No');
        Observer.Expect('log3', '');
        Observer.Expect('at3', 'A');
        Observer.Expect('next4', 'Yes');
        Observer.Expect('log4', 'N CA');
        Observer.Expect('at4', 'A');
        Observer.Expect('close', 'QA XA');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_EmpRows_Close()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'Z');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        P.Filter.SetFilter("No.", 'A');
        Observer.Observe('set2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'N CZ N CZ');
        Observer.Expect('at1', 'Z');
        Observer.Expect('set2', 'GA GA CA');
        Observer.Expect('at2', 'A');
        Observer.Expect('close', 'QA XA');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_EmpEmp_Next()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'Z');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        P.Filter.SetFilter("No.", 'Y');
        Observer.Observe('set2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('next3', Format(P.Next()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        Observer.Observe('next4', Format(P.Next()));
        Observer.Observe('log4', Log.Take());
        Observer.Observe('at4', P."No.".Value());
        Observer.Observe('next5', Format(P.Next()));
        Observer.Observe('log5', Log.Take());
        Observer.Observe('at5', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'N CZ N CZ');
        Observer.Expect('at1', 'Z');
        Observer.Expect('set2', 'N CY N CY');
        Observer.Expect('at2', 'Y');
        Observer.Expect('next3', 'No');
        Observer.Expect('log3', '');
        Observer.Expect('at3', 'Y');
        Observer.Expect('next4', 'No');
        Observer.Expect('log4', '');
        Observer.Expect('at4', 'Y');
        Observer.Expect('next5', 'No');
        Observer.Expect('log5', '');
        Observer.Expect('at5', 'Y');
        Observer.Expect('close', 'QY XY');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_EmpEmp_First()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'Z');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        P.Filter.SetFilter("No.", 'Y');
        Observer.Observe('set2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('first3', Format(P.First()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        Observer.Observe('next4', Format(P.Next()));
        Observer.Observe('log4', Log.Take());
        Observer.Observe('at4', P."No.".Value());
        Observer.Observe('next5', Format(P.Next()));
        Observer.Observe('log5', Log.Take());
        Observer.Observe('at5', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'N CZ N CZ');
        Observer.Expect('at1', 'Z');
        Observer.Expect('set2', 'N CY N CY');
        Observer.Expect('at2', 'Y');
        Observer.Expect('first3', 'No');
        Observer.Expect('log3', '');
        Observer.Expect('at3', 'Y');
        Observer.Expect('next4', 'No');
        Observer.Expect('log4', '');
        Observer.Expect('at4', 'Y');
        Observer.Expect('next5', 'No');
        Observer.Expect('log5', '');
        Observer.Expect('at5', 'Y');
        Observer.Expect('close', 'QY XY');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_EmpEmp_Prev()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'Z');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        P.Filter.SetFilter("No.", 'Y');
        Observer.Observe('set2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('previous3', Format(P.Previous()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        Observer.Observe('next4', Format(P.Next()));
        Observer.Observe('log4', Log.Take());
        Observer.Observe('at4', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'N CZ N CZ');
        Observer.Expect('at1', 'Z');
        Observer.Expect('set2', 'N CY N CY');
        Observer.Expect('at2', 'Y');
        Observer.Expect('previous3', 'No');
        Observer.Expect('log3', '');
        Observer.Expect('at3', 'Y');
        Observer.Expect('next4', 'No');
        Observer.Expect('log4', '');
        Observer.Expect('at4', 'Y');
        Observer.Expect('close', 'QY XY');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_D_View_EmpEmp_Close()
    var
        P: TestPage "CRN FSheet Delayed";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'Z');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        P.Filter.SetFilter("No.", 'Y');
        Observer.Observe('set2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'N CZ N CZ');
        Observer.Expect('at1', 'Z');
        Observer.Expect('set2', 'N CY N CY');
        Observer.Expect('at2', 'Y');
        Observer.Expect('close', 'QY XY');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_I_View_N_Next()
    var
        P: TestPage "CRN FSheet NoIns";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        Observer.Observe('next1', Format(P.Next()));
        Observer.Observe('log1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        Observer.Observe('next2', Format(P.Next()));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('next3', Format(P.Next()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('next1', 'Yes');
        Observer.Expect('log1', 'GB GB CB');
        Observer.Expect('at1', 'B');
        Observer.Expect('next2', 'No');
        Observer.Expect('log2', '');
        Observer.Expect('at2', 'B');
        Observer.Expect('next3', 'No');
        Observer.Expect('log3', '');
        Observer.Expect('at3', 'B');
        Observer.Expect('close', 'QB XB');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_I_View_Rows_Next()
    var
        P: TestPage "CRN FSheet NoIns";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'B');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        Observer.Observe('next2', Format(P.Next()));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('next3', Format(P.Next()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        Observer.Observe('next4', Format(P.Next()));
        Observer.Observe('log4', Log.Take());
        Observer.Observe('at4', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'GB GB CB');
        Observer.Expect('at1', 'B');
        Observer.Expect('next2', 'No');
        Observer.Expect('log2', '');
        Observer.Expect('at2', 'B');
        Observer.Expect('next3', 'No');
        Observer.Expect('log3', '');
        Observer.Expect('at3', 'B');
        Observer.Expect('next4', 'No');
        Observer.Expect('log4', '');
        Observer.Expect('at4', 'B');
        Observer.Expect('close', 'QB XB');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_E_View_N_Next()
    var
        P: TestPage "CRN FSheet NoEdit";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        Observer.Observe('next1', Format(P.Next()));
        Observer.Observe('log1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        Observer.Observe('next2', Format(P.Next()));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('next3', Format(P.Next()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('next1', 'Yes');
        Observer.Expect('log1', 'GB GB CB');
        Observer.Expect('at1', 'B');
        Observer.Expect('next2', 'No');
        Observer.Expect('log2', '');
        Observer.Expect('at2', 'B');
        Observer.Expect('next3', 'No');
        Observer.Expect('log3', '');
        Observer.Expect('at3', 'B');
        Observer.Expect('close', 'QB XB');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_E_View_Emp_Next()
    var
        P: TestPage "CRN FSheet NoEdit";
    begin
        Seed();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'Z');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        Observer.Observe('next2', Format(P.Next()));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('next3', Format(P.Next()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        Observer.Observe('next4', Format(P.Next()));
        Observer.Observe('log4', Log.Take());
        Observer.Observe('at4', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', '');
        Observer.Expect('at1', '');
        Observer.Expect('next2', 'No');
        Observer.Expect('log2', '');
        Observer.Expect('at2', '');
        Observer.Expect('next3', 'No');
        Observer.Expect('log3', '');
        Observer.Expect('at3', '');
        Observer.Expect('next4', 'No');
        Observer.Expect('log4', '');
        Observer.Expect('at4', '');
        Observer.Expect('close', 'QZ XZ');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_I_Edit_Emp_Next()
    var
        P: TestPage "CRN FSheet NoIns";
    begin
        Seed();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'Z');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        Observer.Observe('next2', Format(P.Next()));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('next3', Format(P.Next()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        Observer.Observe('next4', Format(P.Next()));
        Observer.Observe('log4', Log.Take());
        Observer.Observe('at4', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', 'N CZ');
        Observer.Expect('at1', '');
        Observer.Expect('next2', 'No');
        Observer.Expect('log2', '');
        Observer.Expect('at2', '');
        Observer.Expect('next3', 'No');
        Observer.Expect('log3', '');
        Observer.Expect('at3', '');
        Observer.Expect('next4', 'No');
        Observer.Expect('log4', '');
        Observer.Expect('at4', '');
        Observer.Expect('close', 'QZ XZ');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_E_Edit_Emp_Next()
    var
        P: TestPage "CRN FSheet NoEdit";
    begin
        Seed();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('at0', P."No.".Value());
        P.Filter.SetFilter("No.", 'Z');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('at1', P."No.".Value());
        Observer.Observe('next2', Format(P.Next()));
        Observer.Observe('log2', Log.Take());
        Observer.Observe('at2', P."No.".Value());
        Observer.Observe('next3', Format(P.Next()));
        Observer.Observe('log3', Log.Take());
        Observer.Observe('at3', P."No.".Value());
        Observer.Observe('next4', Format(P.Next()));
        Observer.Observe('log4', Log.Take());
        Observer.Observe('at4', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA GA CA');
        Observer.Expect('at0', 'A');
        Observer.Expect('set1', '');
        Observer.Expect('at1', '');
        Observer.Expect('next2', 'No');
        Observer.Expect('log2', '');
        Observer.Expect('at2', '');
        Observer.Expect('next3', 'No');
        Observer.Expect('log3', '');
        Observer.Expect('at3', '');
        Observer.Expect('next4', 'No');
        Observer.Expect('log4', '');
        Observer.Expect('at4', '');
        Observer.Expect('close', 'QZ XZ');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Observer.Discard();
        Row.DeleteAll();
        AddRow('A');
        AddRow('B');
        Log.Take();
    end;

    local procedure AddRow(No: Code[10])
    begin
        Row.Init();
        Row."No." := No;
        Row.Insert();
    end;
}
