// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 67493, pages 67494 and 67495
//
// Row counts of a TestPage filter, key and order on a ListPart over a temporary table whose host page has NO source table (from
// an al-runner issue, #11239; follows NoSrcHostPartFilter.al).
// Every test: the Build action fills the part with WHEEL and SADDLE, a filter on 'SADDLE' is set and looked at, a second
// action refills the part (ending in CurrPage.Update(false)), then a filter is set on "Component No.", in the key and order
// cells SetCurrentKey("Component No.") or Ascending(false) follows the cleared filter, and the part is looked at. A look is
// First and the value shown, then Next and the value shown until Next answers No.
// Rule: one blank row after the last matching row, none when no row matches.
// Result: the same values through OpenEdit and OpenView, on BC 27.5, 28.5 and 29.0 (CI), no version guard. The part shows
//   one row for each matching row, then one more Next answers Yes and shows an empty value, and the Next after it answers
//   No. So: the 'SADDLE' look (one row); a filter 'WHEEL' matching two, five or forty rows (WHEEL shown that many times); a
//   filter 'BOLT', which only the second action writes, matching one row of five; a cleared filter over one row (WHEEL),
//   two rows (SEAT, NUT) or five rows (WHEEL, SADDLE, BOLT, NUT, SEAT): primary key order, which is also the insert order
//   here, not sorted by "Component No.". A filter 'BELL' that matches no row, and a cleared filter over a part the second
//   action refilled with no row: First answers No, Next answers No, the value is empty both times. The 'BELL' case refills
//   the same two rows, so it does not by itself show that the second action ran.
//   SetCurrentKey("Component No.") after the cleared filter shows NUT, SEAT over the two rows and BOLT, NUT, SADDLE, SEAT,
//   WHEEL over the five. Ascending(false) shows NUT, SEAT and SEAT, NUT, BOLT, SADDLE, WHEEL (the primary key order
//   reversed). Over one row and no row both calls change nothing of the above. The blank row stays after the last row.
// Not measured: a CardPart, a part over a stored table, a part with a SubPageLink, a host without a source table that is
// not a Card, RunModal and Trap routes, OpenNew, page triggers on the host or the part, a filter matching three, four, six
// to thirty-nine or more than forty rows, a cleared filter, key or order over three, four or more than five rows, a value
// filter over a part refilled with no row, a filter expression, a filter on another field, a key on another field,
// Ascending(false) after SetCurrentKey, a key or order with a value filter still set, a key or order without the cleared
// filter before it over other than two rows (NoSrcHostPartFilter.al has two), other rows than the actions write, a second
// action or measured filter without a look before it, a move other than First and Next, and a Next after it answered No.

// local object: the part's temporary rows.
table 67493 "LT NSPR Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Line No."; Integer) { DataClassification = CustomerContent; }
        field(2; "Component No."; Code[20]) { DataClassification = CustomerContent; }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
        key(Component; "Component No.") { }
    }
}

// local object: the part's own refill, one row per name in Rows, then CurrPage.Update, is the shape under test.
page 67494 "LT NSPR Part"
{
    PageType = ListPart;
    SourceTable = "LT NSPR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ComponentNo; Rec."Component No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Refill(Rows: Text)
    var
        Name: Text;
        LineNo: Integer;
    begin
        Rec.Reset();
        Rec.DeleteAll();
        foreach Name in Rows.Split(',') do
            if Name <> '' then begin
                LineNo += 10000;
                Rec.Init();
                Rec."Line No." := LineNo;
                Rec."Component No." := CopyStr(Name, 1, MaxStrLen(Rec."Component No."));
                Rec.Insert();
            end;
        CurrPage.Update(false);
    end;
}

// local object: a host without a source table is the shape under test.
page 67495 "LT NSPR Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "LT NSPR Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Build)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill('WHEEL,SADDLE');
                end;
            }
            action(BuildTwoWheels)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill('WHEEL,SADDLE,WHEEL');
                end;
            }
            action(BuildFiveWheels)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill('WHEEL,SADDLE,WHEEL,WHEEL,WHEEL,WHEEL');
                end;
            }
            action(BuildWheel)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill('WHEEL');
                end;
            }
            action(BuildFive)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill('WHEEL,SADDLE,BOLT,NUT,SEAT');
                end;
            }
            action(BuildNone)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill('');
                end;
            }
            action(BuildSeatNut)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill('SEAT,NUT');
                end;
            }
            action(BuildFortyWheels)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Rows: Text;
                    i: Integer;
                begin
                    Rows := 'WHEEL,SADDLE';
                    for i := 1 to 39 do
                        Rows += ',WHEEL';
                    CurrPage.Lines.Page.Refill(Rows);
                end;
            }
        }
    }
}

