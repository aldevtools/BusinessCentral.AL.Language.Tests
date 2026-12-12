// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-close-method
// Scope: in-scope (Cloud). TestPage.
// Fixtures used: Probe Observer (codeunit 69160); own table 96046, log codeunit 96047, pages 96048, 96050, 96051 and 96052, test codeunit 96049
// Probe (found while measuring al-runner PR 10521, review round 5): what a Card opened by OpenEdit runs when the test invokes one of
//   its actions: whether OnAfterGetRecord runs before the action and after it, for an action that only logs and for one that calls
//   CurrPage.Close(), right after the open and after a SetValue of a control bound to a page variable. The reading is the log.
//   Log: G = OnAfterGetRecord, V = the variable control's OnValidate, A = the action's first step, B = its step after CurrPage.Close(),
//   X = OnClosePage.
//   Round 2 asks the same of a ListPlus page: without a part (96052), with a ListPart (96050 with 96051, L = the part's
//   OnAfterGetRecord), after a SetValue whose OnValidate asks the part's CurrPage.Update(false) (U = the ask), and with the page's
//   own OnAfterGetRecord asking that Update (HostAsks), as the host of corpus PR 2155 does. al-runner
//   PR 10521's probe (corpus PR 2155, the CloseAction cells) shows BC running no OnAfterGetRecord of such a host before its action.
//   Result (round 1, run 48830053637 on e5dbdbb, alike on BC 27.5, 28.5 and 29.0): the Card runs OnAfterGetRecord before the action,
//   twice after a plain one and once after CurrPage.Close(), with or without the SetValue before it: the 4 Card cells, written from
//   al-runner's values, are green.
//   Result (round 2, run 48848761909 on 613af74, alike on BC 27.5, 28.5 and 29.0): the bare ListPlus and the ListPlus with a part,
//   with or without a SetValue that asks nothing, run OnAfterGetRecord before the action as the Card does (6 cells green). The part's
//   own CurrPage.Update(false), asked from the host's OnValidate, runs the part's OnAfterGetRecord at once (set V;U;L;), and the
//   host's OnAfterGetRecord asking it makes the open read the part twice (G;U;L;L;). Run 48853811956 on e226c4d (the summary,
//   observed first, holds every step; alike on BC 27.5, 28.5 and 29.0) shows the rest: each Update the host's OnAfterGetRecord asks
//   around a plain action reads the part at once (G;U;A;G;U;L;G;U;L;), and the host still runs OnAfterGetRecord before the action,
//   also before CurrPage.Close() after a SetValue that asked the part's Update (G;U;A;X;B;G;U;). So a ListPlus host with a plain
//   ListPart reads its row before an action as the Card does; al-runner reads the part only later. Every cell now asserts BC.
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

    // Round 2: whether OnAfterGetRecord of page 96050 asks its part's CurrPage.Update(false).
    procedure SetHostAsks(NewHostAsks: Boolean)
    begin
        AsksFromHost := NewHostAsks;
    end;

    procedure HostAsks(): Boolean
    begin
        exit(AsksFromHost);
    end;

    var
        AsksFromHost: Boolean;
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

// local object: a ListPlus page with the Card's triggers and actions, and a ListPart (round 2).
page 96050 "LT AIR Plus"
{
    PageType = ListPlus;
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
                    if Kind = 2 then
                        CurrPage.Lines.Page.AskUpdate();
                end;
            }
            part(Lines; "LT AIR Lines") { ApplicationArea = All; }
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
        if Log.HostAsks() then
            CurrPage.Lines.Page.AskUpdate();
    end;

    trigger OnClosePage()
    begin
        Log.Add('X');
    end;

    var
        Log: Codeunit "LT AIR Log";
        Kind: Integer;
}

// local object: the ListPart of page 96050 (round 2).
page 96051 "LT AIR Lines"
{
    PageType = ListPart;
    SourceTable = "LT AIR Row";
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('L');
    end;

    procedure AskUpdate()
    begin
        Log.Add('U');
        CurrPage.Update(false);
    end;

    var
        Log: Codeunit "LT AIR Log";
}

