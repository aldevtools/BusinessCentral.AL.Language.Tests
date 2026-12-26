// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setcurrentkey-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 67493 (NoSrcHostPartFilterRows.al); pages 67414 and 67415
//
// TestPage SetCurrentKey as the first part call after a second refill of a ListPart over a temporary table whose host page has
// NO source table (from an al-runner issue, #11953; follows NoSrcHostPartFilter.al and NoSrcHostPartRefillGaps.al). Every test
// opens the host with OpenEdit, invokes Build (WHEEL and SADDLE, then CurrPage.Update(false)), sets a filter SADDLE, takes a
// First, invokes a second action and calls SetCurrentKey. A walk is First and the value shown, then Next and the value shown
// until Next answers No.
// Result: the same values on BC 27.5, 28.5 and 29.0, no version guard. Every call and every Close succeeds. A blank line
//   below is Next answering Yes with an empty value; the Next after it answers No.
//   SetCurrentKey("Component No.") shows every row of the refilled part by Component No., then the blank line, the rows the
//   SADDLE filter hid included: after three rows BOLT, SADDLE, WHEEL; after six BELL, BOLT, NUT, SADDLE, SEAT, WHEEL; after
//   forty P01 to P38, SADDLE, WHEEL. After a refill that leaves no row First and Next answer No.
//   A second action that writes SADDLE after CurrPage.Update(false) shows the same as one that writes both rows before it:
//   SADDLE, WHEEL, blank.
//   SetCurrentKey("Line No.") walks WHEEL, SADDLE, blank; SetCurrentKey("Component No.", "Line No."), for which the table
//   declares no key, walks SADDLE, WHEEL, blank.
// Not measured: OpenView, a first look other than First alone (NoSrcHostPartRefillGaps.al has more for two rows), other row
// counts (that file has one and five), equal values of "Component No.", Ascending, other keys or fields, a filter other than
// SADDLE, a delete or modify after CurrPage.Update, a late insert of other rows, a walk after the key call where the part
// was not refilled, a part over a stored table, and other page types for host or part.

// local object: the part's refills, also one that writes a row after CurrPage.Update, are the shape under test.
page 67414 "PAG KRG Part"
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
    begin
        Fill(Rows);
        CurrPage.Update(false);
    end;

    // SADDLE is written after CurrPage.Update.
    procedure RefillLate()
    begin
        Fill('WHEEL');
        CurrPage.Update(false);
        AddLine(20000, 'SADDLE');
    end;

    local procedure Fill(Rows: Text)
    var
        Name: Text;
        LineNo: Integer;
    begin
        Rec.Reset();
        Rec.DeleteAll();
        foreach Name in Rows.Split(',') do
            if Name <> '' then begin
                LineNo += 10000;
                AddLine(LineNo, CopyStr(Name, 1, 20));
            end;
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
page 67415 "PAG KRG Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "PAG KRG Part") { ApplicationArea = All; }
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
            action(BuildNone)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill('');
                end;
            }
            action(BuildThree)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill('WHEEL,SADDLE,BOLT');
                end;
            }
            action(BuildSix)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill('WHEEL,SADDLE,BOLT,NUT,SEAT,BELL');
                end;
            }
            // WHEEL, SADDLE, then P38 down to P01: forty rows.
            action(BuildForty)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Rows: Text;
                    i: Integer;
                begin
                    Rows := 'WHEEL,SADDLE';
                    for i := 38 downto 1 do
                        if i < 10 then
                            Rows += ',P0' + Format(i)
                        else
                            Rows += ',P' + Format(i);
                    CurrPage.Lines.Page.Refill(Rows);
                end;
            }
            action(BuildLate)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.RefillLate();
                end;
            }
        }
    }
}

