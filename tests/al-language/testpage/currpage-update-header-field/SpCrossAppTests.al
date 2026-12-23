// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); pages 93972 and 93973 and the log of app A (tests/al-language-xapp-a/testpage/currpage-update-header-field/SpCrossAppFixtures.al)
// Probe: a page extension in the main test app of a base page in app A (X1, X2).
// Object ids 64177.
// BC versions: 27, 28, 29
// Measured (BC 27.5, 28.5 and 29.0 gave the same values for every test of this file; the corpus-context run matched the standalone run of the same-app cells): a List page of
//   app A with a header group of four fields whose OnValidate saves the record (CurrPage.SaveRecord), sets a Group Code filter on FilterGroup 0 or 2, and calls
//   CurrPage.Update(false) before or after setting the filter. The fields come from a page extension in the main test app (another app than the base page). A TestPage opened with
//   OpenEdit or OpenView sets such a field from a chosen row; the tests assert the log of the page triggers, the row the page stands on, First(), the rows that Next() walks,
//   and the header values and row of a fresh open. Row set: A G1, B G2, C G1, D G2, E G1, F G2. The extension without triggers (X1) gives the values of the same-app extension
//   with fields only (E1); the extension with OnOpenPage and OnAfterGetCurrRecord (X2) gives the values of the same-app subscribers (S1) apart from the log marker.
// Not measured: Card, Worksheet and other page types; Update(true); a TestPage opened with OpenNew; actions and page parts; more than one header field set in one test;
//   more than one extension, or extensions of two different apps on one page; BC versions before 27.

