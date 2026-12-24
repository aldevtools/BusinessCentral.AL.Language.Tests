// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 67493, pages 67494 and 67495
//
// Row counts of a TestPage filter on a ListPart over a temporary table whose host page has NO source table (from an al-runner
// issue, #11239; follows NoSrcHostPartFilter.al).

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
        foreach Name in Rows.Split(',') do begin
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
    procedure EditHost_ValueFilterNoRow_PartRows()
    // CLAIM: a value filter that matches no row of the refilled part, after a second action, through OpenEdit.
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
        Observer.Finish();
    end;

    [Test]
    procedure ViewHost_ValueFilterNoRow_PartRows()
    // CLAIM: a value filter that matches no row of the refilled part, after a second action, through OpenView.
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
        Observer.Finish();
    end;

    [Test]
    procedure EditHost_ValueFilterTwoRows_PartRows()
    // CLAIM: a value filter that matches two rows of the refilled part, after a second action, through OpenEdit.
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
        Observer.Finish();
    end;

    [Test]
    procedure ViewHost_ValueFilterTwoRows_PartRows()
    // CLAIM: a value filter that matches two rows of the refilled part, after a second action, through OpenView.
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
        Observer.Finish();
    end;

    [Test]
    procedure EditHost_ValueFilterFiveRows_PartRows()
    // CLAIM: a value filter that matches five rows of the refilled part, after a second action, through OpenEdit.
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
        Observer.Finish();
    end;

    [Test]
    procedure ViewHost_ValueFilterFiveRows_PartRows()
    // CLAIM: a value filter that matches five rows of the refilled part, after a second action, through OpenView.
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
        Observer.Finish();
    end;

    [Test]
    procedure EditHost_ClearedFilterOneRow_PartRows()
    // CLAIM: a cleared filter over a part refilled with one row, after a second action, through OpenEdit.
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
        Observer.Finish();
    end;

    [Test]
    procedure ViewHost_ClearedFilterOneRow_PartRows()
    // CLAIM: a cleared filter over a part refilled with one row, after a second action, through OpenView.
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
        Observer.Finish();
    end;

    [Test]
    procedure EditHost_ClearedFilterFiveRows_PartRows()
    // CLAIM: a cleared filter over a part refilled with five rows, after a second action, through OpenEdit.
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
        Observer.Finish();
    end;

    [Test]
    procedure ViewHost_ClearedFilterFiveRows_PartRows()
    // CLAIM: a cleared filter over a part refilled with five rows, after a second action, through OpenView.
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
        Observer.Finish();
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
            'saddle':
                Host.Lines.Filter.SetFilter("Component No.", 'SADDLE');
            'wheel':
                Host.Lines.Filter.SetFilter("Component No.", 'WHEEL');
            'bell':
                Host.Lines.Filter.SetFilter("Component No.", 'BELL');
            'clear':
                Host.Lines.Filter.SetFilter("Component No.", '');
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

    // First and the value shown, then Next and the value shown until Next answers No, seven times at most.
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
        for i := 1 to 7 do begin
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
