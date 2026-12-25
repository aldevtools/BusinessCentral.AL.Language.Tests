// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-next-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 67489, pages 67490 and 67491 (NoSrcHostPartFilter.al); table 67497, pages 67497 and 67498
//
// The blank row a ListPart shows through OpenView when its host page has NO source table (from an al-runner issue, #11310;
// follows NoSrcHostPartFilterRows.al): what each TestPage call does on that row, and after a filter, key, order or second
// refill. Observe round: every test ends in Probe Observer Finish and fails with the values BC produced.
// Every test opens the host with OpenView and invokes Build once. A walk is First and the value shown, then Next and the
// value shown until Next answers No, six Next calls at most.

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
    procedure ValueFilter_BlankRow_Previous()
    // CLAIM: observe Previous on the blank row.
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
        Observer.Finish();
    end;

    [Test]
    procedure ValueFilter_BlankRow_First()
    // CLAIM: observe First on the blank row.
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
        Observer.Finish();
    end;

    [Test]
    procedure ValueFilter_BlankRow_Last()
    // CLAIM: observe Last on the blank row.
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
        Observer.Finish();
    end;

    [Test]
    procedure ValueFilter_BlankRow_GoToKeyShownRow()
    // CLAIM: observe GoToKey to the filtered row from the blank row.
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
        Observer.Finish();
    end;

    [Test]
    procedure ValueFilter_BlankRow_GoToKeyHiddenRow()
    // CLAIM: observe GoToKey to a filtered out row from the blank row.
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
        Observer.Finish();
    end;

    [Test]
    procedure ValueFilter_BlankRow_SetValue()
    // CLAIM: observe SetValue on the blank row.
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
        Observer.Finish();
    end;

    [Test]
    procedure ValueFilter_BlankRow_Close()
    // CLAIM: observe Close on the blank row.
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
        Observer.Finish();
    end;

    [Test]
    procedure ValueFilter_Last_NextNext()
    // CLAIM: observe Last then Next twice on a filtered part.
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
        Observer.Finish();
    end;

    [Test]
    procedure ValueFilter_NextWithoutFirst()
    // CLAIM: observe Next right after SetFilter.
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
        Observer.Finish();
    end;

    [Test]
    procedure ValueFilter_SetCurrentKey_Walk()
    // CLAIM: observe a walk after a value filter and SetCurrentKey.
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
        Observer.Finish();
    end;

    [Test]
    procedure ValueFilter_Descending_Walk()
    // CLAIM: observe a walk after a value filter and Ascending false.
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
        Observer.Finish();
    end;

    [Test]
    procedure NoFilter_Walk()
    // CLAIM: observe a walk with no filter call.
    var
        Host: TestPage "LT NSPF Host";
    begin
        Initialize();
        Host.OpenView();
        Step(Host, 'build', 'build');
        Walk(Host, 'walk');
        Step(Host, 'close', 'close');
        Observer.Finish();
    end;

    [Test]
    procedure ValueFilter_BuildQuiet_Walk()
    // CLAIM: observe a walk after a refill without Update, filter kept.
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
        Observer.Finish();
    end;

    [Test]
    procedure ValueFilter_BuildQuiet_Cleared_Walk()
    // CLAIM: observe a walk after a refill without Update and a cleared filter.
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
        Observer.Finish();
    end;

    [Test]
    procedure ValueFilter_BuildQuiet_Wildcard_Walk()
    // CLAIM: observe a walk after a refill without Update and a filter W*.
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
        Observer.Finish();
    end;

    [Test]
    procedure StoredPart_ValueFilter_Walk()
    // CLAIM: observe a walk over a value filter on a part over a stored table that is empty at open.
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
        Observer.Finish();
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
