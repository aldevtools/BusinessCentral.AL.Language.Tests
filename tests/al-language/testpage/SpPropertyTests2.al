// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT RZ Line / LT RZ Log Mgt (RzFixtures.al, writer RZ)
// Probe: pages P08, P08b, P09, P10, P11, P12, P13, P14: see SpPropertyPages.al.
// Object ids 64171.
// BC versions: 27, 28, 29
// Measured (BC 27.5, 28.5 and 29.0 gave the same values for every test of this file): a List page with a header group of four fields whose OnValidate
//   saves the record (CurrPage.SaveRecord), sets a Group Code filter on FilterGroup 0 or 2, and calls CurrPage.Update(false) before or after setting the filter.
//   A TestPage opened with OpenEdit or OpenView sets such a field from a chosen row; the tests assert the log of the page triggers, the row the page stands
//   on, First(), the rows that Next() walks, and the header values and row of a fresh open (pages with SaveValues = true: the row and log only, because the header values depend on earlier tests). Row set: A G1, B G2, C G1, D G2, E G1, F G2.
// Not measured: Card, Worksheet and other page types; Update(true); a TestPage opened with OpenNew; actions and page parts; more than one header field set in one test;
//   page extensions with more than one extension; BC versions before 27.

codeunit 64171 "LT SP Property Tests 2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT RZ Log Mgt";

    // P08: Visible expression over a variable on the header group.
    // CLAIM: page P08 (Visible expression over a variable on the header group), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P08_VisibleExprHeader_Edit_G0Before()
    begin
        CellsP08(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P08 (Visible expression over a variable on the header group), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P08_VisibleExprHeader_View_G0Before()
    begin
        CellsP08(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P08 (Visible expression over a variable on the header group), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P08_VisibleExprHeader_Edit_G2Before()
    begin
        CellsP08(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P08 (Visible expression over a variable on the header group), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P08_VisibleExprHeader_View_G2Before()
    begin
        CellsP08(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // P08b: Visible expression over a variable on a repeater field.
    // CLAIM: page P08b (Visible expression over a variable on a repeater field), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P08b_VisibleExprRepeater_Edit_G0Before()
    begin
        CellsP08b(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P08b (Visible expression over a variable on a repeater field), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P08b_VisibleExprRepeater_View_G0Before()
    begin
        CellsP08b(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P08b (Visible expression over a variable on a repeater field), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P08b_VisibleExprRepeater_Edit_G2Before()
    begin
        CellsP08b(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P08b (Visible expression over a variable on a repeater field), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P08b_VisibleExprRepeater_View_G2Before()
    begin
        CellsP08b(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // P09: static Visible = false on a repeater field.
    // CLAIM: page P09 (static Visible = false on a repeater field), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P09_StaticVisibleFalse_Edit_G0Before()
    begin
        CellsP09(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P09 (static Visible = false on a repeater field), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P09_StaticVisibleFalse_View_G0Before()
    begin
        CellsP09(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P09 (static Visible = false on a repeater field), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P09_StaticVisibleFalse_Edit_G2Before()
    begin
        CellsP09(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P09 (static Visible = false on a repeater field), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P09_StaticVisibleFalse_View_G2Before()
    begin
        CellsP09(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // P10: SaveValues = true.
    // CLAIM: page P10 (SaveValues = true), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are different from the plain control page P00 for reopen.
    [Test]
    procedure SP_P10_SaveValues_Edit_G0Before()
    begin
        CellsP10(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P10 (SaveValues = true), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are different from the plain control page P00 for reopen.
    [Test]
    procedure SP_P10_SaveValues_View_G0Before()
    begin
        CellsP10(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P10 (SaveValues = true), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are different from the plain control page P00 for reopen.
    [Test]
    procedure SP_P10_SaveValues_Edit_G2Before()
    begin
        CellsP10(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P10 (SaveValues = true), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are different from the plain control page P00 for reopen.
    [Test]
    procedure SP_P10_SaveValues_View_G2Before()
    begin
        CellsP10(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'cur=A|log=C:A');
        Observer.Verify();
    end;

    // P11: DelayedInsert = false.
    // CLAIM: page P11 (DelayedInsert = false), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P11_DelayedInsertFalse_Edit_G0Before()
    begin
        CellsP11(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P11 (DelayedInsert = false), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P11_DelayedInsertFalse_View_G0Before()
    begin
        CellsP11(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P11 (DelayedInsert = false), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P11_DelayedInsertFalse_Edit_G2Before()
    begin
        CellsP11(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P11 (DelayedInsert = false), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P11_DelayedInsertFalse_View_G2Before()
    begin
        CellsP11(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // P12: DataCaptionExpression over a variable that the field trigger sets.
    // CLAIM: page P12 (DataCaptionExpression over a variable that the field trigger sets), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P12_DataCaptionExpression_Edit_G0Before()
    begin
        CellsP12(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P12 (DataCaptionExpression over a variable that the field trigger sets), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P12_DataCaptionExpression_View_G0Before()
    begin
        CellsP12(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P12 (DataCaptionExpression over a variable that the field trigger sets), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P12_DataCaptionExpression_Edit_G2Before()
    begin
        CellsP12(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P12 (DataCaptionExpression over a variable that the field trigger sets), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P12_DataCaptionExpression_View_G2Before()
    begin
        CellsP12(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // P13: OnOpenPage: CurrPage.Editable(false).
    // CLAIM: page P13 (OnOpenPage: CurrPage.Editable(false)), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are different from the plain control page P00 for B>G1, F>G1, C>G1, A>G2, B>G9.
    [Test]
    procedure SP_P13_OnOpenEditableFalse_Edit_G0Before()
    begin
        CellsP13(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P13 (OnOpenPage: CurrPage.Editable(false)), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P13_OnOpenEditableFalse_View_G0Before()
    begin
        CellsP13(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P13 (OnOpenPage: CurrPage.Editable(false)), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are different from the plain control page P00 for B>G1, F>G1, C>G1, A>G2, B>G9.
    [Test]
    procedure SP_P13_OnOpenEditableFalse_Edit_G2Before()
    begin
        CellsP13(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P13 (OnOpenPage: CurrPage.Editable(false)), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P13_OnOpenEditableFalse_View_G2Before()
    begin
        CellsP13(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // P14: OnOpenPage: CurrPage.Editable(true).
    // CLAIM: page P14 (OnOpenPage: CurrPage.Editable(true)), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P14_OnOpenEditableTrue_Edit_G0Before()
    begin
        CellsP14(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P14 (OnOpenPage: CurrPage.Editable(true)), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P14_OnOpenEditableTrue_View_G0Before()
    begin
        CellsP14(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P14 (OnOpenPage: CurrPage.Editable(true)), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P14_OnOpenEditableTrue_Edit_G2Before()
    begin
        CellsP14(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P14 (OnOpenPage: CurrPage.Editable(true)), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P14_OnOpenEditableTrue_View_G2Before()
    begin
        CellsP14(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP08(var Lst: TestPage "LT SP P08"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstP08(var Lst: TestPage "LT SP P08"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP08(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P08";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP08(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP08(Lst, Mode, GroupCode) then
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
        OpenLstP08(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP08(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP08(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P08";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP08(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP08(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP08(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP08(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP08(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP08(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP08(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP08(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP08b(var Lst: TestPage "LT SP P08b"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstP08b(var Lst: TestPage "LT SP P08b"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP08b(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P08b";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP08b(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP08b(Lst, Mode, GroupCode) then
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
        OpenLstP08b(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP08b(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP08b(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P08b";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP08b(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP08b(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP08b(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP08b(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP08b(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP08b(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP08b(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP08b(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP09(var Lst: TestPage "LT SP P09"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstP09(var Lst: TestPage "LT SP P09"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP09(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P09";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP09(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP09(Lst, Mode, GroupCode) then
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
        OpenLstP09(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP09(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP09(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P09";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP09(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP09(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP09(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP09(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP09(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP09(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP09(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP09(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP10(var Lst: TestPage "LT SP P10"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstP10(var Lst: TestPage "LT SP P10"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP10(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P10";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP10(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP10(Lst, Mode, GroupCode) then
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
        OpenLstP10(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP10(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    // Header values are not read here: SaveValues keeps them between tests, so they depend on which tests ran before. Not measured.
    local procedure ReopenP10(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P10";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP10(Lst, ViewMode);
        Result := 'cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP10(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP10(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP10(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP10(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP10(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP10(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP10(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP11(var Lst: TestPage "LT SP P11"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstP11(var Lst: TestPage "LT SP P11"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP11(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P11";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP11(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP11(Lst, Mode, GroupCode) then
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
        OpenLstP11(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP11(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP11(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P11";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP11(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP11(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP11(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP11(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP11(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP11(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP11(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP11(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP12(var Lst: TestPage "LT SP P12"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstP12(var Lst: TestPage "LT SP P12"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP12(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P12";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP12(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP12(Lst, Mode, GroupCode) then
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
        OpenLstP12(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP12(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP12(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P12";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP12(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP12(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP12(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP12(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP12(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP12(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP12(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP12(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP13(var Lst: TestPage "LT SP P13"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstP13(var Lst: TestPage "LT SP P13"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP13(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P13";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP13(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP13(Lst, Mode, GroupCode) then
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
        OpenLstP13(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP13(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP13(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P13";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP13(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP13(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP13(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP13(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP13(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP13(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP13(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP13(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP14(var Lst: TestPage "LT SP P14"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstP14(var Lst: TestPage "LT SP P14"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP14(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P14";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP14(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP14(Lst, Mode, GroupCode) then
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
        OpenLstP14(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP14(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP14(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P14";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP14(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP14(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP14(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP14(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP14(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP14(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP14(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP14(ViewMode));
    end;

}
