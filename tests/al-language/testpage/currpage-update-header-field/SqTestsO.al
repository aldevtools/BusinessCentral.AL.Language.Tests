// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// local object: the page shape is under test (page properties, header controls, a page extension), over a table with that shape.
// Probe: CurrPage.Update(false) from a header control's OnValidate on a list page shaped like the Base Application price lists (al-runner issue 6924).
// Object ids 64304 to 64338 (tables 64304, 64306, 64308, tableextension 64305, codeunits 64307 and 64334 to 64338, pages 64314 to 64318, pageextensions 64324 to 64327).
// BC versions: 27, 28, 29
// Measured (BC 28.5 standalone; the CI run of this file's pull request is the evidence for 27.5, 28.5 and 29.0): a List page with SaveValues, DataCaptionExpression,
//   OnInit, an OnOpenPage that calls its SetRecFilters procedure (which ends with CurrPage.Update(false)), two system parts, an action, own integration events and
//   Editable and Enabled expressions, over a table with a primary key of five fields. Two header controls set filters in filter group 0 on two primary-key
//   fields (Sales Type, Item No.). A last header control (of a page extension in variants A to D, of the page itself in variant O) saves the record, calls
//   SetRecFilters and sets one of six kinds of filters. Variants: A the extension sets Visible = true on a base control, B Editable = false, C no modify,
//   D no modify and no OnOpenPage trigger in the extension, O no extension. Filter kinds: OnlyValid (filter group 2, '..W' on Starting Date, a key field, and
//   ''|W..' on Ending Date, after the base procedure), KStart (only the Starting Date filter), KEnd (only the Ending Date filter), KGroup0 (both in filter
//   group 0), KBefore (both in group 2, before the base procedure), KPrice (group 2, Unit Price = 10). Scenarios: the first row of the item leaves, the last
//   row leaves, the row stays, no row stays, the one row stays, the control is set back to false, no filter control set before.
//   Under KStart the first row, one row of item I2 and the first row of the table stay; under KEnd the last row of item I1 stays and item I2 keeps its other row.
//   Each test asserts the trigger log (C = OnAfterGetCurrRecord, A = the OnValidate with the filters that stand), the row the page stands on after each
//   step, First(), the rows and Next() twice. Rows (Tag item type start end price): W0 I0 all -30 -20 5; X0 I1 customer -20 none 5; R1 I1 all -10 -5 5; R2 I1 all -3 none 10;
//   R3 I1 all -1 +5 10; R4 I1 all +5 none 5; Q1 I2 all -10 -5 5; Q2 I2 all +3 none 5; T1 I3 all -2 none 10 (dates as days from the work date).
// Not measured: Card, Worksheet and other page types; Update(true); a TestPage opened with OpenNew; page parts with a source table; two page extensions;
//   an extension of another app; other sort orders; BC versions before 27.