codeunit 67414 "PAG KRG Tests"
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
    procedure ComponentKey_RefillToNoRow_FirstAnswersNo()
    // CLAIM: after a second refill that leaves no row, SetCurrentKey on Component No. leaves First and Next answering No.
    var
        Host: TestPage "PAG KRG Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        FirstOnly(Host, 'saddle');
        Step(Host, 'second', 'none');
        Step(Host, 'key', 'key');
        Walk(Host, 'walk');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('second', 'ok');
        Observer.Expect('key', 'ok');
        Observer.Expect('walk first', 'No');
        Observer.Expect('walk value', '');
        Observer.Expect('walk next 1', 'No');
        Observer.Expect('walk after next 1', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure ComponentKey_RefillToThreeRows_WalksAllByComponent()
    // CLAIM: after a second refill of three rows, SetCurrentKey on Component No. walks all three by Component No., then the blank line.
    var
        Host: TestPage "PAG KRG Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        FirstOnly(Host, 'saddle');
        Step(Host, 'second', 'three');
        Step(Host, 'key', 'key');
        Walk(Host, 'walk');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('second', 'ok');
        Observer.Expect('key', 'ok');
        Observer.Expect('walk first', 'Yes');
        Observer.Expect('walk value', 'BOLT');
        Observer.Expect('walk next 1', 'Yes');
        Observer.Expect('walk after next 1', 'SADDLE');
        Observer.Expect('walk next 2', 'Yes');
        Observer.Expect('walk after next 2', 'WHEEL');
        Observer.Expect('walk next 3', 'Yes');
        Observer.Expect('walk after next 3', '');
        Observer.Expect('walk next 4', 'No');
        Observer.Expect('walk after next 4', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure ComponentKey_RefillToSixRows_WalksAllByComponent()
    // CLAIM: after a second refill of six rows, SetCurrentKey on Component No. walks all six by Component No., then the blank line.
    var
        Host: TestPage "PAG KRG Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        FirstOnly(Host, 'saddle');
        Step(Host, 'second', 'six');
        Step(Host, 'key', 'key');
        Walk(Host, 'walk');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('second', 'ok');
        Observer.Expect('key', 'ok');
        Observer.Expect('walk first', 'Yes');
        Observer.Expect('walk value', 'BELL');
        Observer.Expect('walk next 1', 'Yes');
        Observer.Expect('walk after next 1', 'BOLT');
        Observer.Expect('walk next 2', 'Yes');
        Observer.Expect('walk after next 2', 'NUT');
        Observer.Expect('walk next 3', 'Yes');
        Observer.Expect('walk after next 3', 'SADDLE');
        Observer.Expect('walk next 4', 'Yes');
        Observer.Expect('walk after next 4', 'SEAT');
        Observer.Expect('walk next 5', 'Yes');
        Observer.Expect('walk after next 5', 'WHEEL');
        Observer.Expect('walk next 6', 'Yes');
        Observer.Expect('walk after next 6', '');
        Observer.Expect('walk next 7', 'No');
        Observer.Expect('walk after next 7', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure ComponentKey_RefillToFortyRows_WalksAllByComponent()
    // CLAIM: after a second refill of forty rows, SetCurrentKey on Component No. walks all forty by Component No., then the blank line.
    var
        Host: TestPage "PAG KRG Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        FirstOnly(Host, 'saddle');
        Step(Host, 'second', 'forty');
        Step(Host, 'key', 'key');
        WalkInOne(Host, 'walk');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('second', 'ok');
        Observer.Expect('key', 'ok');
        Observer.Expect('walk first', 'Yes');
        Observer.Expect('walk value', 'P01');
        Observer.Expect('walk nexts', 'Yes=P02;Yes=P03;Yes=P04;Yes=P05;Yes=P06;Yes=P07;Yes=P08;Yes=P09;Yes=P10;Yes=P11;Yes=P12;Yes=P13;Yes=P14;Yes=P15;Yes=P16;Yes=P17;Yes=P18;Yes=P19;Yes=P20;Yes=P21;Yes=P22;Yes=P23;Yes=P24;Yes=P25;Yes=P26;Yes=P27;Yes=P28;Yes=P29;Yes=P30;Yes=P31;Yes=P32;Yes=P33;Yes=P34;Yes=P35;Yes=P36;Yes=P37;Yes=P38;Yes=SADDLE;Yes=WHEEL;Yes=;No=;');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure ComponentKey_RowInsertedAfterUpdate_ShowsBothRows()
    // CLAIM: a row the second action inserts after CurrPage.Update(false) shows under SetCurrentKey with the row written before it.
    var
        Host: TestPage "PAG KRG Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        FirstOnly(Host, 'saddle');
        Step(Host, 'second', 'late');
        Step(Host, 'key', 'key');
        Walk(Host, 'walk');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('second', 'ok');
        Observer.Expect('key', 'ok');
        Observer.Expect('walk first', 'Yes');
        Observer.Expect('walk value', 'SADDLE');
        Observer.Expect('walk next 1', 'Yes');
        Observer.Expect('walk after next 1', 'WHEEL');
        Observer.Expect('walk next 2', 'Yes');
        Observer.Expect('walk after next 2', '');
        Observer.Expect('walk next 3', 'No');
        Observer.Expect('walk after next 3', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    // The control of the late insert above, on the same page objects. The same steps are pinned on other objects by
    // EditHost_SetCurrentKeyAfterRefill_FirstOnlyLook_ShowsBothRows (NoSrcHostPartRefillGaps.al:191, codeunit 67408).
    [Test]
    procedure ComponentKey_RowsInsertedBeforeUpdate_ShowsBothRows()
    // CLAIM: two rows inserted before CurrPage.Update(false) show under SetCurrentKey by Component No..
    var
        Host: TestPage "PAG KRG Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        FirstOnly(Host, 'saddle');
        Step(Host, 'second', 'build');
        Step(Host, 'key', 'key');
        Walk(Host, 'walk');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('second', 'ok');
        Observer.Expect('key', 'ok');
        Observer.Expect('walk first', 'Yes');
        Observer.Expect('walk value', 'SADDLE');
        Observer.Expect('walk next 1', 'Yes');
        Observer.Expect('walk after next 1', 'WHEEL');
        Observer.Expect('walk next 2', 'Yes');
        Observer.Expect('walk after next 2', '');
        Observer.Expect('walk next 3', 'No');
        Observer.Expect('walk after next 3', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure PrimaryKey_CallAndClose_Succeeds()
    // CLAIM: SetCurrentKey on the primary key right after a second refill succeeds, and so does Close.
    var
        Host: TestPage "PAG KRG Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        FirstOnly(Host, 'saddle');
        Step(Host, 'second', 'build');
        Step(Host, 'key', 'lineno');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('second', 'ok');
        Observer.Expect('key', 'ok');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure PrimaryKey_Walk_ShowsPrimaryKeyOrder()
    // CLAIM: SetCurrentKey on the primary key right after a second refill walks the rows in primary key order, then the blank line.
    var
        Host: TestPage "PAG KRG Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        FirstOnly(Host, 'saddle');
        Step(Host, 'second', 'build');
        Step(Host, 'key', 'lineno');
        Walk(Host, 'walk');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('second', 'ok');
        Observer.Expect('key', 'ok');
        Observer.Expect('walk first', 'Yes');
        Observer.Expect('walk value', 'WHEEL');
        Observer.Expect('walk next 1', 'Yes');
        Observer.Expect('walk after next 1', 'SADDLE');
        Observer.Expect('walk next 2', 'Yes');
        Observer.Expect('walk after next 2', '');
        Observer.Expect('walk next 3', 'No');
        Observer.Expect('walk after next 3', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure CompositeKey_CallAndClose_Succeeds()
    // CLAIM: SetCurrentKey on Component No., Line No. right after a second refill succeeds, and so does Close.
    var
        Host: TestPage "PAG KRG Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        FirstOnly(Host, 'saddle');
        Step(Host, 'second', 'build');
        Step(Host, 'key', 'composite');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('second', 'ok');
        Observer.Expect('key', 'ok');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure CompositeKey_Walk_ShowsComponentOrder()
    // CLAIM: SetCurrentKey on Component No., Line No. right after a second refill walks the rows by Component No., then the blank line.
    var
        Host: TestPage "PAG KRG Host";
    begin
        Initialize();
        Host.OpenEdit();
        Step(Host, 'build', 'build');
        Step(Host, 'saddle', 'saddle');
        FirstOnly(Host, 'saddle');
        Step(Host, 'second', 'build');
        Step(Host, 'key', 'composite');
        Walk(Host, 'walk');
        Step(Host, 'close', 'close');
        Observer.Expect('build', 'ok');
        Observer.Expect('saddle', 'ok');
        Observer.Expect('saddle first', 'Yes');
        Observer.Expect('saddle value', 'SADDLE');
        Observer.Expect('second', 'ok');
        Observer.Expect('key', 'ok');
        Observer.Expect('walk first', 'Yes');
        Observer.Expect('walk value', 'SADDLE');
        Observer.Expect('walk next 1', 'Yes');
        Observer.Expect('walk after next 1', 'WHEEL');
        Observer.Expect('walk next 2', 'Yes');
        Observer.Expect('walk after next 2', '');
        Observer.Expect('walk next 3', 'No');
        Observer.Expect('walk after next 3', '');
        Observer.Expect('close', 'ok');
        Observer.Verify();
    end;

    local procedure Step(var Host: TestPage "PAG KRG Host"; Name: Text; What: Text)
    begin
        ClearLastError();
        if TryStep(Host, What) then
            Observer.Observe(Name, 'ok')
        else
            Observer.ObserveError(Name);
    end;

    [TryFunction]
    local procedure TryStep(var Host: TestPage "PAG KRG Host"; What: Text)
    begin
        case What of
            'build':
                Host.Build.Invoke();
            'none':
                Host.BuildNone.Invoke();
            'three':
                Host.BuildThree.Invoke();
            'six':
                Host.BuildSix.Invoke();
            'forty':
                Host.BuildForty.Invoke();
            'late':
                Host.BuildLate.Invoke();
            'saddle':
                Host.Lines.Filter.SetFilter("Component No.", 'SADDLE');
            'key':
                Host.Lines.Filter.SetCurrentKey("Component No.");
            'lineno':
                Host.Lines.Filter.SetCurrentKey("Line No.");
            'composite':
                Host.Lines.Filter.SetCurrentKey("Component No.", "Line No.");
            'close':
                Host.Close();
        end;
    end;

    [TryFunction]
    local procedure TryFirst(var Host: TestPage "PAG KRG Host"; var Found: Boolean)
    begin
        Found := Host.Lines.First();
    end;

    [TryFunction]
    local procedure TryNext(var Host: TestPage "PAG KRG Host"; var Found: Boolean)
    begin
        Found := Host.Lines.Next();
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "PAG KRG Host"; var Value: Text)
    begin
        Value := Host.Lines.ComponentNo.Value();
    end;

    // First and the value shown.
    local procedure FirstOnly(var Host: TestPage "PAG KRG Host"; Name: Text)
    var
        Found: Boolean;
    begin
        if TryFirst(Host, Found) then
            Observer.Observe(Name + ' first', Format(Found))
        else
            Observer.ObserveError(Name + ' first');
        Show(Host, Name + ' value');
    end;

    // First and the value shown, then Next and the value shown until Next answers No, ten times at most.
    local procedure Walk(var Host: TestPage "PAG KRG Host"; Name: Text)
    var
        Found: Boolean;
        i: Integer;
    begin
        FirstOnly(Host, Name);
        for i := 1 to 10 do begin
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

    // The same walk as one observation (answer=value for each Next), for many rows: sixty Next calls at most.
    local procedure WalkInOne(var Host: TestPage "PAG KRG Host"; Name: Text)
    var
        Found: Boolean;
        Value: Text;
        Steps: Text;
        i: Integer;
    begin
        FirstOnly(Host, Name);
        for i := 1 to 60 do begin
            if not TryNext(Host, Found) then begin
                Observer.ObserveError(Name + ' next ' + Format(i));
                Found := false;
            end;
            if not TryRead(Host, Value) then
                Value := '<read error>';
            Steps += Format(Found) + '=' + Value + ';';
            if not Found then
                break;
        end;
        Observer.Observe(Name + ' nexts', Steps);
    end;

    local procedure Show(var Host: TestPage "PAG KRG Host"; Name: Text)
    var
        Value: Text;
    begin
        if TryRead(Host, Value) then
            Observer.Observe(Name, Value)
        else
            Observer.ObserveError(Name);
    end;
}