codeunit 67496 "LT NSPR Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    begin
        // The only table is the part's temporary source: nothing outlives a test.
        Observer.Discard();
    end;

    [Test]
    procedure EditHost_ValueFilterNoRow_FirstAnswersNo()
    // CLAIM: after a second action a value filter that matches no row leaves First and Next answering No, through OpenEdit.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'build');
        Step(Host, 'step 4', 'bell');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'No');
        Observer.Expect('measured value', '');
        Observer.Expect('measured next 1', 'No');
        Observer.Expect('measured after next 1', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_ValueFilterNoRow_FirstAnswersNo()
    // CLAIM: after a second action a value filter that matches no row leaves First and Next answering No, through OpenView.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'build');
        Step(Host, 'step 4', 'bell');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'No');
        Observer.Expect('measured value', '');
        Observer.Expect('measured next 1', 'No');
        Observer.Expect('measured after next 1', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_ValueFilterTwoRows_BlankRowAfterTheTwo()
    // CLAIM: after a second action a value filter that matches two rows shows both, then one blank row, through OpenEdit.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'two');
        Step(Host, 'step 4', 'wheel');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'WHEEL');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', 'WHEEL');
        Observer.Expect('measured next 2', 'Yes');
        Observer.Expect('measured after next 2', '');
        Observer.Expect('measured next 3', 'No');
        Observer.Expect('measured after next 3', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_ValueFilterTwoRows_BlankRowAfterTheTwo()
    // CLAIM: after a second action a value filter that matches two rows shows both, then one blank row, through OpenView.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'two');
        Step(Host, 'step 4', 'wheel');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'WHEEL');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', 'WHEEL');
        Observer.Expect('measured next 2', 'Yes');
        Observer.Expect('measured after next 2', '');
        Observer.Expect('measured next 3', 'No');
        Observer.Expect('measured after next 3', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_ValueFilterFiveRows_BlankRowAfterTheFive()
    // CLAIM: after a second action a value filter that matches five rows shows all five, then one blank row, through OpenEdit.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'fivewheels');
        Step(Host, 'step 4', 'wheel');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'WHEEL');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', 'WHEEL');
        Observer.Expect('measured next 2', 'Yes');
        Observer.Expect('measured after next 2', 'WHEEL');
        Observer.Expect('measured next 3', 'Yes');
        Observer.Expect('measured after next 3', 'WHEEL');
        Observer.Expect('measured next 4', 'Yes');
        Observer.Expect('measured after next 4', 'WHEEL');
        Observer.Expect('measured next 5', 'Yes');
        Observer.Expect('measured after next 5', '');
        Observer.Expect('measured next 6', 'No');
        Observer.Expect('measured after next 6', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_ValueFilterFiveRows_BlankRowAfterTheFive()
    // CLAIM: after a second action a value filter that matches five rows shows all five, then one blank row, through OpenView.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'fivewheels');
        Step(Host, 'step 4', 'wheel');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'WHEEL');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', 'WHEEL');
        Observer.Expect('measured next 2', 'Yes');
        Observer.Expect('measured after next 2', 'WHEEL');
        Observer.Expect('measured next 3', 'Yes');
        Observer.Expect('measured after next 3', 'WHEEL');
        Observer.Expect('measured next 4', 'Yes');
        Observer.Expect('measured after next 4', 'WHEEL');
        Observer.Expect('measured next 5', 'Yes');
        Observer.Expect('measured after next 5', '');
        Observer.Expect('measured next 6', 'No');
        Observer.Expect('measured after next 6', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_ClearedFilterOneRow_BlankRowAfterTheOne()
    // CLAIM: after a second action a cleared filter over one row shows it, then one blank row, through OpenEdit.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'onlywheel');
        Step(Host, 'step 4', 'clear');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'WHEEL');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', '');
        Observer.Expect('measured next 2', 'No');
        Observer.Expect('measured after next 2', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_ClearedFilterOneRow_BlankRowAfterTheOne()
    // CLAIM: after a second action a cleared filter over one row shows it, then one blank row, through OpenView.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'onlywheel');
        Step(Host, 'step 4', 'clear');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'WHEEL');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', '');
        Observer.Expect('measured next 2', 'No');
        Observer.Expect('measured after next 2', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_ClearedFilterFiveRows_BlankRowAfterTheFive()
    // CLAIM: after a second action a cleared filter over five rows shows all five in primary key order, which is also the insert order here, then one blank row, through OpenEdit.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'five');
        Step(Host, 'step 4', 'clear');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'WHEEL');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', 'SADDLE');
        Observer.Expect('measured next 2', 'Yes');
        Observer.Expect('measured after next 2', 'BOLT');
        Observer.Expect('measured next 3', 'Yes');
        Observer.Expect('measured after next 3', 'NUT');
        Observer.Expect('measured next 4', 'Yes');
        Observer.Expect('measured after next 4', 'SEAT');
        Observer.Expect('measured next 5', 'Yes');
        Observer.Expect('measured after next 5', '');
        Observer.Expect('measured next 6', 'No');
        Observer.Expect('measured after next 6', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_ClearedFilterFiveRows_BlankRowAfterTheFive()
    // CLAIM: after a second action a cleared filter over five rows shows all five in primary key order, which is also the insert order here, then one blank row, through OpenView.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'five');
        Step(Host, 'step 4', 'clear');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'WHEEL');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', 'SADDLE');
        Observer.Expect('measured next 2', 'Yes');
        Observer.Expect('measured after next 2', 'BOLT');
        Observer.Expect('measured next 3', 'Yes');
        Observer.Expect('measured after next 3', 'NUT');
        Observer.Expect('measured next 4', 'Yes');
        Observer.Expect('measured after next 4', 'SEAT');
        Observer.Expect('measured next 5', 'Yes');
        Observer.Expect('measured after next 5', '');
        Observer.Expect('measured next 6', 'No');
        Observer.Expect('measured after next 6', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_ValueFilterOneOfFiveRows_BlankRowAfterTheOne()
    // CLAIM: after a second action a value filter on BOLT, which only the second action writes, shows that one row of five, then one blank row, through OpenEdit.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'five');
        Step(Host, 'step 4', 'bolt');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'BOLT');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', '');
        Observer.Expect('measured next 2', 'No');
        Observer.Expect('measured after next 2', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_ValueFilterOneOfFiveRows_BlankRowAfterTheOne()
    // CLAIM: after a second action a value filter on BOLT, which only the second action writes, shows that one row of five, then one blank row, through OpenView.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'five');
        Step(Host, 'step 4', 'bolt');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'BOLT');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', '');
        Observer.Expect('measured next 2', 'No');
        Observer.Expect('measured after next 2', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_ClearedFilterNoRow_FirstAnswersNo()
    // CLAIM: after a second action refilled the part with no row, a cleared filter leaves First and Next answering No, through OpenEdit.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'none');
        Step(Host, 'step 4', 'clear');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'No');
        Observer.Expect('measured value', '');
        Observer.Expect('measured next 1', 'No');
        Observer.Expect('measured after next 1', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_ClearedFilterNoRow_FirstAnswersNo()
    // CLAIM: after a second action refilled the part with no row, a cleared filter leaves First and Next answering No, through OpenView.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'none');
        Step(Host, 'step 4', 'clear');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'No');
        Observer.Expect('measured value', '');
        Observer.Expect('measured next 1', 'No');
        Observer.Expect('measured after next 1', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_SetCurrentKeyClearedFilterNoRow_WalkedUntilNo()
    // CLAIM: after a second action and SetCurrentKey on a cleared filter over no row First and Next answer No, through OpenEdit.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'none');
        Step(Host, 'step 4', 'clear');
        Step(Host, 'step 5', 'key');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'No');
        Observer.Expect('measured value', '');
        Observer.Expect('measured next 1', 'No');
        Observer.Expect('measured after next 1', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_SetCurrentKeyClearedFilterNoRow_WalkedUntilNo()
    // CLAIM: after a second action and SetCurrentKey on a cleared filter over no row First and Next answer No, through OpenView.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'none');
        Step(Host, 'step 4', 'clear');
        Step(Host, 'step 5', 'key');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'No');
        Observer.Expect('measured value', '');
        Observer.Expect('measured next 1', 'No');
        Observer.Expect('measured after next 1', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_SetCurrentKeyClearedFilterOneRow_WalkedUntilNo()
    // CLAIM: after a second action and SetCurrentKey on a cleared filter over one row the part shows it, then one blank row, through OpenEdit.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'onlywheel');
        Step(Host, 'step 4', 'clear');
        Step(Host, 'step 5', 'key');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'WHEEL');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', '');
        Observer.Expect('measured next 2', 'No');
        Observer.Expect('measured after next 2', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_SetCurrentKeyClearedFilterOneRow_WalkedUntilNo()
    // CLAIM: after a second action and SetCurrentKey on a cleared filter over one row the part shows it, then one blank row, through OpenView.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'onlywheel');
        Step(Host, 'step 4', 'clear');
        Step(Host, 'step 5', 'key');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'WHEEL');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', '');
        Observer.Expect('measured next 2', 'No');
        Observer.Expect('measured after next 2', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_SetCurrentKeyClearedFilterTwoRows_WalkedUntilNo()
    // CLAIM: after a second action and SetCurrentKey on a cleared filter over SEAT and NUT the part shows NUT, SEAT, then one blank row, through OpenEdit.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'seatnut');
        Step(Host, 'step 4', 'clear');
        Step(Host, 'step 5', 'key');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'NUT');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', 'SEAT');
        Observer.Expect('measured next 2', 'Yes');
        Observer.Expect('measured after next 2', '');
        Observer.Expect('measured next 3', 'No');
        Observer.Expect('measured after next 3', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_SetCurrentKeyClearedFilterTwoRows_WalkedUntilNo()
    // CLAIM: after a second action and SetCurrentKey on a cleared filter over SEAT and NUT the part shows NUT, SEAT, then one blank row, through OpenView.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'seatnut');
        Step(Host, 'step 4', 'clear');
        Step(Host, 'step 5', 'key');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'NUT');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', 'SEAT');
        Observer.Expect('measured next 2', 'Yes');
        Observer.Expect('measured after next 2', '');
        Observer.Expect('measured next 3', 'No');
        Observer.Expect('measured after next 3', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_SetCurrentKeyClearedFilterFiveRows_WalkedUntilNo()
    // CLAIM: after a second action and SetCurrentKey on a cleared filter over five rows the part shows them by Component No., then one blank row, through OpenEdit.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'five');
        Step(Host, 'step 4', 'clear');
        Step(Host, 'step 5', 'key');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'BOLT');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', 'NUT');
        Observer.Expect('measured next 2', 'Yes');
        Observer.Expect('measured after next 2', 'SADDLE');
        Observer.Expect('measured next 3', 'Yes');
        Observer.Expect('measured after next 3', 'SEAT');
        Observer.Expect('measured next 4', 'Yes');
        Observer.Expect('measured after next 4', 'WHEEL');
        Observer.Expect('measured next 5', 'Yes');
        Observer.Expect('measured after next 5', '');
        Observer.Expect('measured next 6', 'No');
        Observer.Expect('measured after next 6', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_SetCurrentKeyClearedFilterFiveRows_WalkedUntilNo()
    // CLAIM: after a second action and SetCurrentKey on a cleared filter over five rows the part shows them by Component No., then one blank row, through OpenView.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'five');
        Step(Host, 'step 4', 'clear');
        Step(Host, 'step 5', 'key');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'BOLT');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', 'NUT');
        Observer.Expect('measured next 2', 'Yes');
        Observer.Expect('measured after next 2', 'SADDLE');
        Observer.Expect('measured next 3', 'Yes');
        Observer.Expect('measured after next 3', 'SEAT');
        Observer.Expect('measured next 4', 'Yes');
        Observer.Expect('measured after next 4', 'WHEEL');
        Observer.Expect('measured next 5', 'Yes');
        Observer.Expect('measured after next 5', '');
        Observer.Expect('measured next 6', 'No');
        Observer.Expect('measured after next 6', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_DescendingClearedFilterNoRow_WalkedUntilNo()
    // CLAIM: after a second action and Ascending(false) on a cleared filter over no row First and Next answer No, through OpenEdit.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'none');
        Step(Host, 'step 4', 'clear');
        Step(Host, 'step 5', 'descending');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'No');
        Observer.Expect('measured value', '');
        Observer.Expect('measured next 1', 'No');
        Observer.Expect('measured after next 1', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_DescendingClearedFilterNoRow_WalkedUntilNo()
    // CLAIM: after a second action and Ascending(false) on a cleared filter over no row First and Next answer No, through OpenView.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'none');
        Step(Host, 'step 4', 'clear');
        Step(Host, 'step 5', 'descending');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'No');
        Observer.Expect('measured value', '');
        Observer.Expect('measured next 1', 'No');
        Observer.Expect('measured after next 1', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_DescendingClearedFilterOneRow_WalkedUntilNo()
    // CLAIM: after a second action and Ascending(false) on a cleared filter over one row the part shows it, then one blank row, through OpenEdit.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'onlywheel');
        Step(Host, 'step 4', 'clear');
        Step(Host, 'step 5', 'descending');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'WHEEL');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', '');
        Observer.Expect('measured next 2', 'No');
        Observer.Expect('measured after next 2', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_DescendingClearedFilterOneRow_WalkedUntilNo()
    // CLAIM: after a second action and Ascending(false) on a cleared filter over one row the part shows it, then one blank row, through OpenView.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'onlywheel');
        Step(Host, 'step 4', 'clear');
        Step(Host, 'step 5', 'descending');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'WHEEL');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', '');
        Observer.Expect('measured next 2', 'No');
        Observer.Expect('measured after next 2', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_DescendingClearedFilterTwoRows_WalkedUntilNo()
    // CLAIM: after a second action and Ascending(false) on a cleared filter over SEAT and NUT the part shows NUT, SEAT, then one blank row, through OpenEdit.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'seatnut');
        Step(Host, 'step 4', 'clear');
        Step(Host, 'step 5', 'descending');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'NUT');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', 'SEAT');
        Observer.Expect('measured next 2', 'Yes');
        Observer.Expect('measured after next 2', '');
        Observer.Expect('measured next 3', 'No');
        Observer.Expect('measured after next 3', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_DescendingClearedFilterTwoRows_WalkedUntilNo()
    // CLAIM: after a second action and Ascending(false) on a cleared filter over SEAT and NUT the part shows NUT, SEAT, then one blank row, through OpenView.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'seatnut');
        Step(Host, 'step 4', 'clear');
        Step(Host, 'step 5', 'descending');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'NUT');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', 'SEAT');
        Observer.Expect('measured next 2', 'Yes');
        Observer.Expect('measured after next 2', '');
        Observer.Expect('measured next 3', 'No');
        Observer.Expect('measured after next 3', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_DescendingClearedFilterFiveRows_WalkedUntilNo()
    // CLAIM: after a second action and Ascending(false) on a cleared filter over five rows the part shows them in reverse primary key order, then one blank row, through OpenEdit.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'five');
        Step(Host, 'step 4', 'clear');
        Step(Host, 'step 5', 'descending');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'SEAT');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', 'NUT');
        Observer.Expect('measured next 2', 'Yes');
        Observer.Expect('measured after next 2', 'BOLT');
        Observer.Expect('measured next 3', 'Yes');
        Observer.Expect('measured after next 3', 'SADDLE');
        Observer.Expect('measured next 4', 'Yes');
        Observer.Expect('measured after next 4', 'WHEEL');
        Observer.Expect('measured next 5', 'Yes');
        Observer.Expect('measured after next 5', '');
        Observer.Expect('measured next 6', 'No');
        Observer.Expect('measured after next 6', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_DescendingClearedFilterFiveRows_WalkedUntilNo()
    // CLAIM: after a second action and Ascending(false) on a cleared filter over five rows the part shows them in reverse primary key order, then one blank row, through OpenView.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'five');
        Step(Host, 'step 4', 'clear');
        Step(Host, 'step 5', 'descending');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'SEAT');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', 'NUT');
        Observer.Expect('measured next 2', 'Yes');
        Observer.Expect('measured after next 2', 'BOLT');
        Observer.Expect('measured next 3', 'Yes');
        Observer.Expect('measured after next 3', 'SADDLE');
        Observer.Expect('measured next 4', 'Yes');
        Observer.Expect('measured after next 4', 'WHEEL');
        Observer.Expect('measured next 5', 'Yes');
        Observer.Expect('measured after next 5', '');
        Observer.Expect('measured next 6', 'No');
        Observer.Expect('measured after next 6', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_ValueFilterFortyRows_WalkedUntilNo()
    // CLAIM: after a second action a value filter that matches forty rows shows all forty, then one blank row, through OpenEdit.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'forty');
        Step(Host, 'step 4', 'wheel');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'WHEEL');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', 'WHEEL');
        Observer.Expect('measured next 2', 'Yes');
        Observer.Expect('measured after next 2', 'WHEEL');
        Observer.Expect('measured next 3', 'Yes');
        Observer.Expect('measured after next 3', 'WHEEL');
        Observer.Expect('measured next 4', 'Yes');
        Observer.Expect('measured after next 4', 'WHEEL');
        Observer.Expect('measured next 5', 'Yes');
        Observer.Expect('measured after next 5', 'WHEEL');
        Observer.Expect('measured next 6', 'Yes');
        Observer.Expect('measured after next 6', 'WHEEL');
        Observer.Expect('measured next 7', 'Yes');
        Observer.Expect('measured after next 7', 'WHEEL');
        Observer.Expect('measured next 8', 'Yes');
        Observer.Expect('measured after next 8', 'WHEEL');
        Observer.Expect('measured next 9', 'Yes');
        Observer.Expect('measured after next 9', 'WHEEL');
        Observer.Expect('measured next 10', 'Yes');
        Observer.Expect('measured after next 10', 'WHEEL');
        Observer.Expect('measured next 11', 'Yes');
        Observer.Expect('measured after next 11', 'WHEEL');
        Observer.Expect('measured next 12', 'Yes');
        Observer.Expect('measured after next 12', 'WHEEL');
        Observer.Expect('measured next 13', 'Yes');
        Observer.Expect('measured after next 13', 'WHEEL');
        Observer.Expect('measured next 14', 'Yes');
        Observer.Expect('measured after next 14', 'WHEEL');
        Observer.Expect('measured next 15', 'Yes');
        Observer.Expect('measured after next 15', 'WHEEL');
        Observer.Expect('measured next 16', 'Yes');
        Observer.Expect('measured after next 16', 'WHEEL');
        Observer.Expect('measured next 17', 'Yes');
        Observer.Expect('measured after next 17', 'WHEEL');
        Observer.Expect('measured next 18', 'Yes');
        Observer.Expect('measured after next 18', 'WHEEL');
        Observer.Expect('measured next 19', 'Yes');
        Observer.Expect('measured after next 19', 'WHEEL');
        Observer.Expect('measured next 20', 'Yes');
        Observer.Expect('measured after next 20', 'WHEEL');
        Observer.Expect('measured next 21', 'Yes');
        Observer.Expect('measured after next 21', 'WHEEL');
        Observer.Expect('measured next 22', 'Yes');
        Observer.Expect('measured after next 22', 'WHEEL');
        Observer.Expect('measured next 23', 'Yes');
        Observer.Expect('measured after next 23', 'WHEEL');
        Observer.Expect('measured next 24', 'Yes');
        Observer.Expect('measured after next 24', 'WHEEL');
        Observer.Expect('measured next 25', 'Yes');
        Observer.Expect('measured after next 25', 'WHEEL');
        Observer.Expect('measured next 26', 'Yes');
        Observer.Expect('measured after next 26', 'WHEEL');
        Observer.Expect('measured next 27', 'Yes');
        Observer.Expect('measured after next 27', 'WHEEL');
        Observer.Expect('measured next 28', 'Yes');
        Observer.Expect('measured after next 28', 'WHEEL');
        Observer.Expect('measured next 29', 'Yes');
        Observer.Expect('measured after next 29', 'WHEEL');
        Observer.Expect('measured next 30', 'Yes');
        Observer.Expect('measured after next 30', 'WHEEL');
        Observer.Expect('measured next 31', 'Yes');
        Observer.Expect('measured after next 31', 'WHEEL');
        Observer.Expect('measured next 32', 'Yes');
        Observer.Expect('measured after next 32', 'WHEEL');
        Observer.Expect('measured next 33', 'Yes');
        Observer.Expect('measured after next 33', 'WHEEL');
        Observer.Expect('measured next 34', 'Yes');
        Observer.Expect('measured after next 34', 'WHEEL');
        Observer.Expect('measured next 35', 'Yes');
        Observer.Expect('measured after next 35', 'WHEEL');
        Observer.Expect('measured next 36', 'Yes');
        Observer.Expect('measured after next 36', 'WHEEL');
        Observer.Expect('measured next 37', 'Yes');
        Observer.Expect('measured after next 37', 'WHEEL');
        Observer.Expect('measured next 38', 'Yes');
        Observer.Expect('measured after next 38', 'WHEEL');
        Observer.Expect('measured next 39', 'Yes');
        Observer.Expect('measured after next 39', 'WHEEL');
        Observer.Expect('measured next 40', 'Yes');
        Observer.Expect('measured after next 40', '');
        Observer.Expect('measured next 41', 'No');
        Observer.Expect('measured after next 41', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_ValueFilterFortyRows_WalkedUntilNo()
    // CLAIM: after a second action a value filter that matches forty rows shows all forty, then one blank row, through OpenView.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'forty');
        Step(Host, 'step 4', 'wheel');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'WHEEL');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', 'WHEEL');
        Observer.Expect('measured next 2', 'Yes');
        Observer.Expect('measured after next 2', 'WHEEL');
        Observer.Expect('measured next 3', 'Yes');
        Observer.Expect('measured after next 3', 'WHEEL');
        Observer.Expect('measured next 4', 'Yes');
        Observer.Expect('measured after next 4', 'WHEEL');
        Observer.Expect('measured next 5', 'Yes');
        Observer.Expect('measured after next 5', 'WHEEL');
        Observer.Expect('measured next 6', 'Yes');
        Observer.Expect('measured after next 6', 'WHEEL');
        Observer.Expect('measured next 7', 'Yes');
        Observer.Expect('measured after next 7', 'WHEEL');
        Observer.Expect('measured next 8', 'Yes');
        Observer.Expect('measured after next 8', 'WHEEL');
        Observer.Expect('measured next 9', 'Yes');
        Observer.Expect('measured after next 9', 'WHEEL');
        Observer.Expect('measured next 10', 'Yes');
        Observer.Expect('measured after next 10', 'WHEEL');
        Observer.Expect('measured next 11', 'Yes');
        Observer.Expect('measured after next 11', 'WHEEL');
        Observer.Expect('measured next 12', 'Yes');
        Observer.Expect('measured after next 12', 'WHEEL');
        Observer.Expect('measured next 13', 'Yes');
        Observer.Expect('measured after next 13', 'WHEEL');
        Observer.Expect('measured next 14', 'Yes');
        Observer.Expect('measured after next 14', 'WHEEL');
        Observer.Expect('measured next 15', 'Yes');
        Observer.Expect('measured after next 15', 'WHEEL');
        Observer.Expect('measured next 16', 'Yes');
        Observer.Expect('measured after next 16', 'WHEEL');
        Observer.Expect('measured next 17', 'Yes');
        Observer.Expect('measured after next 17', 'WHEEL');
        Observer.Expect('measured next 18', 'Yes');
        Observer.Expect('measured after next 18', 'WHEEL');
        Observer.Expect('measured next 19', 'Yes');
        Observer.Expect('measured after next 19', 'WHEEL');
        Observer.Expect('measured next 20', 'Yes');
        Observer.Expect('measured after next 20', 'WHEEL');
        Observer.Expect('measured next 21', 'Yes');
        Observer.Expect('measured after next 21', 'WHEEL');
        Observer.Expect('measured next 22', 'Yes');
        Observer.Expect('measured after next 22', 'WHEEL');
        Observer.Expect('measured next 23', 'Yes');
        Observer.Expect('measured after next 23', 'WHEEL');
        Observer.Expect('measured next 24', 'Yes');
        Observer.Expect('measured after next 24', 'WHEEL');
        Observer.Expect('measured next 25', 'Yes');
        Observer.Expect('measured after next 25', 'WHEEL');
        Observer.Expect('measured next 26', 'Yes');
        Observer.Expect('measured after next 26', 'WHEEL');
        Observer.Expect('measured next 27', 'Yes');
        Observer.Expect('measured after next 27', 'WHEEL');
        Observer.Expect('measured next 28', 'Yes');
        Observer.Expect('measured after next 28', 'WHEEL');
        Observer.Expect('measured next 29', 'Yes');
        Observer.Expect('measured after next 29', 'WHEEL');
        Observer.Expect('measured next 30', 'Yes');
        Observer.Expect('measured after next 30', 'WHEEL');
        Observer.Expect('measured next 31', 'Yes');
        Observer.Expect('measured after next 31', 'WHEEL');
        Observer.Expect('measured next 32', 'Yes');
        Observer.Expect('measured after next 32', 'WHEEL');
        Observer.Expect('measured next 33', 'Yes');
        Observer.Expect('measured after next 33', 'WHEEL');
        Observer.Expect('measured next 34', 'Yes');
        Observer.Expect('measured after next 34', 'WHEEL');
        Observer.Expect('measured next 35', 'Yes');
        Observer.Expect('measured after next 35', 'WHEEL');
        Observer.Expect('measured next 36', 'Yes');
        Observer.Expect('measured after next 36', 'WHEEL');
        Observer.Expect('measured next 37', 'Yes');
        Observer.Expect('measured after next 37', 'WHEEL');
        Observer.Expect('measured next 38', 'Yes');
        Observer.Expect('measured after next 38', 'WHEEL');
        Observer.Expect('measured next 39', 'Yes');
        Observer.Expect('measured after next 39', 'WHEEL');
        Observer.Expect('measured next 40', 'Yes');
        Observer.Expect('measured after next 40', '');
        Observer.Expect('measured next 41', 'No');
        Observer.Expect('measured after next 41', '');
        Observer.Verify();
    end;

    [Test]
    procedure EditHost_ClearedFilterTwoRows_WalkedUntilNo()
    // CLAIM: after a second action a cleared filter over SEAT and NUT shows them in primary key order, then one blank row, through OpenEdit.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'seatnut');
        Step(Host, 'step 4', 'clear');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'SEAT');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', 'NUT');
        Observer.Expect('measured next 2', 'Yes');
        Observer.Expect('measured after next 2', '');
        Observer.Expect('measured next 3', 'No');
        Observer.Expect('measured after next 3', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewHost_ClearedFilterTwoRows_WalkedUntilNo()
    // CLAIM: after a second action a cleared filter over SEAT and NUT shows them in primary key order, then one blank row, through OpenView.
    var
        Host: TestPage "LT NSPR Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'step 1', 'build');
        Step(Host, 'step 2', 'saddle');
        Look(Host, 'saddle');
        Step(Host, 'step 3', 'seatnut');
        Step(Host, 'step 4', 'clear');
        Look(Host, 'measured');
        Step(Host, 'close', 'close');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('saddle next 1', 'Yes');
        Observer.Expect('saddle after next 1', '');
        Observer.Expect('saddle next 2', 'No');
        Observer.Expect('saddle after next 2', '');
        Observer.Expect('measured first', 'Yes');
        Observer.Expect('measured value', 'SEAT');
        Observer.Expect('measured next 1', 'Yes');
        Observer.Expect('measured after next 1', 'NUT');
        Observer.Expect('measured next 2', 'Yes');
        Observer.Expect('measured after next 2', '');
        Observer.Expect('measured next 3', 'No');
        Observer.Expect('measured after next 3', '');
        Observer.Verify();
    end;

    local procedure Step(var Host: TestPage "LT NSPR Host"; Name: Text; What: Text)
    begin
        ClearLastError();
        if not TryStep(Host, What) then
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryStep(var Host: TestPage "LT NSPR Host"; What: Text)
    begin
        case What of
            'build':
                Host.Build.Invoke();
            'two':
                Host.BuildTwoWheels.Invoke();
            'fivewheels':
                Host.BuildFiveWheels.Invoke();
            'onlywheel':
                Host.BuildWheel.Invoke();
            'five':
                Host.BuildFive.Invoke();
            'none':
                Host.BuildNone.Invoke();
            'seatnut':
                Host.BuildSeatNut.Invoke();
            'forty':
                Host.BuildFortyWheels.Invoke();
            'saddle':
                Host.Lines.Filter.SetFilter("Component No.", 'SADDLE');
            'wheel':
                Host.Lines.Filter.SetFilter("Component No.", 'WHEEL');
            'bolt':
                Host.Lines.Filter.SetFilter("Component No.", 'BOLT');
            'bell':
                Host.Lines.Filter.SetFilter("Component No.", 'BELL');
            'clear':
                Host.Lines.Filter.SetFilter("Component No.", '');
            'key':
                Host.Lines.Filter.SetCurrentKey("Component No.");
            'descending':
                Host.Lines.Filter.Ascending(false);
            'close':
                Host.Close();
        end;
    end;

    [TryFunction]
    local procedure TryFirst(var Host: TestPage "LT NSPR Host"; var Found: Boolean)
    begin
        Found := Host.Lines.First();
    end;

    [TryFunction]
    local procedure TryNext(var Host: TestPage "LT NSPR Host"; var Found: Boolean)
    begin
        Found := Host.Lines.Next();
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT NSPR Host"; var Value: Text)
    begin
        Value := Host.Lines.ComponentNo.Value();
    end;

    // First and the value shown, then Next and the value shown until Next answers No, 45 times at most.
    local procedure Look(var Host: TestPage "LT NSPR Host"; Name: Text)
    var
        Found: Boolean;
        i: Integer;
    begin
        if TryFirst(Host, Found) then
            Observer.Observe(Name + ' first', Format(Found))
        else
            Observer.ObserveError(Name + ' first');
        Show(Host, Name + ' value');
        for i := 1 to 45 do begin
            if TryNext(Host, Found) then
                Observer.Observe(Name + ' next ' + Format(i), Format(Found))
            else begin
                Observer.ObserveError(Name + ' next ' + Format(i));
                Found := false;
            end;
            Show(Host, Name + ' after next ' + Format(i));
            if not Found then
                exit;
        end;
    end;

    local procedure Show(var Host: TestPage "LT NSPR Host"; Name: Text)
    var
        Value: Text;
    begin
        if TryRead(Host, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;
}