codeunit 64177 "LT SP Cross App Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT SP XA Log Mgt";

    // X1: the four header fields from a page extension of app A's page.
    // CLAIM: page X1 (page extension in app A's page, four header fields, no trigger), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are as the Expect lines state.
    [Test]
    procedure SP_X1_ExtFieldsOnly_Edit_G0Before()
    begin
        CellsX1(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page X1 (page extension in app A's page, four header fields, no trigger), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are as the Expect lines state.
    [Test]
    procedure SP_X1_ExtFieldsOnly_View_G0Before()
    begin
        CellsX1(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page X1 (page extension in app A's page, four header fields, no trigger), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are as the Expect lines state.
    [Test]
    procedure SP_X1_ExtFieldsOnly_Edit_G2Before()
    begin
        CellsX1(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page X1 (page extension in app A's page, four header fields, no trigger), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are as the Expect lines state.
    [Test]
    procedure SP_X1_ExtFieldsOnly_View_G2Before()
    begin
        CellsX1(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page X1 (page extension in app A's page, four header fields, no trigger), TestPage opened with OpenEdit, filter on layer 0, applied after the Update: the validate log, the current row, First(), the rows and Next() are as the Expect lines state.
    [Test]
    procedure SP_X1_ExtFieldsOnly_Edit_G0After()
    begin
        CellsX1(false, 2);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page X1 (page extension in app A's page, four header fields, no trigger), TestPage opened with OpenView, filter on layer 0, applied after the Update: the validate log, the current row, First(), the rows and Next() are as the Expect lines state.
    [Test]
    procedure SP_X1_ExtFieldsOnly_View_G0After()
    begin
        CellsX1(true, 2);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page X1 (page extension in app A's page, four header fields, no trigger), TestPage opened with OpenEdit, filter on layer 2, applied after the Update: the validate log, the current row, First(), the rows and Next() are as the Expect lines state.
    [Test]
    procedure SP_X1_ExtFieldsOnly_Edit_G2After()
    begin
        CellsX1(false, 3);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,,|next=Yes::C:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,,|next=Yes:E:C:E|next2=Yes::C:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // CLAIM: page X1 (page extension in app A's page, four header fields, no trigger), TestPage opened with OpenView, filter on layer 2, applied after the Update: the validate log, the current row, First(), the rows and Next() are as the Expect lines state.
    [Test]
    procedure SP_X1_ExtFieldsOnly_View_G2After()
    begin
        CellsX1(true, 3);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E|cur=E|first=Yes:A:C:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C|cur=C|first=Yes:A:C:A|rows=A,C,E,|next=Yes:E:C:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D|next2=Yes:F:C:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=C:A');
        Observer.Verify();
    end;

    // X2: the same, the extension adds OnOpenPage and OnAfterGetCurrRecord.
    // CLAIM: page X2 (page extension in app A's page, four header fields, OnOpenPage and OnAfterGetCurrRecord), TestPage opened with OpenEdit, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are as the Expect lines state.
    [Test]
    procedure SP_X2_ExtOnOpenAndGetCurr_Edit_G0Before()
    begin
        CellsX2(false, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C;X:C|cur=C|first=Yes:A:C:A;X:A|rows=A,C,E,,|next=Yes:E:C:E;X:E|next2=Yes::C:;X:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E;X:E|cur=E|first=Yes:A:C:A;X:A|rows=A,C,E,,|next=Yes::C:;X:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C;X:C|cur=C|first=Yes:A:C:A;X:A|rows=A,C,E,,|next=Yes:E:C:E;X:E|next2=Yes::C:;X:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B;X:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D;X:D|next2=Yes:F:C:F;X:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;X:;C:;X:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=X:open;C:A;X:A');
        Observer.Verify();
    end;

    // CLAIM: page X2 (page extension in app A's page, four header fields, OnOpenPage and OnAfterGetCurrRecord), TestPage opened with OpenView, filter on layer 0, applied before the Update: the validate log, the current row, First(), the rows and Next() are as the Expect lines state.
    [Test]
    procedure SP_X2_ExtOnOpenAndGetCurr_View_G0Before()
    begin
        CellsX2(true, 0);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C;X:C|cur=C|first=Yes:A:C:A;X:A|rows=A,C,E,|next=Yes:E:C:E;X:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E;X:E|cur=E|first=Yes:A:C:A;X:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C;X:C|cur=C|first=Yes:A:C:A;X:A|rows=A,C,E,|next=Yes:E:C:E;X:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B;X:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D;X:D|next2=Yes:F:C:F;X:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=X:open;C:A;X:A');
        Observer.Verify();
    end;

    // CLAIM: page X2 (page extension in app A's page, four header fields, OnOpenPage and OnAfterGetCurrRecord), TestPage opened with OpenEdit, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are as the Expect lines state.
    [Test]
    procedure SP_X2_ExtOnOpenAndGetCurr_Edit_G2Before()
    begin
        CellsX2(false, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C;X:C|cur=C|first=Yes:A:C:A;X:A|rows=A,C,E,,|next=Yes:E:C:E;X:E|next2=Yes::C:;X:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E;X:E|cur=E|first=Yes:A:C:A;X:A|rows=A,C,E,,|next=Yes::C:;X:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C;X:C|cur=C|first=Yes:A:C:A;X:A|rows=A,C,E,,|next=Yes:E:C:E;X:E|next2=Yes::C:;X:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B;X:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D;X:D|next2=Yes:F:C:F;X:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;X:;C:;X:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=X:open;C:A;X:A');
        Observer.Verify();
    end;

    // CLAIM: page X2 (page extension in app A's page, four header fields, OnOpenPage and OnAfterGetCurrRecord), TestPage opened with OpenView, filter on layer 2, applied before the Update: the validate log, the current row, First(), the rows and Next() are as the Expect lines state.
    [Test]
    procedure SP_X2_ExtOnOpenAndGetCurr_View_G2Before()
    begin
        CellsX2(true, 1);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C;X:C|cur=C|first=Yes:A:C:A;X:A|rows=A,C,E,|next=Yes:E:C:E;X:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E;X:E|cur=E|first=Yes:A:C:A;X:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C;X:C|cur=C|first=Yes:A:C:A;X:A|rows=A,C,E,|next=Yes:E:C:E;X:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B;X:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D;X:D|next2=Yes:F:C:F;X:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=X:open;C:A;X:A');
        Observer.Verify();
    end;

    // CLAIM: page X2 (page extension in app A's page, four header fields, OnOpenPage and OnAfterGetCurrRecord), TestPage opened with OpenEdit, filter on layer 0, applied after the Update: the validate log, the current row, First(), the rows and Next() are as the Expect lines state.
    [Test]
    procedure SP_X2_ExtOnOpenAndGetCurr_Edit_G0After()
    begin
        CellsX2(false, 2);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C;X:C|cur=C|first=Yes:A:C:A;X:A|rows=A,C,E,,|next=Yes:E:C:E;X:E|next2=Yes::C:;X:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E;X:E|cur=E|first=Yes:A:C:A;X:A|rows=A,C,E,,|next=Yes::C:;X:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C;X:C|cur=C|first=Yes:A:C:A;X:A|rows=A,C,E,,|next=Yes:E:C:E;X:E|next2=Yes::C:;X:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B;X:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D;X:D|next2=Yes:F:C:F;X:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9|;C:;X:;C:;X:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=X:open;C:A;X:A');
        Observer.Verify();
    end;

    // CLAIM: page X2 (page extension in app A's page, four header fields, OnOpenPage and OnAfterGetCurrRecord), TestPage opened with OpenView, filter on layer 0, applied after the Update: the validate log, the current row, First(), the rows and Next() are as the Expect lines state.
    [Test]
    procedure SP_X2_ExtOnOpenAndGetCurr_View_G0After()
    begin
        CellsX2(true, 2);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G1|;C:C;X:C|cur=C|first=Yes:A:C:A;X:A|rows=A,C,E,|next=Yes:E:C:E;X:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f G1|;C:E;X:E|cur=E|first=Yes:A:C:A;X:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f G1|;C:C;X:C|cur=C|first=Yes:A:C:A;X:A|rows=A,C,E,|next=Yes:E:C:E;X:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f G2|;C:B;X:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D;X:D|next2=Yes:F:C:F;X:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f G9||cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=X:open;C:A;X:A');
        Observer.Verify();
    end;

    // CLAIM: page X2 (page extension in app A's page, four header fields, OnOpenPage and OnAfterGetCurrRecord), TestPage opened with OpenEdit, filter on layer 2, applied after the Update: the validate log, the current row, First(), the rows and Next() are as the Expect lines state.
    [Test]
    procedure SP_X2_ExtOnOpenAndGetCurr_Edit_G2After()
    begin
        CellsX2(false, 3);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C;X:C|cur=C|first=Yes:A:C:A;X:A|rows=A,C,E,,|next=Yes:E:C:E;X:E|next2=Yes::C:;X:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E;X:E|cur=E|first=Yes:A:C:A;X:A|rows=A,C,E,,|next=Yes::C:;X:|next2=No::');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C;X:C|cur=C|first=Yes:A:C:A;X:A|rows=A,C,E,,|next=Yes:E:C:E;X:E|next2=Yes::C:;X:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B;X:B|cur=B|first=Yes:B:|rows=B,D,F,,|next=Yes:D:C:D;X:D|next2=Yes:F:C:F;X:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9;C:;X:;C:;X:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=X:open;C:A;X:A');
        Observer.Verify();
    end;

    // CLAIM: page X2 (page extension in app A's page, four header fields, OnOpenPage and OnAfterGetCurrRecord), TestPage opened with OpenView, filter on layer 2, applied after the Update: the validate log, the current row, First(), the rows and Next() are as the Expect lines state.
    [Test]
    procedure SP_X2_ExtOnOpenAndGetCurr_View_G2After()
    begin
        CellsX2(true, 3);
        Observer.Expect('B>G1', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G1;C:C;X:C|cur=C|first=Yes:A:C:A;X:A|rows=A,C,E,|next=Yes:E:C:E;X:E|next2=No:E:');
        Observer.Expect('F>G1', 'set=ok|log=A:start F;A:updated F;A:done F;A:f |G1;C:E;X:E|cur=E|first=Yes:A:C:A;X:A|rows=A,C,E,|next=No:E:|next2=No:E:');
        Observer.Expect('C>G1', 'set=ok|log=A:start C;A:updated C;A:done C;A:f |G1;C:C;X:C|cur=C|first=Yes:A:C:A;X:A|rows=A,C,E,|next=Yes:E:C:E;X:E|next2=No:E:');
        Observer.Expect('A>G2', 'set=ok|log=A:start A;A:updated A;A:done A;A:f |G2;C:B;X:B|cur=B|first=Yes:B:|rows=B,D,F,|next=Yes:D:C:D;X:D|next2=Yes:F:C:F;X:F');
        Observer.Expect('B>G9', 'set=ok|log=A:start B;A:updated B;A:done B;A:f |G9|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Expect('reopen', 'h=///|cur=A|log=X:open;C:A;X:A');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetX1(var Lst: TestPage "LT SP XA Base 1"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstX1(var Lst: TestPage "LT SP XA Base 1"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellX1(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP XA Base 1";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstX1(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetX1(Lst, Mode, GroupCode) then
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
        OpenLstX1(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetX1(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenX1(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP XA Base 1";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstX1(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsX1(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellX1(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellX1(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellX1(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellX1(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellX1(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenX1(ViewMode));
    end;

    [TryFunction]
    local procedure TrySetX2(var Lst: TestPage "LT SP XA Base 2"; Mode: Integer; Value: Code[20])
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

    local procedure OpenLstX2(var Lst: TestPage "LT SP XA Base 2"; ViewMode: Boolean)
    begin
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
    end;

    // One cell: two runs of the same move. Run 1 reads the validate log, the row the page stands on, First() with its log and every row;
    // run 2 reads Next twice from the row the page stands on.
    local procedure CellX2(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20]) Result: Text
    var
        Lst: TestPage "LT SP XA Base 2";
        Rows: Text;
        SetText: Text;
        Moved: Boolean;
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstX2(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        Log.Clear();
        if TrySetX2(Lst, Mode, GroupCode) then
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
        OpenLstX2(Lst, ViewMode);
        Lst.GoToKey(StartNo);
        if TrySetX2(Lst, Mode, GroupCode) then;
        ClearLastError();
        Log.Clear();
        Moved := Lst.Next();
        Result += '|next=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Moved := Lst.Next();
        Result += '|next2=' + Format(Moved) + ':' + Lst."No.".Value() + ':' + Log.Take();
        Lst.Close();
    end;

    // A fresh open after the cells: the header values and the row the page opens on.
    local procedure ReopenX2(ViewMode: Boolean) Result: Text
    var
        Lst: TestPage "LT SP XA Base 2";
    begin
        Log.SeedLines();
        Log.Clear();
        OpenLstX2(Lst, ViewMode);
        Result := 'h=' + Lst.FilterBeforeG0.Value() + '/' + Lst.FilterBeforeG2.Value() + '/' + Lst.FilterAfterG0.Value() + '/' + Lst.FilterAfterG2.Value() + '|cur=' + Lst."No.".Value() + '|log=' + Log.Take();
        Lst.Close();
    end;

    local procedure CellsX2(ViewMode: Boolean; Mode: Integer)
    begin
        Observer.Discard();
        Observer.Observe('B>G1', CellX2(ViewMode, Mode, 'B', 'G1'));
        Observer.Observe('F>G1', CellX2(ViewMode, Mode, 'F', 'G1'));
        Observer.Observe('C>G1', CellX2(ViewMode, Mode, 'C', 'G1'));
        Observer.Observe('A>G2', CellX2(ViewMode, Mode, 'A', 'G2'));
        Observer.Observe('B>G9', CellX2(ViewMode, Mode, 'B', 'G9'));
        Observer.Observe('reopen', ReopenX2(ViewMode));
    end;

}
