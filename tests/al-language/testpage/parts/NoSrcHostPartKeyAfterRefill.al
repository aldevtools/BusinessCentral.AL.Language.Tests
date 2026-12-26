// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setcurrentkey-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 67493 (NoSrcHostPartFilterRows.al); pages 67414 and 67415
//
// TestPage SetCurrentKey as the first part call after a second refill of a ListPart over a temporary table whose host page has
// NO source table (from an al-runner issue, #11953; follows NoSrcHostPartFilter.al and NoSrcHostPartRefillGaps.al). Every test
// opens the host with OpenEdit, invokes Build (WHEEL and SADDLE, then CurrPage.Update(false)), sets a filter SADDLE, takes a
// First, invokes a second action and calls SetCurrentKey. A walk is First and the value shown, then Next and the value shown
// until Next answers No.
// Observe round: every test ends in Probe Observer Finish and fails with the values BC produced.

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
    procedure ComponentKey_RefillToNoRow()
    // CLAIM: observe SetCurrentKey on Component No. after a second refill that leaves no row.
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
        Observer.Finish();
    end;

    [Test]
    procedure ComponentKey_RefillToThreeRows()
    // CLAIM: observe SetCurrentKey on Component No. after a second refill that leaves three rows.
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
        Observer.Finish();
    end;

    [Test]
    procedure ComponentKey_RefillToSixRows()
    // CLAIM: observe SetCurrentKey on Component No. after a second refill that leaves six rows.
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
        Observer.Finish();
    end;

    [Test]
    procedure ComponentKey_RefillToFortyRows()
    // CLAIM: observe SetCurrentKey on Component No. after a second refill that leaves forty rows.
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
        Observer.Finish();
    end;

    [Test]
    procedure ComponentKey_RowInsertedAfterUpdate()
    // CLAIM: observe SetCurrentKey on Component No. when the second action inserts SADDLE after CurrPage.Update.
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
        Observer.Finish();
    end;

    [Test]
    procedure ComponentKey_RowsInsertedBeforeUpdate()
    // CLAIM: observe the control: the same two rows, both inserted before CurrPage.Update.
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
        Observer.Finish();
    end;

    [Test]
    procedure PrimaryKey_CallAndClose()
    // CLAIM: observe SetCurrentKey on the primary key after a second refill, then Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure PrimaryKey_Walk()
    // CLAIM: observe SetCurrentKey on the primary key after a second refill, then a walk.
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
        Observer.Finish();
    end;

    [Test]
    procedure CompositeKey_CallAndClose()
    // CLAIM: observe SetCurrentKey on Component No., Line No. after a second refill, then Close.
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
        Observer.Finish();
    end;

    [Test]
    procedure CompositeKey_Walk()
    // CLAIM: observe SetCurrentKey on Component No., Line No. after a second refill, then a walk.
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
        Observer.Finish();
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
