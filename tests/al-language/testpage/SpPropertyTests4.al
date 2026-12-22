// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT RZ Line / LT RZ Log Mgt (RzFixtures.al, writer RZ)
// Probe: pages P22, P23, P25, P26: see SpPropertyPages.al.
// Object ids 64178.
// BC versions: 27, 28, 29
// Measured (BC 27.5, 28.5 and 29.0 gave the same values for every test of this file): a List page with a header group of four fields whose OnValidate
//   saves the record (CurrPage.SaveRecord), sets a Group Code filter on FilterGroup 0 or 2, and calls CurrPage.Update(false) before or after setting the filter.
//   A TestPage opened with OpenEdit or OpenView sets such a field from a chosen row; the tests assert the log of the page triggers, the row the page stands
//   on, First(), the rows that Next() walks, and the header values and row of a fresh open. Row set: A G1, B G2, C G1, D G2, E G1, F G2.
// Not measured: Card, Worksheet and other page types; Update(true); a TestPage opened with OpenNew; actions and page parts; more than one header field set in one test;
//   page extensions with more than one extension; BC versions before 27.

codeunit 64178 "LT SP Property Tests 4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT RZ Log Mgt";

    // P22: OnValidate between SaveRecord and the Update: CurrPage.LookupMode := true.
    // CLAIM: page P22 (OnValidate between SaveRecord and the Update: CurrPage.LookupMode := true), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P22_ValidateLookupModeTrue_Edit_G0Before()
    begin
        CellsP22(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P22 (OnValidate between SaveRecord and the Update: CurrPage.LookupMode := true), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P22_ValidateLookupModeTrue_View_G0Before()
    begin
        CellsP22(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P22 (OnValidate between SaveRecord and the Update: CurrPage.LookupMode := true), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P22_ValidateLookupModeTrue_Edit_G2Before()
    begin
        CellsP22(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P22 (OnValidate between SaveRecord and the Update: CurrPage.LookupMode := true), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P22_ValidateLookupModeTrue_View_G2Before()
    begin
        CellsP22(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // P23: OnValidate between SaveRecord and the Update: CurrPage.Caption := 'x'.
    // CLAIM: page P23 (OnValidate between SaveRecord and the Update: CurrPage.Caption := 'x'), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P23_ValidateCaption_Edit_G0Before()
    begin
        CellsP23(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P23 (OnValidate between SaveRecord and the Update: CurrPage.Caption := 'x'), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P23_ValidateCaption_View_G0Before()
    begin
        CellsP23(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P23 (OnValidate between SaveRecord and the Update: CurrPage.Caption := 'x'), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P23_ValidateCaption_Edit_G2Before()
    begin
        CellsP23(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P23 (OnValidate between SaveRecord and the Update: CurrPage.Caption := 'x'), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P23_ValidateCaption_View_G2Before()
    begin
        CellsP23(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // P25: OnValidate before the Update: CurrPage.SetTableView(a record with a No. filter).
    // CLAIM: page P25 (OnValidate before the Update: CurrPage.SetTableView(a record with a No. filter)), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are different from the plain control page P00 for A>G2.
    [Test]
    procedure SP_P25_ValidateSetTableViewBeforeUpdate_Edit_G0Before()
    begin
        CellsP25(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,,|next=Yes:D:C:D|next2=Yes::C:');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P25 (OnValidate before the Update: CurrPage.SetTableView(a record with a No. filter)), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are different from the plain control page P00 for A>G2.
    [Test]
    procedure SP_P25_ValidateSetTableViewBeforeUpdate_View_G0Before()
    begin
        CellsP25(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,|next=Yes:D:C:D|next2=No:D:');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P25 (OnValidate before the Update: CurrPage.SetTableView(a record with a No. filter)), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are different from the plain control page P00 for A>G2.
    [Test]
    procedure SP_P25_ValidateSetTableViewBeforeUpdate_Edit_G2Before()
    begin
        CellsP25(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,,|next=Yes:D:C:D|next2=Yes::C:');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P25 (OnValidate before the Update: CurrPage.SetTableView(a record with a No. filter)), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are different from the plain control page P00 for A>G2.
    [Test]
    procedure SP_P25_ValidateSetTableViewBeforeUpdate_View_G2Before()
    begin
        CellsP25(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,|next=Yes:D:C:D|next2=No:D:');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // P26: OnValidate after the Update: CurrPage.SetTableView(a record with a No. filter).
    // CLAIM: page P26 (OnValidate after the Update: CurrPage.SetTableView(a record with a No. filter)), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are different from the plain control page P00 for B>G1, F>G1, C>G1, A>G2, B>G9.
    [Test]
    procedure SP_P26_ValidateSetTableViewAfterUpdate_Edit_G0Before()
    begin
        CellsP26(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |;C:B|cur=B|first=Yes:A:C:A|rows=A,B,C,D,E,,|next=Yes:C:C:C|next2=Yes:D:C:D');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |;C:E|cur=E|first=Yes:A:C:A|rows=A,B,C,D,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |;C:C|cur=C|first=Yes:A:C:A|rows=A,B,C,D,E,,|next=Yes:D:C:D|next2=Yes:E:C:E');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |;C:A|cur=A|first=Yes:A:|rows=A,B,C,D,E,,|next=Yes:B:C:B|next2=Yes:C:C:C');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |;C:B|cur=B|first=Yes:A:C:A|rows=A,B,C,D,E,,|next=Yes:C:C:C|next2=Yes:D:C:D');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P26 (OnValidate after the Update: CurrPage.SetTableView(a record with a No. filter)), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are different from the plain control page P00 for B>G1, F>G1, C>G1, A>G2, B>G9.
    [Test]
    procedure SP_P26_ValidateSetTableViewAfterUpdate_View_G0Before()
    begin
        CellsP26(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |;C:B|cur=B|first=Yes:A:C:A|rows=A,B,C,D,E,|next=Yes:C:C:C|next2=Yes:D:C:D');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |;C:E|cur=E|first=Yes:A:C:A|rows=A,B,C,D,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |;C:C|cur=C|first=Yes:A:C:A|rows=A,B,C,D,E,|next=Yes:D:C:D|next2=Yes:E:C:E');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |;C:A|cur=A|first=Yes:A:|rows=A,B,C,D,E,|next=Yes:B:C:B|next2=Yes:C:C:C');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |;C:B|cur=B|first=Yes:A:C:A|rows=A,B,C,D,E,|next=Yes:C:C:C|next2=Yes:D:C:D');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P26 (OnValidate after the Update: CurrPage.SetTableView(a record with a No. filter)), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are different from the plain control page P00 for A>G2.
    [Test]
    procedure SP_P26_ValidateSetTableViewAfterUpdate_Edit_G2Before()
    begin
        CellsP26(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,,|next=Yes:D:C:D|next2=Yes::C:');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P26 (OnValidate after the Update: CurrPage.SetTableView(a record with a No. filter)), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are different from the plain control page P00 for A>G2.
    [Test]
    procedure SP_P26_ValidateSetTableViewAfterUpdate_View_G2Before()
    begin
        CellsP26(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,|next=Yes:D:C:D|next2=No:D:');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP22(var Lst: TestPage "LT SP P22"; Mode: Integer; Value: Code[20])
    begin
        case Mode of
            0:
                Lst.FilterBeforeG0.SetValue(Value);
            1:
                Lst.FilterBeforeG2.SetValue(Value);
            2:
                Lst.FilterAfterG0.SetValue(Value);
            3:
                Lst.FilterAfterG2.SetValue(Value);
        end;
    end;

    local procedure OpenLstP22(var Lst: TestPage "LT SP P22"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP22(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P22";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP22(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP22(Lst, Mode, GroupCode) then
            SetText := 'ok'
        else
            SetText := GetLastErrorText();
        ClearLastError();
        Result := 'set=' + SetText + '|log=' + Log.Take() + '|cur=' + Lst."No.".Value();
        Moved := Lst.First();
        Result += '|first=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        if Lst.First() then
            repeat
                Rows += Lst."No.".Value() + ',';
            until not Lst.Next();
        Result += '|rows=' + Rows;
        Lst.Close();

        Log.SeedLines();
        Log.Clear();
        OpenLstP22(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP22(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP22(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P22";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP22(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP22(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP22(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP22(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP22(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP22(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP22(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP22(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP23(var Lst: TestPage "LT SP P23"; Mode: Integer; Value: Code[20])
    begin
        case Mode of
            0:
                Lst.FilterBeforeG0.SetValue(Value);
            1:
                Lst.FilterBeforeG2.SetValue(Value);
            2:
                Lst.FilterAfterG0.SetValue(Value);
            3:
                Lst.FilterAfterG2.SetValue(Value);
        end;
    end;

    local procedure OpenLstP23(var Lst: TestPage "LT SP P23"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP23(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P23";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP23(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP23(Lst, Mode, GroupCode) then
            SetText := 'ok'
        else
            SetText := GetLastErrorText();
        ClearLastError();
        Result := 'set=' + SetText + '|log=' + Log.Take() + '|cur=' + Lst."No.".Value();
        Moved := Lst.First();
        Result += '|first=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        if Lst.First() then
            repeat
                Rows += Lst."No.".Value() + ',';
            until not Lst.Next();
        Result += '|rows=' + Rows;
        Lst.Close();

        Log.SeedLines();
        Log.Clear();
        OpenLstP23(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP23(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP23(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P23";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP23(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP23(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP23(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP23(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP23(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP23(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP23(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP23(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP25(var Lst: TestPage "LT SP P25"; Mode: Integer; Value: Code[20])
    begin
        case Mode of
            0:
                Lst.FilterBeforeG0.SetValue(Value);
            1:
                Lst.FilterBeforeG2.SetValue(Value);
            2:
                Lst.FilterAfterG0.SetValue(Value);
            3:
                Lst.FilterAfterG2.SetValue(Value);
        end;
    end;

    local procedure OpenLstP25(var Lst: TestPage "LT SP P25"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP25(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P25";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP25(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP25(Lst, Mode, GroupCode) then
            SetText := 'ok'
        else
            SetText := GetLastErrorText();
        ClearLastError();
        Result := 'set=' + SetText + '|log=' + Log.Take() + '|cur=' + Lst."No.".Value();
        Moved := Lst.First();
        Result += '|first=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        if Lst.First() then
            repeat
                Rows += Lst."No.".Value() + ',';
            until not Lst.Next();
        Result += '|rows=' + Rows;
        Lst.Close();

        Log.SeedLines();
        Log.Clear();
        OpenLstP25(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP25(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP25(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P25";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP25(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP25(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP25(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP25(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP25(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP25(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP25(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP25(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP26(var Lst: TestPage "LT SP P26"; Mode: Integer; Value: Code[20])
    begin
        case Mode of
            0:
                Lst.FilterBeforeG0.SetValue(Value);
            1:
                Lst.FilterBeforeG2.SetValue(Value);
            2:
                Lst.FilterAfterG0.SetValue(Value);
            3:
                Lst.FilterAfterG2.SetValue(Value);
        end;
    end;

    local procedure OpenLstP26(var Lst: TestPage "LT SP P26"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP26(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P26";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP26(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP26(Lst, Mode, GroupCode) then
            SetText := 'ok'
        else
            SetText := GetLastErrorText();
        ClearLastError();
        Result := 'set=' + SetText + '|log=' + Log.Take() + '|cur=' + Lst."No.".Value();
        Moved := Lst.First();
        Result += '|first=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        if Lst.First() then
            repeat
                Rows += Lst."No.".Value() + ',';
            until not Lst.Next();
        Result += '|rows=' + Rows;
        Lst.Close();

        Log.SeedLines();
        Log.Clear();
        OpenLstP26(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP26(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP26(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P26";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP26(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP26(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP26(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP26(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP26(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP26(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP26(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP26(ViewMode));
    end;

}
