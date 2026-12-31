// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-next-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 67489, pages 67490 and 67491 (NoSrcHostPartFilter.al); table 67497, pages 67405, 67406, 67497 and 67498
//
// The blank line a ListPart shows past its rows through OpenView when its host page has NO source table (from an al-runner
// issue, #11310; follows NoSrcHostPartFilterRows.al). Every test opens the host with OpenView and invokes Build once, which
// fills the part with WHEEL and SADDLE and ends in CurrPage.Update(false). A walk is First and the value shown, then Next and
// the value shown until Next answers No.
// Result: the same values on BC 27.5, 28.5 and 29.0, no version guard (the StoredPart_NoFilter and RangedRefill tests were
// observed on 27.5 and 28.5). Every call and every Close succeeds.
//   Past the last row the part shows one line with an empty value: Next answers Yes onto it, and the Next after it answers
//   No. With no filter call: WHEEL, SADDLE, blank. With the filter SADDLE: SADDLE, blank. That holds after First, after
//   Last, and with Next right after SetFilter; also after SetCurrentKey("Component No.") or Ascending(false), and over a
//   stored table that was empty at open.
//   From the blank line: Previous, First and Last answer Yes and show SADDLE; GoToKey of the SADDLE row answers Yes and shows
//   it; GoToKey of the WHEEL row, which the filter hides, answers No, the value stays empty and Next answers No.
//   SetValue('BELL') on the blank line succeeds, and with the SADDLE filter still set the part then walks SADDLE, BELL, blank.
//   After BuildQuiet (a refill with WHEEL, SADDLE and BELL, without CurrPage.Update) the earlier SADDLE filter still applies.
//   A cleared filter then walks WHEEL, SADDLE, BELL, blank, and the filter W* walks WHEEL, blank.
//   ValueFilter_BuildQuietCleared_ShowsThreeRows is what shows that the quiet refill ran (it walks the BELL row).
//   Over a stored table with no filter call: WHEEL, SADDLE, blank; Previous on the blank line shows SADDLE and Next returns
//   to the blank line.
//   A temporary part whose refill does Rec.SetRange("Component No.", 'SADDLE') before CurrPage.Update(false), with no test
//   filter: SADDLE, blank.
// Not measured: OpenEdit (NoSrcHostPartFilterRows.al has both modes), other page types for host or part, a host with a source
// table, a filter that matches no row or (except W* above) more than one, other rows or fields, a move other than the ones
// above, SetValue outside the blank line of a temporary part under the SADDLE filter, whether that SetValue writes more than
// the walk shows, a stored part other than for the walks and the Previous above, and a Rec filter set by the part other than
// by the SetRange above.

// local object: a part over a stored (not temporary) table is the shape under test.
table 67497 "PAG VBL Stored Row"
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

// local object: the part's source is a stored table, refilled by the part itself.
page 67497 "PAG VBL Stored Part"
{
    PageType = ListPart;
    SourceTable = "PAG VBL Stored Row";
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

    procedure Refill()
    begin
        Rec.Reset();
        Rec.DeleteAll();
        AddLine(10000, 'WHEEL');
        AddLine(20000, 'SADDLE');
        CurrPage.Update(false);
    end;

    local procedure AddLine(LineNo: Integer; ComponentNo: Code[20])
    begin
        Rec.Init();
        Rec."Line No." := LineNo;
        Rec."Component No." := ComponentNo;
        Rec.Insert();
    end;
}

// local object: a host without a source table is the shape under test.
page 67498 "PAG VBL Stored Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "PAG VBL Stored Part") { ApplicationArea = All; }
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
                    CurrPage.Lines.Page.Refill();
                end;
            }
        }
    }
}

// local object: the part's refill sets a filter on its own Rec, which is the shape under test.
page 67405 "PAG VBL Ranged Part"
{
    PageType = ListPart;
    SourceTable = "LT NSPF Row";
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

    procedure Refill()
    begin
        Rec.Reset();
        Rec.DeleteAll();
        AddLine(10000, 'WHEEL');
        AddLine(20000, 'SADDLE');
        Rec.SetRange("Component No.", 'SADDLE');
        CurrPage.Update(false);
    end;

    local procedure AddLine(LineNo: Integer; ComponentNo: Code[20])
    begin
        Rec.Init();
        Rec."Line No." := LineNo;
        Rec."Component No." := ComponentNo;
        Rec.Insert();
    end;
}

// local object: a host without a source table is the shape under test.
page 67406 "PAG VBL Ranged Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "PAG VBL Ranged Part") { ApplicationArea = All; }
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
                    CurrPage.Lines.Page.Refill();
                end;
            }
        }
    }
}

