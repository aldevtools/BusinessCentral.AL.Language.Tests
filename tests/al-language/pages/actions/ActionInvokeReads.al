// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-close-method
// Scope: in-scope (Cloud). TestPage.
// Fixtures used: Probe Observer (codeunit 69160); own table 96046, log codeunit 96047, page 96048, test codeunit 96049
// Probe (found while measuring al-runner PR 10521, review round 5): what a Card opened by OpenEdit runs when the test invokes one of
//   its actions: whether OnAfterGetRecord runs before the action and after it, for an action that only logs and for one that calls
//   CurrPage.Close(), right after the open and after a SetValue of a control bound to a page variable. The reading is the log.
//   Log: G = OnAfterGetRecord, V = the variable control's OnValidate, A = the action's first step, B = its step after CurrPage.Close(),
//   X = OnClosePage.
//   The literals were written from al-runner's values; the corpus CI legs measure them.
// BC versions: 27, 28, 29 (measured by the corpus CI)

// local object: the rows the card shows.
table 96046 "LT AIR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
    }

    keys { key(PK; Code) { Clustered = true; } }
}

// local object: the log the cells read.
codeunit 96047 "LT AIR Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

// local object: the triggers and actions are what is under test.
page 96048 "LT AIR Card"
{
    PageType = Card;
    SourceTable = "LT AIR Row";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Kind; Kind)
            {
                ApplicationArea = All;
                trigger OnValidate()
                begin
                    Log.Add('V');
                end;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LogOnly)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('A');
                end;
            }
            action(CloseIt)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('A');
                    CurrPage.Close();
                    Log.Add('B');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('G');
    end;

    trigger OnClosePage()
    begin
        Log.Add('X');
    end;

    var
        Log: Codeunit "LT AIR Log";
        Kind: Integer;
}

codeunit 96049 "LT AIR Action Reads"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT AIR Log";

    local procedure Initialize()
    var
        Row: Record "LT AIR Row";
    begin
        Row.DeleteAll();
        Row.Code := 'A';
        Row.Insert();
        Log.Take();
    end;

    // Opens the card by OpenEdit, sets the variable control first when SetFirst, invokes the action (Close: CloseIt, else LogOnly),
    // then reads Code and closes the card if it is still open. Observes the log of each step.
    local procedure Run(SetFirst: Boolean; Close: Boolean; ExpectOpen: Text; ExpectSet: Text; ExpectInvoke: Text; ExpectAfter: Text)
    var
        Card: TestPage "LT AIR Card";
        Observer: Codeunit "Probe Observer";
        After: Text;
    begin
        Card.OpenEdit();
        Observer.Observe('open', Log.Take());
        if SetFirst then
            if not TrySet(Card) then
                Log.Add('error=' + GetLastErrorText());
        Observer.Observe('set', Log.Take());
        if not TryInvoke(Card, Close) then
            Log.Add('error=' + GetLastErrorText());
        Observer.Observe('invoke', Log.Take());
        if TryReadCode(Card) then begin
            After := 'open';
            Card.Close();
        end else
            After := GetLastErrorText();
        Observer.Observe('after', After + '|' + Log.Take());
        Observer.Expect('open', ExpectOpen);
        Observer.Expect('set', ExpectSet);
        Observer.Expect('invoke', ExpectInvoke);
        Observer.Expect('after', ExpectAfter);
        Observer.Verify();
    end;

    // Each step runs in a TryFunction, so an error of one keeps the logs of the steps before it (logged as error=<text>).
    [TryFunction]
    local procedure TrySet(var Card: TestPage "LT AIR Card")
    begin
        Card.Kind.SetValue(1);
    end;

    [TryFunction]
    local procedure TryInvoke(var Card: TestPage "LT AIR Card"; Close: Boolean)
    begin
        if Close then
            Card.CloseIt.Invoke()
        else
            Card.LogOnly.Invoke();
    end;

    [TryFunction]
    local procedure TryReadCode(var Card: TestPage "LT AIR Card")
    begin
        if Card.Code.Value() = '' then;
    end;

    [Test]
    procedure Card_OpenEdit_InvokeLogOnly()
    begin
        Initialize();
        Run(false, false, 'G;', '', 'G;A;G;G;', 'open|X;');
    end;

    [Test]
    procedure Card_OpenEdit_InvokeCurrPageClose()
    begin
        Initialize();
        Run(false, true, 'G;', '', 'G;A;X;B;G;', 'The TestPage is not open.|');
    end;

    [Test]
    procedure Card_OpenEdit_SetVariable_ThenInvokeLogOnly()
    begin
        Initialize();
        Run(true, false, 'G;', 'V;', 'G;A;G;G;', 'open|X;');
    end;

    [Test]
    procedure Card_OpenEdit_SetVariable_ThenInvokeCurrPageClose()
    begin
        Initialize();
        Run(true, true, 'G;', 'V;', 'G;A;X;B;G;', 'The TestPage is not open.|');
    end;
}