codeunit 64338 "LT SQ Prices O Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT SQ Log Mgt";

    // CLAIM: variant O, filter group 2, Starting Date '..W' and Ending Date ''|W..' after the base procedure, TestPage opened with OpenView, the page stands on the first row of item I1, which leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_OnlyValid_View_First()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 0, 'first'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xx--,g2=xx-;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,|next=Yes:R3:C:R3|next2=No:R3:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Starting Date '..W' and Ending Date ''|W..' after the base procedure, TestPage opened with OpenView, the page stands on the last row of item I1, which leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_OnlyValid_View_Last()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 0, 'last'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R4|set=ok|log=A:start R4;A:updated R4;A:done R4 g0=xx--,g2=xx-;C:R3|cur=R3|first=Yes:R2:C:R2|rows=R2,R3,|next=No:R3:|next2=No:R3:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Starting Date '..W' and Ending Date ''|W..' after the base procedure, TestPage opened with OpenView, the page stands on a row that stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_OnlyValid_View_Kept()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 0, 'kept'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R2|set=ok|log=A:start R2;A:updated R2;A:done R2 g0=xx--,g2=xx-;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,|next=Yes:R3:C:R3|next2=No:R3:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Starting Date '..W' and Ending Date ''|W..' after the base procedure, TestPage opened with OpenView, item I2: no row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_OnlyValid_View_Empty()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 0, 'empty'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=Q1:C:Q1|at=Q1|set=ok|log=A:start Q1;A:updated Q1;A:done Q1 g0=xx--,g2=xx-|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Starting Date '..W' and Ending Date ''|W..' after the base procedure, TestPage opened with OpenView, item I3: its one row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_OnlyValid_View_Single()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 0, 'single'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=T1:C:T1|at=T1|set=ok|log=A:start T1;A:updated T1;A:done T1 g0=xx--,g2=xx-;C:T1|cur=T1|first=Yes:T1:|rows=T1,|next=No:T1:|next2=No:T1:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Starting Date '..W' and Ending Date ''|W..' after the base procedure, TestPage opened with OpenView, as first, then the control is set back to false: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_OnlyValid_View_Off()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 0, 'off'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xx--,g2=xx-;C:R2|cur=R2|off=R2:A:start R2;A:updated R2;A:done R2 g0=xx--,g2=---;C:R2|first=Yes:R1:C:R1|rows=R1,R2,R3,R4,|next=Yes:R3:C:R3|next2=Yes:R4:C:R4');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Starting Date '..W' and Ending Date ''|W..' after the base procedure, TestPage opened with OpenView, no filter control set before: the first row of the table leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_OnlyValid_View_Nofilt()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 0, 'nofilt'));
        Observer.Expect('cell', 'open=W0:C:W0|at=W0|set=ok|log=A:start W0;A:updated W0;A:done W0 g0=----,g2=xx-;C:X0|cur=X0|first=Yes:X0:|rows=X0,R2,R3,T1,|next=Yes:R2:C:R2|next2=Yes:R3:C:R3');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Starting Date '..W' and Ending Date ''|W..' after the base procedure, TestPage opened with OpenEdit, the page stands on the first row of item I1, which leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_OnlyValid_Edit_First()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 0, 'first'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xx--,g2=xx-;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,,|next=Yes:R3:C:R3|next2=Yes::C:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Starting Date '..W' and Ending Date ''|W..' after the base procedure, TestPage opened with OpenEdit, the page stands on the last row of item I1, which leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_OnlyValid_Edit_Last()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 0, 'last'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R4|set=ok|log=A:start R4;A:updated R4;A:done R4 g0=xx--,g2=xx-;C:R3|cur=R3|first=Yes:R2:C:R2|rows=R2,R3,,|next=Yes::C:|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Starting Date '..W' and Ending Date ''|W..' after the base procedure, TestPage opened with OpenEdit, the page stands on a row that stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_OnlyValid_Edit_Kept()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 0, 'kept'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R2|set=ok|log=A:start R2;A:updated R2;A:done R2 g0=xx--,g2=xx-;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,,|next=Yes:R3:C:R3|next2=Yes::C:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Starting Date '..W' and Ending Date ''|W..' after the base procedure, TestPage opened with OpenEdit, item I2: no row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_OnlyValid_Edit_Empty()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 0, 'empty'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=Q1:C:Q1|at=Q1|set=ok|log=A:start Q1;A:updated Q1;A:done Q1 g0=xx--,g2=xx-;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Starting Date '..W' and Ending Date ''|W..' after the base procedure, TestPage opened with OpenEdit, item I3: its one row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_OnlyValid_Edit_Single()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 0, 'single'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=T1:C:T1|at=T1|set=ok|log=A:start T1;A:updated T1;A:done T1 g0=xx--,g2=xx-;C:T1|cur=T1|first=Yes:T1:|rows=T1,,|next=Yes::C:|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Starting Date '..W' and Ending Date ''|W..' after the base procedure, TestPage opened with OpenEdit, as first, then the control is set back to false: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_OnlyValid_Edit_Off()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 0, 'off'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xx--,g2=xx-;C:R2|cur=R2|off=R2:A:start R2;A:updated R2;A:done R2 g0=xx--,g2=---;C:R2|first=Yes:R1:C:R1|rows=R1,R2,R3,R4,,|next=Yes:R3:C:R3|next2=Yes:R4:C:R4');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Starting Date '..W' and Ending Date ''|W..' after the base procedure, TestPage opened with OpenEdit, no filter control set before: the first row of the table leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_OnlyValid_Edit_Nofilt()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 0, 'nofilt'));
        Observer.Expect('cell', 'open=W0:C:W0|at=W0|set=ok|log=A:start W0;A:updated W0;A:done W0 g0=----,g2=xx-;C:X0|cur=X0|first=Yes:X0:|rows=X0,R2,R3,T1,,|next=Yes:R2:C:R2|next2=Yes:R3:C:R3');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Starting Date '..W' (a primary key field) after the base procedure, TestPage opened with OpenView, the page stands on the first row of item I1, which stays under this filter: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KStart_View_FirstStays()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 1, 'first'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xx--,g2=x--;C:R1|cur=R1|first=Yes:R1:|rows=R1,R2,R3,|next=Yes:R2:C:R2|next2=Yes:R3:C:R3');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Starting Date '..W' (a primary key field) after the base procedure, TestPage opened with OpenView, the page stands on the last row of item I1, which leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KStart_View_Last()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 1, 'last'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R4|set=ok|log=A:start R4;A:updated R4;A:done R4 g0=xx--,g2=x--;C:R3|cur=R3|first=Yes:R1:C:R1|rows=R1,R2,R3,|next=No:R3:|next2=No:R3:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Starting Date '..W' (a primary key field) after the base procedure, TestPage opened with OpenView, the page stands on a row that stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KStart_View_Kept()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 1, 'kept'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R2|set=ok|log=A:start R2;A:updated R2;A:done R2 g0=xx--,g2=x--;C:R2|cur=R2|first=Yes:R1:C:R1|rows=R1,R2,R3,|next=Yes:R3:C:R3|next2=No:R3:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Starting Date '..W' (a primary key field) after the base procedure, TestPage opened with OpenView, item I2: one of its rows stays under this filter: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KStart_View_ItemTwoStays()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 1, 'empty'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=Q1:C:Q1|at=Q1|set=ok|log=A:start Q1;A:updated Q1;A:done Q1 g0=xx--,g2=x--;C:Q1|cur=Q1|first=Yes:Q1:|rows=Q1,|next=No:Q1:|next2=No:Q1:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Starting Date '..W' (a primary key field) after the base procedure, TestPage opened with OpenView, item I3: its one row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KStart_View_Single()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 1, 'single'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=T1:C:T1|at=T1|set=ok|log=A:start T1;A:updated T1;A:done T1 g0=xx--,g2=x--;C:T1|cur=T1|first=Yes:T1:|rows=T1,|next=No:T1:|next2=No:T1:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Starting Date '..W' (a primary key field) after the base procedure, TestPage opened with OpenView, as first, then the control is set back to false: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KStart_View_Off()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 1, 'off'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xx--,g2=x--;C:R1|cur=R1|off=R1:A:start R1;A:updated R1;A:done R1 g0=xx--,g2=---;C:R1|first=Yes:R1:|rows=R1,R2,R3,R4,|next=Yes:R2:C:R2|next2=Yes:R3:C:R3');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Starting Date '..W' (a primary key field) after the base procedure, TestPage opened with OpenView, no filter control set before: the first row of the table stays under this filter: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KStart_View_Nofilt()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 1, 'nofilt'));
        Observer.Expect('cell', 'open=W0:C:W0|at=W0|set=ok|log=A:start W0;A:updated W0;A:done W0 g0=----,g2=x--;C:W0|cur=W0|first=Yes:W0:|rows=W0,X0,R1,R2,R3,Q1,T1,|next=Yes:X0:C:X0|next2=Yes:R1:C:R1');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Starting Date '..W' (a primary key field) after the base procedure, TestPage opened with OpenEdit, the page stands on the first row of item I1, which stays under this filter: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KStart_Edit_FirstStays()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 1, 'first'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xx--,g2=x--;C:R1|cur=R1|first=Yes:R1:|rows=R1,R2,R3,,|next=Yes:R2:C:R2|next2=Yes:R3:C:R3');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Starting Date '..W' (a primary key field) after the base procedure, TestPage opened with OpenEdit, the page stands on the last row of item I1, which leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KStart_Edit_Last()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 1, 'last'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R4|set=ok|log=A:start R4;A:updated R4;A:done R4 g0=xx--,g2=x--;C:R3|cur=R3|first=Yes:R1:C:R1|rows=R1,R2,R3,,|next=Yes::C:|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Starting Date '..W' (a primary key field) after the base procedure, TestPage opened with OpenEdit, the page stands on a row that stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KStart_Edit_Kept()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 1, 'kept'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R2|set=ok|log=A:start R2;A:updated R2;A:done R2 g0=xx--,g2=x--;C:R2|cur=R2|first=Yes:R1:C:R1|rows=R1,R2,R3,,|next=Yes:R3:C:R3|next2=Yes::C:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Starting Date '..W' (a primary key field) after the base procedure, TestPage opened with OpenEdit, item I2: one of its rows stays under this filter: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KStart_Edit_ItemTwoStays()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 1, 'empty'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=Q1:C:Q1|at=Q1|set=ok|log=A:start Q1;A:updated Q1;A:done Q1 g0=xx--,g2=x--;C:Q1|cur=Q1|first=Yes:Q1:|rows=Q1,,|next=Yes::C:|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Starting Date '..W' (a primary key field) after the base procedure, TestPage opened with OpenEdit, item I3: its one row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KStart_Edit_Single()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 1, 'single'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=T1:C:T1|at=T1|set=ok|log=A:start T1;A:updated T1;A:done T1 g0=xx--,g2=x--;C:T1|cur=T1|first=Yes:T1:|rows=T1,,|next=Yes::C:|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Starting Date '..W' (a primary key field) after the base procedure, TestPage opened with OpenEdit, as first, then the control is set back to false: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KStart_Edit_Off()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 1, 'off'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xx--,g2=x--;C:R1|cur=R1|off=R1:A:start R1;A:updated R1;A:done R1 g0=xx--,g2=---;C:R1|first=Yes:R1:|rows=R1,R2,R3,R4,,|next=Yes:R2:C:R2|next2=Yes:R3:C:R3');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Starting Date '..W' (a primary key field) after the base procedure, TestPage opened with OpenEdit, no filter control set before: the first row of the table stays under this filter: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KStart_Edit_Nofilt()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 1, 'nofilt'));
        Observer.Expect('cell', 'open=W0:C:W0|at=W0|set=ok|log=A:start W0;A:updated W0;A:done W0 g0=----,g2=x--;C:W0|cur=W0|first=Yes:W0:|rows=W0,X0,R1,R2,R3,Q1,T1,,|next=Yes:X0:C:X0|next2=Yes:R1:C:R1');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Ending Date ''|W..' (not a key field) after the base procedure, TestPage opened with OpenView, the page stands on the first row of item I1, which leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KEnd_View_First()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 2, 'first'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xx--,g2=-x-;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,R4,|next=Yes:R3:C:R3|next2=Yes:R4:C:R4');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Ending Date ''|W..' (not a key field) after the base procedure, TestPage opened with OpenView, the page stands on the last row of item I1, which stays under this filter: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KEnd_View_LastStays()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 2, 'last'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R4|set=ok|log=A:start R4;A:updated R4;A:done R4 g0=xx--,g2=-x-;C:R4|cur=R4|first=Yes:R2:C:R2|rows=R2,R3,R4,|next=No:R4:|next2=No:R4:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Ending Date ''|W..' (not a key field) after the base procedure, TestPage opened with OpenView, the page stands on a row that stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KEnd_View_Kept()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 2, 'kept'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R2|set=ok|log=A:start R2;A:updated R2;A:done R2 g0=xx--,g2=-x-;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,R4,|next=Yes:R3:C:R3|next2=Yes:R4:C:R4');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Ending Date ''|W..' (not a key field) after the base procedure, TestPage opened with OpenView, item I2: the row the page stands on leaves and its other row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KEnd_View_ItemTwoOtherStays()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 2, 'empty'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=Q1:C:Q1|at=Q1|set=ok|log=A:start Q1;A:updated Q1;A:done Q1 g0=xx--,g2=-x-;C:Q2|cur=Q2|first=Yes:Q2:|rows=Q2,|next=No:Q2:|next2=No:Q2:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Ending Date ''|W..' (not a key field) after the base procedure, TestPage opened with OpenView, item I3: its one row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KEnd_View_Single()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 2, 'single'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=T1:C:T1|at=T1|set=ok|log=A:start T1;A:updated T1;A:done T1 g0=xx--,g2=-x-;C:T1|cur=T1|first=Yes:T1:|rows=T1,|next=No:T1:|next2=No:T1:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Ending Date ''|W..' (not a key field) after the base procedure, TestPage opened with OpenView, as first, then the control is set back to false: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KEnd_View_Off()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 2, 'off'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xx--,g2=-x-;C:R2|cur=R2|off=R2:A:start R2;A:updated R2;A:done R2 g0=xx--,g2=---;C:R2|first=Yes:R1:C:R1|rows=R1,R2,R3,R4,|next=Yes:R3:C:R3|next2=Yes:R4:C:R4');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Ending Date ''|W..' (not a key field) after the base procedure, TestPage opened with OpenView, no filter control set before: the first row of the table leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KEnd_View_Nofilt()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 2, 'nofilt'));
        Observer.Expect('cell', 'open=W0:C:W0|at=W0|set=ok|log=A:start W0;A:updated W0;A:done W0 g0=----,g2=-x-;C:X0|cur=X0|first=Yes:X0:|rows=X0,R2,R3,R4,Q2,T1,|next=Yes:R2:C:R2|next2=Yes:R3:C:R3');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Ending Date ''|W..' (not a key field) after the base procedure, TestPage opened with OpenEdit, the page stands on the first row of item I1, which leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KEnd_Edit_First()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 2, 'first'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xx--,g2=-x-;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,R4,,|next=Yes:R3:C:R3|next2=Yes:R4:C:R4');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Ending Date ''|W..' (not a key field) after the base procedure, TestPage opened with OpenEdit, the page stands on the last row of item I1, which stays under this filter: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KEnd_Edit_LastStays()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 2, 'last'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R4|set=ok|log=A:start R4;A:updated R4;A:done R4 g0=xx--,g2=-x-;C:R4|cur=R4|first=Yes:R2:C:R2|rows=R2,R3,R4,,|next=Yes::C:|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Ending Date ''|W..' (not a key field) after the base procedure, TestPage opened with OpenEdit, the page stands on a row that stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KEnd_Edit_Kept()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 2, 'kept'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R2|set=ok|log=A:start R2;A:updated R2;A:done R2 g0=xx--,g2=-x-;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,R4,,|next=Yes:R3:C:R3|next2=Yes:R4:C:R4');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Ending Date ''|W..' (not a key field) after the base procedure, TestPage opened with OpenEdit, item I2: the row the page stands on leaves and its other row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KEnd_Edit_ItemTwoOtherStays()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 2, 'empty'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=Q1:C:Q1|at=Q1|set=ok|log=A:start Q1;A:updated Q1;A:done Q1 g0=xx--,g2=-x-;C:Q2|cur=Q2|first=Yes:Q2:|rows=Q2,,|next=Yes::C:|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Ending Date ''|W..' (not a key field) after the base procedure, TestPage opened with OpenEdit, item I3: its one row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KEnd_Edit_Single()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 2, 'single'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=T1:C:T1|at=T1|set=ok|log=A:start T1;A:updated T1;A:done T1 g0=xx--,g2=-x-;C:T1|cur=T1|first=Yes:T1:|rows=T1,,|next=Yes::C:|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Ending Date ''|W..' (not a key field) after the base procedure, TestPage opened with OpenEdit, as first, then the control is set back to false: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KEnd_Edit_Off()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 2, 'off'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xx--,g2=-x-;C:R2|cur=R2|off=R2:A:start R2;A:updated R2;A:done R2 g0=xx--,g2=---;C:R2|first=Yes:R1:C:R1|rows=R1,R2,R3,R4,,|next=Yes:R3:C:R3|next2=Yes:R4:C:R4');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, only Ending Date ''|W..' (not a key field) after the base procedure, TestPage opened with OpenEdit, no filter control set before: the first row of the table leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KEnd_Edit_Nofilt()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 2, 'nofilt'));
        Observer.Expect('cell', 'open=W0:C:W0|at=W0|set=ok|log=A:start W0;A:updated W0;A:done W0 g0=----,g2=-x-;C:X0|cur=X0|first=Yes:X0:|rows=X0,R2,R3,R4,Q2,T1,,|next=Yes:R2:C:R2|next2=Yes:R3:C:R3');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 0, both date filters after the base procedure, TestPage opened with OpenView, the page stands on the first row of item I1, which leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KGroup0_View_First()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 3, 'first'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xxxx,g2=---;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,|next=Yes:R3:C:R3|next2=No:R3:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 0, both date filters after the base procedure, TestPage opened with OpenView, the page stands on the last row of item I1, which leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KGroup0_View_Last()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 3, 'last'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R4|set=ok|log=A:start R4;A:updated R4;A:done R4 g0=xxxx,g2=---;C:R3|cur=R3|first=Yes:R2:C:R2|rows=R2,R3,|next=No:R3:|next2=No:R3:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 0, both date filters after the base procedure, TestPage opened with OpenView, the page stands on a row that stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KGroup0_View_Kept()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 3, 'kept'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R2|set=ok|log=A:start R2;A:updated R2;A:done R2 g0=xxxx,g2=---;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,|next=Yes:R3:C:R3|next2=No:R3:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 0, both date filters after the base procedure, TestPage opened with OpenView, item I2: no row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KGroup0_View_Empty()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 3, 'empty'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=Q1:C:Q1|at=Q1|set=ok|log=A:start Q1;A:updated Q1;A:done Q1 g0=xxxx,g2=---|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 0, both date filters after the base procedure, TestPage opened with OpenView, item I3: its one row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KGroup0_View_Single()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 3, 'single'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=T1:C:T1|at=T1|set=ok|log=A:start T1;A:updated T1;A:done T1 g0=xxxx,g2=---;C:T1|cur=T1|first=Yes:T1:|rows=T1,|next=No:T1:|next2=No:T1:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 0, both date filters after the base procedure, TestPage opened with OpenView, as first, then the control is set back to false: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KGroup0_View_Off()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 3, 'off'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xxxx,g2=---;C:R2|cur=R2|off=R2:A:start R2;A:updated R2;A:done R2 g0=xx--,g2=---;C:R2|first=Yes:R1:C:R1|rows=R1,R2,R3,R4,|next=Yes:R3:C:R3|next2=Yes:R4:C:R4');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 0, both date filters after the base procedure, TestPage opened with OpenView, no filter control set before: the first row of the table leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KGroup0_View_Nofilt()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 3, 'nofilt'));
        Observer.Expect('cell', 'open=W0:C:W0|at=W0|set=ok|log=A:start W0;A:updated W0;A:done W0 g0=--xx,g2=---;C:X0|cur=X0|first=Yes:X0:|rows=X0,R2,R3,T1,|next=Yes:R2:C:R2|next2=Yes:R3:C:R3');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 0, both date filters after the base procedure, TestPage opened with OpenEdit, the page stands on the first row of item I1, which leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KGroup0_Edit_First()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 3, 'first'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xxxx,g2=---;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,,|next=Yes:R3:C:R3|next2=Yes::C:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 0, both date filters after the base procedure, TestPage opened with OpenEdit, the page stands on the last row of item I1, which leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KGroup0_Edit_Last()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 3, 'last'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R4|set=ok|log=A:start R4;A:updated R4;A:done R4 g0=xxxx,g2=---;C:R3|cur=R3|first=Yes:R2:C:R2|rows=R2,R3,,|next=Yes::C:|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 0, both date filters after the base procedure, TestPage opened with OpenEdit, the page stands on a row that stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KGroup0_Edit_Kept()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 3, 'kept'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R2|set=ok|log=A:start R2;A:updated R2;A:done R2 g0=xxxx,g2=---;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,,|next=Yes:R3:C:R3|next2=Yes::C:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 0, both date filters after the base procedure, TestPage opened with OpenEdit, item I2: no row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KGroup0_Edit_Empty()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 3, 'empty'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=Q1:C:Q1|at=Q1|set=ok|log=A:start Q1;A:updated Q1;A:done Q1 g0=xxxx,g2=---;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 0, both date filters after the base procedure, TestPage opened with OpenEdit, item I3: its one row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KGroup0_Edit_Single()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 3, 'single'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=T1:C:T1|at=T1|set=ok|log=A:start T1;A:updated T1;A:done T1 g0=xxxx,g2=---;C:T1|cur=T1|first=Yes:T1:|rows=T1,,|next=Yes::C:|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 0, both date filters after the base procedure, TestPage opened with OpenEdit, as first, then the control is set back to false: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KGroup0_Edit_Off()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 3, 'off'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xxxx,g2=---;C:R2|cur=R2|off=R2:A:start R2;A:updated R2;A:done R2 g0=xx--,g2=---;C:R2|first=Yes:R1:C:R1|rows=R1,R2,R3,R4,,|next=Yes:R3:C:R3|next2=Yes:R4:C:R4');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 0, both date filters after the base procedure, TestPage opened with OpenEdit, no filter control set before: the first row of the table leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KGroup0_Edit_Nofilt()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 3, 'nofilt'));
        Observer.Expect('cell', 'open=W0:C:W0|at=W0|set=ok|log=A:start W0;A:updated W0;A:done W0 g0=--xx,g2=---;C:X0|cur=X0|first=Yes:X0:|rows=X0,R2,R3,T1,,|next=Yes:R2:C:R2|next2=Yes:R3:C:R3');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, both date filters before the base procedure, TestPage opened with OpenView, the page stands on the first row of item I1, which leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KBefore_View_First()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 4, 'first'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xx--,g2=xx-;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,|next=Yes:R3:C:R3|next2=No:R3:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, both date filters before the base procedure, TestPage opened with OpenView, the page stands on the last row of item I1, which leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KBefore_View_Last()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 4, 'last'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R4|set=ok|log=A:start R4;A:updated R4;A:done R4 g0=xx--,g2=xx-;C:R3|cur=R3|first=Yes:R2:C:R2|rows=R2,R3,|next=No:R3:|next2=No:R3:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, both date filters before the base procedure, TestPage opened with OpenView, the page stands on a row that stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KBefore_View_Kept()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 4, 'kept'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R2|set=ok|log=A:start R2;A:updated R2;A:done R2 g0=xx--,g2=xx-;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,|next=Yes:R3:C:R3|next2=No:R3:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, both date filters before the base procedure, TestPage opened with OpenView, item I2: no row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KBefore_View_Empty()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 4, 'empty'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=Q1:C:Q1|at=Q1|set=ok|log=A:start Q1;A:updated Q1;A:done Q1 g0=xx--,g2=xx-|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, both date filters before the base procedure, TestPage opened with OpenView, item I3: its one row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KBefore_View_Single()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 4, 'single'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=T1:C:T1|at=T1|set=ok|log=A:start T1;A:updated T1;A:done T1 g0=xx--,g2=xx-;C:T1|cur=T1|first=Yes:T1:|rows=T1,|next=No:T1:|next2=No:T1:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, both date filters before the base procedure, TestPage opened with OpenView, as first, then the control is set back to false: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KBefore_View_Off()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 4, 'off'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xx--,g2=xx-;C:R2|cur=R2|off=R2:A:start R2;A:updated R2;A:done R2 g0=xx--,g2=---;C:R2|first=Yes:R1:C:R1|rows=R1,R2,R3,R4,|next=Yes:R3:C:R3|next2=Yes:R4:C:R4');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, both date filters before the base procedure, TestPage opened with OpenView, no filter control set before: the first row of the table leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KBefore_View_Nofilt()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 4, 'nofilt'));
        Observer.Expect('cell', 'open=W0:C:W0|at=W0|set=ok|log=A:start W0;A:updated W0;A:done W0 g0=----,g2=xx-;C:X0|cur=X0|first=Yes:X0:|rows=X0,R2,R3,T1,|next=Yes:R2:C:R2|next2=Yes:R3:C:R3');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, both date filters before the base procedure, TestPage opened with OpenEdit, the page stands on the first row of item I1, which leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KBefore_Edit_First()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 4, 'first'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xx--,g2=xx-;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,,|next=Yes:R3:C:R3|next2=Yes::C:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, both date filters before the base procedure, TestPage opened with OpenEdit, the page stands on the last row of item I1, which leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KBefore_Edit_Last()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 4, 'last'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R4|set=ok|log=A:start R4;A:updated R4;A:done R4 g0=xx--,g2=xx-;C:R3|cur=R3|first=Yes:R2:C:R2|rows=R2,R3,,|next=Yes::C:|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, both date filters before the base procedure, TestPage opened with OpenEdit, the page stands on a row that stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KBefore_Edit_Kept()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 4, 'kept'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R2|set=ok|log=A:start R2;A:updated R2;A:done R2 g0=xx--,g2=xx-;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,,|next=Yes:R3:C:R3|next2=Yes::C:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, both date filters before the base procedure, TestPage opened with OpenEdit, item I2: no row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KBefore_Edit_Empty()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 4, 'empty'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=Q1:C:Q1|at=Q1|set=ok|log=A:start Q1;A:updated Q1;A:done Q1 g0=xx--,g2=xx-;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, both date filters before the base procedure, TestPage opened with OpenEdit, item I3: its one row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KBefore_Edit_Single()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 4, 'single'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=T1:C:T1|at=T1|set=ok|log=A:start T1;A:updated T1;A:done T1 g0=xx--,g2=xx-;C:T1|cur=T1|first=Yes:T1:|rows=T1,,|next=Yes::C:|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, both date filters before the base procedure, TestPage opened with OpenEdit, as first, then the control is set back to false: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KBefore_Edit_Off()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 4, 'off'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xx--,g2=xx-;C:R2|cur=R2|off=R2:A:start R2;A:updated R2;A:done R2 g0=xx--,g2=---;C:R2|first=Yes:R1:C:R1|rows=R1,R2,R3,R4,,|next=Yes:R3:C:R3|next2=Yes:R4:C:R4');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, both date filters before the base procedure, TestPage opened with OpenEdit, no filter control set before: the first row of the table leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KBefore_Edit_Nofilt()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 4, 'nofilt'));
        Observer.Expect('cell', 'open=W0:C:W0|at=W0|set=ok|log=A:start W0;A:updated W0;A:done W0 g0=----,g2=xx-;C:X0|cur=X0|first=Yes:X0:|rows=X0,R2,R3,T1,,|next=Yes:R2:C:R2|next2=Yes:R3:C:R3');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Unit Price = 10 (one value, not a key field) after the base procedure, TestPage opened with OpenView, the page stands on the first row of item I1, which leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KPrice_View_First()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 5, 'first'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xx--,g2=--x;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,|next=Yes:R3:C:R3|next2=No:R3:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Unit Price = 10 (one value, not a key field) after the base procedure, TestPage opened with OpenView, the page stands on the last row of item I1, which leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KPrice_View_Last()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 5, 'last'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R4|set=ok|log=A:start R4;A:updated R4;A:done R4 g0=xx--,g2=--x;C:R3|cur=R3|first=Yes:R2:C:R2|rows=R2,R3,|next=No:R3:|next2=No:R3:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Unit Price = 10 (one value, not a key field) after the base procedure, TestPage opened with OpenView, the page stands on a row that stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KPrice_View_Kept()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 5, 'kept'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R2|set=ok|log=A:start R2;A:updated R2;A:done R2 g0=xx--,g2=--x;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,|next=Yes:R3:C:R3|next2=No:R3:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Unit Price = 10 (one value, not a key field) after the base procedure, TestPage opened with OpenView, item I2: no row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KPrice_View_Empty()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 5, 'empty'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=Q1:C:Q1|at=Q1|set=ok|log=A:start Q1;A:updated Q1;A:done Q1 g0=xx--,g2=--x|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Unit Price = 10 (one value, not a key field) after the base procedure, TestPage opened with OpenView, item I3: its one row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KPrice_View_Single()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 5, 'single'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=T1:C:T1|at=T1|set=ok|log=A:start T1;A:updated T1;A:done T1 g0=xx--,g2=--x;C:T1|cur=T1|first=Yes:T1:|rows=T1,|next=No:T1:|next2=No:T1:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Unit Price = 10 (one value, not a key field) after the base procedure, TestPage opened with OpenView, as first, then the control is set back to false: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KPrice_View_Off()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 5, 'off'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xx--,g2=--x;C:R2|cur=R2|off=R2:A:start R2;A:updated R2;A:done R2 g0=xx--,g2=---;C:R2|first=Yes:R1:C:R1|rows=R1,R2,R3,R4,|next=Yes:R3:C:R3|next2=Yes:R4:C:R4');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Unit Price = 10 (one value, not a key field) after the base procedure, TestPage opened with OpenView, no filter control set before: the first row of the table leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KPrice_View_Nofilt()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(true, 5, 'nofilt'));
        Observer.Expect('cell', 'open=W0:C:W0|at=W0|set=ok|log=A:start W0;A:updated W0;A:done W0 g0=----,g2=--x;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,T1,|next=Yes:R3:C:R3|next2=Yes:T1:C:T1');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Unit Price = 10 (one value, not a key field) after the base procedure, TestPage opened with OpenEdit, the page stands on the first row of item I1, which leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KPrice_Edit_First()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 5, 'first'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xx--,g2=--x;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,,|next=Yes:R3:C:R3|next2=Yes::C:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Unit Price = 10 (one value, not a key field) after the base procedure, TestPage opened with OpenEdit, the page stands on the last row of item I1, which leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KPrice_Edit_Last()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 5, 'last'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R4|set=ok|log=A:start R4;A:updated R4;A:done R4 g0=xx--,g2=--x;C:R3|cur=R3|first=Yes:R2:C:R2|rows=R2,R3,,|next=Yes::C:|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Unit Price = 10 (one value, not a key field) after the base procedure, TestPage opened with OpenEdit, the page stands on a row that stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KPrice_Edit_Kept()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 5, 'kept'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R2|set=ok|log=A:start R2;A:updated R2;A:done R2 g0=xx--,g2=--x;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,,|next=Yes:R3:C:R3|next2=Yes::C:');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Unit Price = 10 (one value, not a key field) after the base procedure, TestPage opened with OpenEdit, item I2: no row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KPrice_Edit_Empty()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 5, 'empty'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=Q1:C:Q1|at=Q1|set=ok|log=A:start Q1;A:updated Q1;A:done Q1 g0=xx--,g2=--x;C:;C:|cur=|first=No::|rows=|next=No::|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Unit Price = 10 (one value, not a key field) after the base procedure, TestPage opened with OpenEdit, item I3: its one row stays: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KPrice_Edit_Single()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 5, 'single'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=T1:C:T1|at=T1|set=ok|log=A:start T1;A:updated T1;A:done T1 g0=xx--,g2=--x;C:T1|cur=T1|first=Yes:T1:|rows=T1,,|next=Yes::C:|next2=No::');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Unit Price = 10 (one value, not a key field) after the base procedure, TestPage opened with OpenEdit, as first, then the control is set back to false: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KPrice_Edit_Off()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 5, 'off'));
        Observer.Expect('cell', 'open=W0:C:W0|type=W0:C:W0|item=R1:C:R1|at=R1|set=ok|log=A:start R1;A:updated R1;A:done R1 g0=xx--,g2=--x;C:R2|cur=R2|off=R2:A:start R2;A:updated R2;A:done R2 g0=xx--,g2=---;C:R2|first=Yes:R1:C:R1|rows=R1,R2,R3,R4,,|next=Yes:R3:C:R3|next2=Yes:R4:C:R4');
        Observer.Verify();
    end;

    // CLAIM: variant O, filter group 2, Unit Price = 10 (one value, not a key field) after the base procedure, TestPage opened with OpenEdit, no filter control set before: the first row of the table leaves: the logs, the rows the page stands on, First(), the rows and Next() are as the Expect line states.
    [Test]
    procedure SQ_O_KPrice_Edit_Nofilt()
    begin
        Observer.Discard();
        Observer.Observe('cell', CellO(false, 5, 'nofilt'));
        Observer.Expect('cell', 'open=W0:C:W0|at=W0|set=ok|log=A:start W0;A:updated W0;A:done W0 g0=----,g2=--x;C:R2|cur=R2|first=Yes:R2:|rows=R2,R3,T1,,|next=Yes:R3:C:R3|next2=Yes:T1:C:T1');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetO(var P: TestPage "LT SQ Prices O"; Kind: Integer; Active: Boolean)
    begin
        case Kind of
            0:
                P.OnlyValid.SetValue(Active);
            1:
                P.KStart.SetValue(Active);
            2:
                P.KEnd.SetValue(Active);
            3:
                P.KGroup0.SetValue(Active);
            4:
                P.KBefore.SetValue(Active);
            5:
                P.KPrice.SetValue(Active);
        end;
    end;

    local procedure OpenO(var P: TestPage "LT SQ Prices O"; ViewMode: Boolean)
    begin
        if ViewMode then
            P.OpenView()
        else
            P.OpenEdit();
    end;

    // SaveValues keeps the header values between opens: every run starts from a page whose saved values are all off.
    local procedure ResetO()
    var
        P: TestPage "LT SQ Prices O";
    begin
        P.OpenEdit();
        P.SalesTypeFilter.SetValue(4);
        P.ItemNoFilterCtrl.SetValue('');
        P.OnlyValid.SetValue(false);
        P.KStart.SetValue(false);
        P.KEnd.SetValue(false);
        P.KGroup0.SetValue(false);
        P.KBefore.SetValue(false);
        P.KPrice.SetValue(false);
        P.Close();
    end;

    local procedure PrepO(var P: TestPage "LT SQ Prices O"; ViewMode: Boolean; Kind: Integer; Scen: Text) Result: Text
    var
        SetText: Text;
    begin
        Log.Seed();
        ResetO();
        Log.Clear();
        OpenO(P, ViewMode);
        Result := 'open=' + P.Tag.Value() + ':' + Log.Take();
        if Scen <> 'nofilt' then begin
            P.SalesTypeFilter.SetValue(2);
            Result += '|type=' + P.Tag.Value() + ':' + Log.Take();
            case Scen of
                'empty':
                    P.ItemNoFilterCtrl.SetValue('I2');
                'single':
                    P.ItemNoFilterCtrl.SetValue('I3');
                else
                    P.ItemNoFilterCtrl.SetValue('I1');
            end;
            Result += '|item=' + P.Tag.Value() + ':' + Log.Take();
        end;
        case Scen of
            'last':
                P.Last();
            'kept':
                P.Next();
        end;
        Result += '|at=' + P.Tag.Value();
        Log.Clear();
        if TrySetO(P, Kind, true) then
            SetText := 'ok'
        else
            SetText := GetLastErrorText();
        ClearLastError();
        Result += '|set=' + SetText + '|log=' + Log.Take() + '|cur=' + P.Tag.Value();
        if Scen = 'off' then begin
            if TrySetO(P, Kind, false) then;
            ClearLastError();
            Result += '|off=' + P.Tag.Value() + ':' + Log.Take();
        end;
    end;

    // One cell: two runs of the same steps. Run 1 reads First() with its log and every row; run 2 reads Next twice from the row the page stands on.
    local procedure CellO(ViewMode: Boolean; Kind: Integer; Scen: Text) Result: Text
    var
        P: TestPage "LT SQ Prices O";
        P2: TestPage "LT SQ Prices O";
        Rows: Text;
        Moved: Boolean;
    begin
        Result := PrepO(P, ViewMode, Kind, Scen);
        Moved := P.First();
        Result += '|first=' + Format(Moved) + ':' + P.Tag.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Rows += P.Tag.Value() + ',';
            until not P.Next();
        Result += '|rows=' + Rows;
        P.Close();

        PrepO(P2, ViewMode, Kind, Scen);
        Log.Clear();
        Moved := P2.Next();
        Result += '|next=' + Format(Moved) + ':' + P2.Tag.Value() + ':' + Log.Take();
        Moved := P2.Next();
        Result += '|next2=' + Format(Moved) + ':' + P2.Tag.Value() + ':' + Log.Take();
        P2.Close();
    end;
}