codeunit 67499 "PAG VBL Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        Stored: Record "PAG VBL Stored Row";
    begin
        Stored.DeleteAll();
        Observer.Discard();
    end;

    [Test]
    procedure ValueFilter_PreviousFromBlankLine_ShowsFilteredRow()
    // CLAIM: Previous on the blank line answers Yes and shows the filtered row, and Next returns to the blank line.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        Move(Host, 'first', 'first');
        Move(Host, 'next to blank', 'next');
        Move(Host, 'previous', 'previous');
        Move(Host, 'next after', 'next');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first value', 'SADDLE');
        Observer.Expect('next to blank', 'Yes');
        Observer.Expect('next to blank value', '');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous value', 'SADDLE');
        Observer.Expect('next after', 'Yes');
        Observer.Expect('next after value', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure ValueFilter_FirstFromBlankLine_ShowsFilteredRow()
    // CLAIM: First on the blank line shows the filtered row, and the walk ends in one blank line again.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        Move(Host, 'first', 'first');
        Move(Host, 'next to blank', 'next');
        Walk(Host, 'again');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first value', 'SADDLE');
        Observer.Expect('next to blank', 'Yes');
        Observer.Expect('next to blank value', '');
        Observer.Expect('again first', 'Yes');
        Observer.Expect('again first value', 'SADDLE');
        Observer.Expect('again next 1', 'Yes');
        Observer.Expect('again next 1 value', '');
        Observer.Expect('again next 2', 'No');
        Observer.Expect('again next 2 value', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure ValueFilter_LastFromBlankLine_ShowsFilteredRow()
    // CLAIM: Last on the blank line answers Yes and shows the filtered row, and Next returns to the blank line.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        Move(Host, 'first', 'first');
        Move(Host, 'next to blank', 'next');
        Move(Host, 'last', 'last');
        Move(Host, 'next after', 'next');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first value', 'SADDLE');
        Observer.Expect('next to blank', 'Yes');
        Observer.Expect('next to blank value', '');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last value', 'SADDLE');
        Observer.Expect('next after', 'Yes');
        Observer.Expect('next after value', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure ValueFilter_GoToKeyShownRowFromBlankLine_ShowsIt()
    // CLAIM: GoToKey of the filtered row from the blank line answers Yes and shows it.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        Move(Host, 'first', 'first');
        Move(Host, 'next to blank', 'next');
        Move(Host, 'gotokey saddle', 'gotosaddle');
        Move(Host, 'next after', 'next');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first value', 'SADDLE');
        Observer.Expect('next to blank', 'Yes');
        Observer.Expect('next to blank value', '');
        Observer.Expect('gotokey saddle', 'Yes');
        Observer.Expect('gotokey saddle value', 'SADDLE');
        Observer.Expect('next after', 'Yes');
        Observer.Expect('next after value', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure ValueFilter_GoToKeyHiddenRowFromBlankLine_AnswersNo()
    // CLAIM: GoToKey of a row the filter hides answers No from the blank line, the value stays empty and Next answers No.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        Move(Host, 'first', 'first');
        Move(Host, 'next to blank', 'next');
        Move(Host, 'gotokey wheel', 'gotowheel');
        Move(Host, 'next after', 'next');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first value', 'SADDLE');
        Observer.Expect('next to blank', 'Yes');
        Observer.Expect('next to blank value', '');
        Observer.Expect('gotokey wheel', 'No');
        Observer.Expect('gotokey wheel value', '');
        Observer.Expect('next after', 'No');
        Observer.Expect('next after value', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure ValueFilter_SetValueOnBlankLine_RowShowsUnderFilter()
    // CLAIM: SetValue on the blank line succeeds, and the written value shows as a row after SADDLE while the SADDLE filter is set.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        Move(Host, 'first', 'first');
        Move(Host, 'next to blank', 'next');
        Step(Host, 'set bell', 'setbell');
        Show(Host, 'after set');
        Walk(Host, 'reread');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first value', 'SADDLE');
        Observer.Expect('next to blank', 'Yes');
        Observer.Expect('next to blank value', '');
        Observer.Expect('set bell', 'ok');
        Observer.Expect('after set', 'BELL');
        Observer.Expect('reread first', 'Yes');
        Observer.Expect('reread first value', 'SADDLE');
        Observer.Expect('reread next 1', 'Yes');
        Observer.Expect('reread next 1 value', 'BELL');
        Observer.Expect('reread next 2', 'Yes');
        Observer.Expect('reread next 2 value', '');
        Observer.Expect('reread next 3', 'No');
        Observer.Expect('reread next 3 value', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure ValueFilter_CloseOnBlankLine_Succeeds()
    // CLAIM: Close on the blank line succeeds.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        Move(Host, 'first', 'first');
        Move(Host, 'next to blank', 'next');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first value', 'SADDLE');
        Observer.Expect('next to blank', 'Yes');
        Observer.Expect('next to blank value', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure ValueFilter_LastThenNext_BlankLineThenNo()
    // CLAIM: Next after Last reaches the blank line, and the Next after it answers No.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        Move(Host, 'last', 'last');
        Move(Host, 'next 1', 'next');
        Move(Host, 'next 2', 'next');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('last', 'Yes');
        Observer.Expect('last value', 'SADDLE');
        Observer.Expect('next 1', 'Yes');
        Observer.Expect('next 1 value', '');
        Observer.Expect('next 2', 'No');
        Observer.Expect('next 2 value', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure ValueFilter_NextWithoutFirst_BlankLineThenNo()
    // CLAIM: right after SetFilter the part shows the filtered row, Next reaches the blank line and the Next after it answers No.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        Show(Host, 'after filter');
        Rest(Host, 'walk');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('after filter', 'SADDLE');
        Observer.Expect('walk next 1', 'Yes');
        Observer.Expect('walk next 1 value', '');
        Observer.Expect('walk next 2', 'No');
        Observer.Expect('walk next 2 value', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure ValueFilter_SetCurrentKey_BlankLineAfterRow()
    // CLAIM: after a value filter and SetCurrentKey the walk is the filtered row, then the blank line.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        Step(Host, 'key', 'key');
        Walk(Host, 'walk');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('key', 'ok');
        Observer.Expect('walk first', 'Yes');
        Observer.Expect('walk first value', 'SADDLE');
        Observer.Expect('walk next 1', 'Yes');
        Observer.Expect('walk next 1 value', '');
        Observer.Expect('walk next 2', 'No');
        Observer.Expect('walk next 2 value', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure ValueFilter_Descending_BlankLineAfterRow()
    // CLAIM: after a value filter and Ascending(false) the walk is the filtered row, then the blank line.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        Step(Host, 'descending', 'descending');
        Walk(Host, 'walk');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('descending', 'ok');
        Observer.Expect('walk first', 'Yes');
        Observer.Expect('walk first value', 'SADDLE');
        Observer.Expect('walk next 1', 'Yes');
        Observer.Expect('walk next 1 value', '');
        Observer.Expect('walk next 2', 'No');
        Observer.Expect('walk next 2 value', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure NoFilter_Walk_BlankLineAfterBothRows()
    // CLAIM: with no filter call the walk is both rows, then the blank line.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'build', 'build');
        Walk(Host, 'walk');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('walk first', 'Yes');
        Observer.Expect('walk first value', 'WHEEL');
        Observer.Expect('walk next 1', 'Yes');
        Observer.Expect('walk next 1 value', 'SADDLE');
        Observer.Expect('walk next 2', 'Yes');
        Observer.Expect('walk next 2 value', '');
        Observer.Expect('walk next 3', 'No');
        Observer.Expect('walk next 3 value', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure ValueFilter_BuildQuiet_FilterStillApplies()
    // CLAIM: after a refill without CurrPage.Update the earlier value filter still applies.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        Move(Host, 'first', 'first');
        Step(Host, 'quiet', 'quiet');
        Walk(Host, 'walk');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first value', 'SADDLE');
        Observer.Expect('quiet', 'ok');
        Observer.Expect('walk first', 'Yes');
        Observer.Expect('walk first value', 'SADDLE');
        Observer.Expect('walk next 1', 'Yes');
        Observer.Expect('walk next 1 value', '');
        Observer.Expect('walk next 2', 'No');
        Observer.Expect('walk next 2 value', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure ValueFilter_BuildQuietCleared_ShowsThreeRows()
    // CLAIM: after a refill without CurrPage.Update a cleared filter walks the three new rows, then the blank line.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        Move(Host, 'first', 'first');
        Step(Host, 'quiet', 'quiet');
        Step(Host, 'clear', 'clear');
        Walk(Host, 'walk');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first value', 'SADDLE');
        Observer.Expect('quiet', 'ok');
        Observer.Expect('clear', 'ok');
        Observer.Expect('walk first', 'Yes');
        Observer.Expect('walk first value', 'WHEEL');
        Observer.Expect('walk next 1', 'Yes');
        Observer.Expect('walk next 1 value', 'SADDLE');
        Observer.Expect('walk next 2', 'Yes');
        Observer.Expect('walk next 2 value', 'BELL');
        Observer.Expect('walk next 3', 'Yes');
        Observer.Expect('walk next 3 value', '');
        Observer.Expect('walk next 4', 'No');
        Observer.Expect('walk next 4 value', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure ValueFilter_BuildQuietWildcard_ShowsWheel()
    // CLAIM: after a refill without CurrPage.Update the filter W* walks WHEEL, then the blank line.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        Move(Host, 'first', 'first');
        Step(Host, 'quiet', 'quiet');
        Step(Host, 'wstar', 'wstar');
        Walk(Host, 'walk');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first value', 'SADDLE');
        Observer.Expect('quiet', 'ok');
        Observer.Expect('wstar', 'ok');
        Observer.Expect('walk first', 'Yes');
        Observer.Expect('walk first value', 'WHEEL');
        Observer.Expect('walk next 1', 'Yes');
        Observer.Expect('walk next 1 value', '');
        Observer.Expect('walk next 2', 'No');
        Observer.Expect('walk next 2 value', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_ValueFilter_BlankLineAfterRow()
    // CLAIM: over a stored table that is empty at open, the walk over a value filter is the filtered row, then the blank line.
    var
        Host: TestPage "PAG VBL Stored Host";
        Found: Boolean;
        i: Integer;
    begin
        Initialize();
        Host.OpenView();
        // Not in a TryFunction: the action writes to the database.
        Host.Build.Invoke();
        Host.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Host.Lines.First();
        Observer.Observe('walk first', Format(Found));
        Observer.Observe('walk value', Host.Lines.ComponentNo.Value());
        for i := 1 to 6 do
            if Found then begin
                Found := Host.Lines.Next();
                Observer.Observe('walk next ' + Format(i), Format(Found));
                Observer.Observe('walk after next ' + Format(i), Host.Lines.ComponentNo.Value());
            end;
        Host.Close();
        Observer.Expect('walk first', 'Yes');
        Observer.Expect('walk value', 'SADDLE');
        Observer.Expect('walk next 1', 'Yes');
        Observer.Expect('walk after next 1', '');
        Observer.Expect('walk next 2', 'No');
        Observer.Expect('walk after next 2', '');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_NoFilter_BlankLineAfterBothRows()
    // CLAIM: over a stored table with no filter call the walk is both rows, then the blank line.
    var
        Host: TestPage "PAG VBL Stored Host";
        Found: Boolean;
        i: Integer;
    begin
        Initialize();
        Host.OpenView();
        // Not in a TryFunction: the action writes to the database.
        Host.Build.Invoke();
        Found := Host.Lines.First();
        Observer.Observe('walk first', Format(Found));
        Observer.Observe('walk value', Host.Lines.ComponentNo.Value());
        for i := 1 to 6 do
            if Found then begin
                Found := Host.Lines.Next();
                Observer.Observe('walk next ' + Format(i), Format(Found));
                Observer.Observe('walk after next ' + Format(i), Host.Lines.ComponentNo.Value());
            end;
        Host.Close();
        Observer.Expect('walk first', 'Yes');
        Observer.Expect('walk value', 'WHEEL');
        Observer.Expect('walk next 1', 'Yes');
        Observer.Expect('walk after next 1', 'SADDLE');
        Observer.Expect('walk next 2', 'Yes');
        Observer.Expect('walk after next 2', '');
        Observer.Expect('walk next 3', 'No');
        Observer.Expect('walk after next 3', '');
        Observer.Verify();
    end;

    [Test]
    procedure StoredPart_NoFilter_PreviousFromBlankLine_ShowsLastRow()
    // CLAIM: over a stored table with no filter call, Previous on the blank line shows the last row, and Next returns to the blank line.
    var
        Host: TestPage "PAG VBL Stored Host";
        Found: Boolean;
        i: Integer;
    begin
        Initialize();
        Host.OpenView();
        // Not in a TryFunction: the action writes to the database.
        Host.Build.Invoke();
        Found := Host.Lines.First();
        Observer.Observe('walk first', Format(Found));
        Observer.Observe('walk value', Host.Lines.ComponentNo.Value());
        // Next until the value is empty (the blank line) or Next answers No.
        for i := 1 to 6 do
            if Found and (Host.Lines.ComponentNo.Value() <> '') then begin
                Found := Host.Lines.Next();
                Observer.Observe('walk next ' + Format(i), Format(Found));
                Observer.Observe('walk after next ' + Format(i), Host.Lines.ComponentNo.Value());
            end;
        Found := Host.Lines.Previous();
        Observer.Observe('previous', Format(Found));
        Observer.Observe('previous value', Host.Lines.ComponentNo.Value());
        Found := Host.Lines.Next();
        Observer.Observe('next after', Format(Found));
        Observer.Observe('next after value', Host.Lines.ComponentNo.Value());
        Host.Close();
        Observer.Expect('walk first', 'Yes');
        Observer.Expect('walk value', 'WHEEL');
        Observer.Expect('walk next 1', 'Yes');
        Observer.Expect('walk after next 1', 'SADDLE');
        Observer.Expect('walk next 2', 'Yes');
        Observer.Expect('walk after next 2', '');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous value', 'SADDLE');
        Observer.Expect('next after', 'Yes');
        Observer.Expect('next after value', '');
        Observer.Verify();
    end;

    [Test]
    procedure RangedRefill_NoTestFilter_BlankLineAfterFilteredRow()
    // CLAIM: after a refill that sets a Rec filter before CurrPage.Update(false), with no test filter, the walk is the filtered row, then the blank line.
    var
        Host: TestPage "PAG VBL Ranged Host";
        Found: Boolean;
        i: Integer;
    begin
        Initialize();
        Host.OpenView();
        Host.Build.Invoke();
        Found := Host.Lines.First();
        Observer.Observe('walk first', Format(Found));
        Observer.Observe('walk value', Host.Lines.ComponentNo.Value());
        for i := 1 to 6 do
            if Found then begin
                Found := Host.Lines.Next();
                Observer.Observe('walk next ' + Format(i), Format(Found));
                Observer.Observe('walk after next ' + Format(i), Host.Lines.ComponentNo.Value());
            end;
        Host.Close();
        Observer.Expect('walk first', 'Yes');
        Observer.Expect('walk value', 'SADDLE');
        Observer.Expect('walk next 1', 'Yes');
        Observer.Expect('walk after next 1', '');
        Observer.Expect('walk next 2', 'No');
        Observer.Expect('walk after next 2', '');
        Observer.Verify();
    end;

    local procedure Step(var Host: TestPage "LT NSPF Host"; Name: Text; What: Text)
    begin
        ClearLastError();
        if TryStep(Host, What) then
            Observer.Observe(Name, 'ok')
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryStep(var Host: TestPage "LT NSPF Host"; What: Text)
    begin
        case What of
            'build':
                Host.Build.Invoke();
            'quiet':
                Host.BuildQuiet.Invoke();
            'saddle':
                Host.Lines.Filter.SetFilter("Component No.", 'SADDLE');
            'clear':
                Host.Lines.Filter.SetFilter("Component No.", '');
            'wstar':
                Host.Lines.Filter.SetFilter("Component No.", 'W*');
            'key':
                Host.Lines.Filter.SetCurrentKey("Component No.");
            'descending':
                Host.Lines.Filter.Ascending(false);
            'setbell':
                Host.Lines.ComponentNo.SetValue('BELL');
            'close':
                Host.Close();
        end;
    end;

    [TryFunction]
    local procedure TryMove(var Host: TestPage "LT NSPF Host"; What: Text; var Found: Boolean)
    begin
        case What of
            'first':
                Found := Host.Lines.First();
            'next':
                Found := Host.Lines.Next();
            'previous':
                Found := Host.Lines.Previous();
            'last':
                Found := Host.Lines.Last();
            'gotosaddle':
                Found := Host.Lines.GoToKey(20000);
            'gotowheel':
                Found := Host.Lines.GoToKey(10000);
        end;
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT NSPF Host"; var Value: Text)
    begin
        Value := Host.Lines.ComponentNo.Value();
    end;

    // One move: its answer (or its error), then the value shown.
    local procedure Move(var Host: TestPage "LT NSPF Host"; Name: Text; What: Text) Found: Boolean
    begin
        ClearLastError();
        if TryMove(Host, What, Found) then
            Observer.Observe(Name, Format(Found))
        else begin
            Observer.ObserveError(Name);
            Found := false;
        end;
        Show(Host, Name + ' value');
    end;

    local procedure Walk(var Host: TestPage "LT NSPF Host"; Name: Text)
    begin
        Move(Host, Name + ' first', 'first');
        Rest(Host, Name);
    end;

    // Next until it answers No, six times at most.
    local procedure Rest(var Host: TestPage "LT NSPF Host"; Name: Text)
    var
        i: Integer;
    begin
        for i := 1 to 6 do
            if not Move(Host, Name + ' next ' + Format(i), 'next') then
                exit;
    end;

    local procedure Show(var Host: TestPage "LT NSPF Host"; Name: Text)
    var
        Value: Text;
    begin
        if TryRead(Host, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;
}
