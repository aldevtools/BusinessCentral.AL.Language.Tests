// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT RZ Line / LT RZ Log Mgt (RzFixtures.al, writer RZ)
// Probe: pages P15, P16, P17, P17b, P18, P19, P20, P21: see SpPropertyPages.al.
// Object ids 64172.
// BC versions: 27, 28, 29
// Measured (BC 27.5, 28.5 and 29.0 gave the same values for every test of this file): a List page with a header group of four fields whose OnValidate
//   saves the record (CurrPage.SaveRecord), sets a Group Code filter on FilterGroup 0 or 2, and calls CurrPage.Update(false) before or after setting the filter.
//   A TestPage opened with OpenEdit or OpenView sets such a field from a chosen row; the tests assert the log of the page triggers, the row the page stands
//   on, First(), the rows that Next() walks, and the header values and row of a fresh open. Row set: A G1, B G2, C G1, D G2, E G1, F G2.
// Not measured: Card, Worksheet and other page types; Update(true); a TestPage opened with OpenNew; actions and page parts; more than one header field set in one test;
//   page extensions with more than one extension; BC versions before 27.

codeunit 64172 "LT SP Property Tests 3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT RZ Log Mgt";

    // P15: OnValidate before SaveRecord: CurrPage.Editable(false).
    // CLAIM: page P15 (OnValidate before SaveRecord: CurrPage.Editable(false)), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P15_ValidateS0EditableFalse_Edit_G0Before()
    begin
        CellsP15(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P15 (OnValidate before SaveRecord: CurrPage.Editable(false)), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P15_ValidateS0EditableFalse_View_G0Before()
    begin
        CellsP15(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P15 (OnValidate before SaveRecord: CurrPage.Editable(false)), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P15_ValidateS0EditableFalse_Edit_G2Before()
    begin
        CellsP15(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P15 (OnValidate before SaveRecord: CurrPage.Editable(false)), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P15_ValidateS0EditableFalse_View_G2Before()
    begin
        CellsP15(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // P16: OnValidate between SaveRecord and the Update: CurrPage.Editable(false).
    // CLAIM: page P16 (OnValidate between SaveRecord and the Update: CurrPage.Editable(false)), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P16_ValidateS1EditableFalse_Edit_G0Before()
    begin
        CellsP16(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P16 (OnValidate between SaveRecord and the Update: CurrPage.Editable(false)), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P16_ValidateS1EditableFalse_View_G0Before()
    begin
        CellsP16(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P16 (OnValidate between SaveRecord and the Update: CurrPage.Editable(false)), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P16_ValidateS1EditableFalse_Edit_G2Before()
    begin
        CellsP16(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P16 (OnValidate between SaveRecord and the Update: CurrPage.Editable(false)), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P16_ValidateS1EditableFalse_View_G2Before()
    begin
        CellsP16(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // P17: OnValidate after the Update, before the After filter: CurrPage.Editable(false).
    // CLAIM: page P17 (OnValidate after the Update, before the After filter: CurrPage.Editable(false)), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P17_ValidateS2EditableFalse_Edit_G0Before()
    begin
        CellsP17(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P17 (OnValidate after the Update, before the After filter: CurrPage.Editable(false)), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P17_ValidateS2EditableFalse_View_G0Before()
    begin
        CellsP17(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P17 (OnValidate after the Update, before the After filter: CurrPage.Editable(false)), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P17_ValidateS2EditableFalse_Edit_G2Before()
    begin
        CellsP17(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P17 (OnValidate after the Update, before the After filter: CurrPage.Editable(false)), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P17_ValidateS2EditableFalse_View_G2Before()
    begin
        CellsP17(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // P17b: OnValidate at the end, after the After filter: CurrPage.Editable(false).
    // CLAIM: page P17b (OnValidate at the end, after the After filter: CurrPage.Editable(false)), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P17b_ValidateS3EditableFalse_Edit_G0Before()
    begin
        CellsP17b(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P17b (OnValidate at the end, after the After filter: CurrPage.Editable(false)), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P17b_ValidateS3EditableFalse_View_G0Before()
    begin
        CellsP17b(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P17b (OnValidate at the end, after the After filter: CurrPage.Editable(false)), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P17b_ValidateS3EditableFalse_Edit_G2Before()
    begin
        CellsP17b(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P17b (OnValidate at the end, after the After filter: CurrPage.Editable(false)), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P17b_ValidateS3EditableFalse_View_G2Before()
    begin
        CellsP17b(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // P18: OnValidate between SaveRecord and the Update: CurrPage.Editable(true).
    // CLAIM: page P18 (OnValidate between SaveRecord and the Update: CurrPage.Editable(true)), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P18_ValidateS1EditableTrue_Edit_G0Before()
    begin
        CellsP18(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P18 (OnValidate between SaveRecord and the Update: CurrPage.Editable(true)), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P18_ValidateS1EditableTrue_View_G0Before()
    begin
        CellsP18(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P18 (OnValidate between SaveRecord and the Update: CurrPage.Editable(true)), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P18_ValidateS1EditableTrue_Edit_G2Before()
    begin
        CellsP18(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P18 (OnValidate between SaveRecord and the Update: CurrPage.Editable(true)), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P18_ValidateS1EditableTrue_View_G2Before()
    begin
        CellsP18(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // P19: OnAfterGetCurrRecord: CurrPage.Editable(false).
    // CLAIM: page P19 (OnAfterGetCurrRecord: CurrPage.Editable(false)), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P19_GetCurrEditableFalse_Edit_G0Before()
    begin
        CellsP19(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P19 (OnAfterGetCurrRecord: CurrPage.Editable(false)), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P19_GetCurrEditableFalse_View_G0Before()
    begin
        CellsP19(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P19 (OnAfterGetCurrRecord: CurrPage.Editable(false)), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P19_GetCurrEditableFalse_Edit_G2Before()
    begin
        CellsP19(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P19 (OnAfterGetCurrRecord: CurrPage.Editable(false)), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P19_GetCurrEditableFalse_View_G2Before()
    begin
        CellsP19(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // P20: OnAfterGetCurrRecord: CurrPage.Editable(true).
    // CLAIM: page P20 (OnAfterGetCurrRecord: CurrPage.Editable(true)), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P20_GetCurrEditableTrue_Edit_G0Before()
    begin
        CellsP20(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P20 (OnAfterGetCurrRecord: CurrPage.Editable(true)), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P20_GetCurrEditableTrue_View_G0Before()
    begin
        CellsP20(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P20 (OnAfterGetCurrRecord: CurrPage.Editable(true)), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P20_GetCurrEditableTrue_Edit_G2Before()
    begin
        CellsP20(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P20 (OnAfterGetCurrRecord: CurrPage.Editable(true)), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P20_GetCurrEditableTrue_View_G2Before()
    begin
        CellsP20(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // P21: OnOpenPage: CurrPage.LookupMode := true.
    // CLAIM: page P21 (OnOpenPage: CurrPage.LookupMode := true), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P21_OnOpenLookupModeTrue_Edit_G0Before()
    begin
        CellsP21(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P21 (OnOpenPage: CurrPage.LookupMode := true), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P21_OnOpenLookupModeTrue_View_G0Before()
    begin
        CellsP21(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P21 (OnOpenPage: CurrPage.LookupMode := true), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P21_OnOpenLookupModeTrue_Edit_G2Before()
    begin
        CellsP21(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page P21 (OnOpenPage: CurrPage.LookupMode := true), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are the same as the plain control page P00.
    [Test]
    procedure SP_P21_OnOpenLookupModeTrue_View_G2Before()
    begin
        CellsP21(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP15(var Lst: TestPage "LT SP P15"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstP15(var Lst: TestPage "LT SP P15"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP15(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P15";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP15(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP15(Lst, Mode, GroupCode) then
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
        OpenLstP15(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP15(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP15(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P15";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP15(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP15(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP15(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP15(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP15(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP15(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP15(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP15(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP16(var Lst: TestPage "LT SP P16"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstP16(var Lst: TestPage "LT SP P16"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP16(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P16";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP16(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP16(Lst, Mode, GroupCode) then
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
        OpenLstP16(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP16(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP16(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P16";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP16(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP16(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP16(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP16(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP16(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP16(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP16(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP16(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP17(var Lst: TestPage "LT SP P17"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstP17(var Lst: TestPage "LT SP P17"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP17(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P17";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP17(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP17(Lst, Mode, GroupCode) then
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
        OpenLstP17(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP17(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP17(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P17";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP17(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP17(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP17(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP17(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP17(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP17(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP17(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP17(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP17b(var Lst: TestPage "LT SP P17b"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstP17b(var Lst: TestPage "LT SP P17b"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP17b(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P17b";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP17b(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP17b(Lst, Mode, GroupCode) then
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
        OpenLstP17b(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP17b(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP17b(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P17b";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP17b(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP17b(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP17b(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP17b(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP17b(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP17b(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP17b(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP17b(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP18(var Lst: TestPage "LT SP P18"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstP18(var Lst: TestPage "LT SP P18"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP18(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P18";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP18(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP18(Lst, Mode, GroupCode) then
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
        OpenLstP18(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP18(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP18(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P18";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP18(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP18(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP18(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP18(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP18(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP18(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP18(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP18(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP19(var Lst: TestPage "LT SP P19"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstP19(var Lst: TestPage "LT SP P19"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP19(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P19";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP19(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP19(Lst, Mode, GroupCode) then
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
        OpenLstP19(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP19(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP19(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P19";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP19(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP19(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP19(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP19(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP19(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP19(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP19(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP19(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP20(var Lst: TestPage "LT SP P20"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstP20(var Lst: TestPage "LT SP P20"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP20(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P20";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP20(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP20(Lst, Mode, GroupCode) then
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
        OpenLstP20(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP20(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP20(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P20";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP20(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP20(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP20(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP20(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP20(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP20(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP20(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP20(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetP21(var Lst: TestPage "LT SP P21"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstP21(var Lst: TestPage "LT SP P21"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellP21(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP P21";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP21(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetP21(Lst, Mode, GroupCode) then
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
        OpenLstP21(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetP21(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenP21(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP P21";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstP21(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsP21(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellP21(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellP21(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellP21(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellP21(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellP21(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenP21(ViewMode));
    end;

}