// local object: a ListPlus page without a part (round 2).
page 96052 "LT AIR Plus Bare"
{
    PageType = ListPlus;
    SourceTable = "LT AIR Row";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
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
        Log.SetHostAsks(false);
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

    // Round 2: the same steps on ListPlus page 96050 (SetKind 0: no SetValue). The summary, observed first, holds every step's log,
    // so a cell that differs shows all of BC's steps at once.
    local procedure RunPlus(SetKind: Integer; Close: Boolean; ExpectOpen: Text; ExpectSet: Text; ExpectInvoke: Text; ExpectAfter: Text)
    var
        Plus: TestPage "LT AIR Plus";
        Observer: Codeunit "Probe Observer";
        Opened: Text;
        SetLog: Text;
        Invoked: Text;
        After: Text;
    begin
        Plus.OpenEdit();
        Opened := Log.Take();
        if SetKind <> 0 then
            if not TrySetPlus(Plus, SetKind) then
                Log.Add('error=' + GetLastErrorText());
        SetLog := Log.Take();
        if not TryInvokePlus(Plus, Close) then
            Log.Add('error=' + GetLastErrorText());
        Invoked := Log.Take();
        if TryReadPlusCode(Plus) then begin
            After := 'open';
            Plus.Close();
        end else
            After := GetLastErrorText();
        After += '|' + Log.Take();
        Observer.Observe('summary', Opened + ' / ' + SetLog + ' / ' + Invoked + ' / ' + After);
        Observer.Observe('open', Opened);
        Observer.Observe('set', SetLog);
        Observer.Observe('invoke', Invoked);
        Observer.Observe('after', After);
        Observer.Expect('summary', ExpectOpen + ' / ' + ExpectSet + ' / ' + ExpectInvoke + ' / ' + ExpectAfter);
        Observer.Expect('open', ExpectOpen);
        Observer.Expect('set', ExpectSet);
        Observer.Expect('invoke', ExpectInvoke);
        Observer.Expect('after', ExpectAfter);
        Observer.Verify();
    end;

    // Round 2: the same steps on ListPlus page 96052, without a SetValue.
    local procedure RunBare(Close: Boolean; ExpectOpen: Text; ExpectInvoke: Text; ExpectAfter: Text)
    var
        Bare: TestPage "LT AIR Plus Bare";
        Observer: Codeunit "Probe Observer";
        After: Text;
    begin
        Bare.OpenEdit();
        Observer.Observe('open', Log.Take());
        if not TryInvokeBare(Bare, Close) then
            Log.Add('error=' + GetLastErrorText());
        Observer.Observe('invoke', Log.Take());
        if TryReadBareCode(Bare) then begin
            After := 'open';
            Bare.Close();
        end else
            After := GetLastErrorText();
        Observer.Observe('after', After + '|' + Log.Take());
        Observer.Expect('open', ExpectOpen);
        Observer.Expect('invoke', ExpectInvoke);
        Observer.Expect('after', ExpectAfter);
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetPlus(var Plus: TestPage "LT AIR Plus"; SetKind: Integer)
    begin
        Plus.Kind.SetValue(SetKind);
    end;

    [TryFunction]
    local procedure TryInvokePlus(var Plus: TestPage "LT AIR Plus"; Close: Boolean)
    begin
        if Close then
            Plus.CloseIt.Invoke()
        else
            Plus.LogOnly.Invoke();
    end;

    [TryFunction]
    local procedure TryReadPlusCode(var Plus: TestPage "LT AIR Plus")
    begin
        if Plus.Code.Value() = '' then;
    end;

    [TryFunction]
    local procedure TryInvokeBare(var Bare: TestPage "LT AIR Plus Bare"; Close: Boolean)
    begin
        if Close then
            Bare.CloseIt.Invoke()
        else
            Bare.LogOnly.Invoke();
    end;

    [TryFunction]
    local procedure TryReadBareCode(var Bare: TestPage "LT AIR Plus Bare")
    begin
        if Bare.Code.Value() = '' then;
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

    [Test]
    procedure ListPlusBare_OpenEdit_InvokeLogOnly()
    begin
        Initialize();
        RunBare(false, 'G;', 'G;A;G;G;', 'open|X;');
    end;

    [Test]
    procedure ListPlusBare_OpenEdit_InvokeCurrPageClose()
    begin
        Initialize();
        RunBare(true, 'G;', 'G;A;X;B;G;', 'The TestPage is not open.|');
    end;

    [Test]
    procedure ListPlusWithPart_OpenEdit_InvokeLogOnly()
    begin
        Initialize();
        RunPlus(0, false, 'G;L;', '', 'G;A;G;G;L;', 'open|X;');
    end;

    [Test]
    procedure ListPlusWithPart_OpenEdit_InvokeCurrPageClose()
    begin
        Initialize();
        RunPlus(0, true, 'G;L;', '', 'G;A;X;B;G;', 'The TestPage is not open.|');
    end;

    [Test]
    procedure ListPlusWithPart_OpenEdit_SetVariable_ThenInvokeLogOnly()
    begin
        Initialize();
        RunPlus(1, false, 'G;L;', 'V;', 'G;A;G;G;L;', 'open|X;');
    end;

    [Test]
    procedure ListPlusWithPart_OpenEdit_SetVariable_ThenInvokeCurrPageClose()
    begin
        Initialize();
        RunPlus(1, true, 'G;L;', 'V;', 'G;A;X;B;G;', 'The TestPage is not open.|');
    end;

    [Test]
    procedure ListPlusWithPart_OpenEdit_SetPartUpdate_ThenInvokeLogOnly()
    begin
        Initialize();
        RunPlus(2, false, 'G;L;', 'V;U;L;', 'G;A;G;G;L;', 'open|X;');
    end;

    [Test]
    procedure ListPlusWithPart_OpenEdit_SetPartUpdate_ThenInvokeCurrPageClose()
    begin
        Initialize();
        RunPlus(2, true, 'G;L;', 'V;U;L;', 'G;A;X;B;G;', 'The TestPage is not open.|');
    end;

    [Test]
    procedure ListPlusWithPart_HostAsks_OpenEdit_InvokeLogOnly()
    begin
        Initialize();
        Log.SetHostAsks(true);
        RunPlus(0, false, 'G;U;L;L;', '', 'G;U;A;G;U;L;G;U;L;', 'open|X;');
    end;

    [Test]
    procedure ListPlusWithPart_HostAsks_OpenEdit_InvokeCurrPageClose()
    begin
        Initialize();
        Log.SetHostAsks(true);
        RunPlus(0, true, 'G;U;L;L;', '', 'G;U;A;X;B;G;U;', 'The TestPage is not open.|');
    end;

    [Test]
    procedure ListPlusWithPart_HostAsks_OpenEdit_SetPartUpdate_ThenInvokeLogOnly()
    begin
        Initialize();
        Log.SetHostAsks(true);
        RunPlus(2, false, 'G;U;L;L;', 'V;U;L;', 'G;U;A;G;U;L;G;U;L;', 'open|X;');
    end;

    [Test]
    procedure ListPlusWithPart_HostAsks_OpenEdit_SetPartUpdate_ThenInvokeCurrPageClose()
    begin
        Initialize();
        Log.SetHostAsks(true);
        RunPlus(2, true, 'G;U;L;L;', 'V;U;L;', 'G;U;A;X;B;G;U;', 'The TestPage is not open.|');
    end;
}
