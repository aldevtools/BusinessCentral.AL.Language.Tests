// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-lookupmode-method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: Assert; own objects 68963-68969
// Facts (pages of type List, Card, Worksheet and without PageType with a repeater): CloseAction in OnQueryClosePage and the result of RunModal follow the lookup mode the page had when it opened (OK and Cancel, or
//   LookupOK and LookupCancel), also after OnOpenPage or an action switched it, while CurrPage.LookupMode() reads the switched value.
//   A page opened without lookup mode offers no Cancel action after the switch. On a lookup page over no row, OK and Cancel after New() and
//   a typed value keep that record. Tracks al-runner issue 11568.
// BC versions: 27, 28, 29

// local object: the rows of the pages below
table 68963 "PGA LookupClose Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

// local object: holds what the page under test should do and what it saw
codeunit 68964 "PGA LookupClose Log"
{
    SingleInstance = true;

    var
        SwitchInOpen: Integer;
        Entries: Text;

    procedure Reset(NewSwitchInOpen: Integer)
    begin
        SwitchInOpen := NewSwitchInOpen;
        Entries := '';
    end;

    procedure SwitchMode(): Integer
    begin
        exit(SwitchInOpen);
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ' ';
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;

    procedure ActionName(Value: Action): Text
    begin
        case Value of
            Action::OK:
                exit('OK');
            Action::Cancel:
                exit('Cancel');
            Action::LookupOK:
                exit('LookupOK');
            Action::LookupCancel:
                exit('LookupCancel');
            else
                exit('other');
        end;
    end;
}

// local object: a List page that switches its lookup mode in OnOpenPage or in an action
page 68965 "PGA LookupClose List"
{
    PageType = List;
    SourceTable = "PGA LookupClose Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LookupOn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.LookupMode(true);
                    Log.Add('act(' + Format(CurrPage.LookupMode(), 0, 9) + ')');
                end;
            }
            action(LookupOff)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.LookupMode(false);
                    Log.Add('act(' + Format(CurrPage.LookupMode(), 0, 9) + ')');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('open(' + Format(CurrPage.LookupMode(), 0, 9) + ')');
        case Log.SwitchMode() of
            1:
                CurrPage.LookupMode(true);
            2:
                CurrPage.LookupMode(false);
        end;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('query(' + Log.ActionName(CloseAction) + ',' + Format(CurrPage.LookupMode(), 0, 9) + ')');
        exit(true);
    end;

    var
        Log: Codeunit "PGA LookupClose Log";
}

// local object: a Card page that switches its lookup mode in OnOpenPage or in an action
page 68966 "PGA LookupClose Card"
{
    PageType = Card;
    SourceTable = "PGA LookupClose Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LookupOn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.LookupMode(true);
                    Log.Add('act(' + Format(CurrPage.LookupMode(), 0, 9) + ')');
                end;
            }
            action(LookupOff)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.LookupMode(false);
                    Log.Add('act(' + Format(CurrPage.LookupMode(), 0, 9) + ')');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('open(' + Format(CurrPage.LookupMode(), 0, 9) + ')');
        case Log.SwitchMode() of
            1:
                CurrPage.LookupMode(true);
            2:
                CurrPage.LookupMode(false);
        end;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('query(' + Log.ActionName(CloseAction) + ',' + Format(CurrPage.LookupMode(), 0, 9) + ')');
        exit(true);
    end;

    var
        Log: Codeunit "PGA LookupClose Log";
}

// local object: a Worksheet page that switches its lookup mode in OnOpenPage or in an action
page 68967 "PGA LookupClose Worksheet"
{
    PageType = Worksheet;
    SourceTable = "PGA LookupClose Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LookupOn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.LookupMode(true);
                    Log.Add('act(' + Format(CurrPage.LookupMode(), 0, 9) + ')');
                end;
            }
            action(LookupOff)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.LookupMode(false);
                    Log.Add('act(' + Format(CurrPage.LookupMode(), 0, 9) + ')');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('open(' + Format(CurrPage.LookupMode(), 0, 9) + ')');
        case Log.SwitchMode() of
            1:
                CurrPage.LookupMode(true);
            2:
                CurrPage.LookupMode(false);
        end;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('query(' + Log.ActionName(CloseAction) + ',' + Format(CurrPage.LookupMode(), 0, 9) + ')');
        exit(true);
    end;

    var
        Log: Codeunit "PGA LookupClose Log";
}

// local object: a page without PageType that switches its lookup mode in OnOpenPage or in an action
page 68968 "PGA LookupClose NoPageType"
{
    SourceTable = "PGA LookupClose Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LookupOn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.LookupMode(true);
                    Log.Add('act(' + Format(CurrPage.LookupMode(), 0, 9) + ')');
                end;
            }
            action(LookupOff)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.LookupMode(false);
                    Log.Add('act(' + Format(CurrPage.LookupMode(), 0, 9) + ')');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('open(' + Format(CurrPage.LookupMode(), 0, 9) + ')');
        case Log.SwitchMode() of
            1:
                CurrPage.LookupMode(true);
            2:
                CurrPage.LookupMode(false);
        end;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('query(' + Log.ActionName(CloseAction) + ',' + Format(CurrPage.LookupMode(), 0, 9) + ')');
        exit(true);
    end;

    var
        Log: Codeunit "PGA LookupClose Log";
}

codeunit 68969 "PGA LookupClose Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "PGA LookupClose Log";
        ActionStep: Integer;
        CloseByCancel: Boolean;
        TypeNewRow: Boolean;

    local procedure Initialize()
    var
        Row: Record "PGA LookupClose Row";
    begin
        Row.DeleteAll();
        ActionStep := 0;
        CloseByCancel := false;
        TypeNewRow := false;
    end;

    local procedure InsertRow()
    var
        Row: Record "PGA LookupClose Row";
    begin
        Row."Code" := 'A';
        Row.Insert();
        Commit();
    end;

    local procedure RunList(Lookup: Boolean; SwitchInOpen: Integer; Cancel: Boolean): Text
    var
        TestedPage: Page "PGA LookupClose List";
        Result: Action;
    begin
        Log.Reset(SwitchInOpen);
        CloseByCancel := Cancel;
        if Lookup then
            TestedPage.LookupMode(true);
        Result := TestedPage.RunModal();
        exit(Log.Get() + '=> ' + Log.ActionName(Result));
    end;

    local procedure NewRowList(Cancel: Boolean): Text
    var
        TestedPage: Page "PGA LookupClose List";
        Row: Record "PGA LookupClose Row";
        Returned: Record "PGA LookupClose Row";
        Result: Action;
    begin
        Commit();
        Log.Reset(0);
        CloseByCancel := Cancel;
        TypeNewRow := true;
        TestedPage.LookupMode(true);
        Result := TestedPage.RunModal();
        TestedPage.GetRecord(Returned);
        exit(Log.Get() + '=> ' + Log.ActionName(Result) + ' code=' + Returned."Code" + ' rows=' + Format(Row.Count(), 0, 9));
    end;

    [ModalPageHandler]
    procedure HandlerList(var TestedPage: TestPage "PGA LookupClose List")
    begin
        if TypeNewRow then begin
            TestedPage.New();
            TestedPage."Code".SetValue('N1');
            TestedPage.Name.SetValue('typed');
        end;
        case ActionStep of
            1:
                TestedPage.LookupOn.Invoke();
            2:
                TestedPage.LookupOff.Invoke();
        end;
        if CloseByCancel then begin
            if not TryCancelList(TestedPage) then
                Log.Add('Cancel:' + GetLastErrorCode());
        end else
            TestedPage.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancelList(var TestedPage: TestPage "PGA LookupClose List")
    begin
        TestedPage.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('HandlerList')]
    procedure List_LookupModeOnInOnOpenPage_Plain_ClosesWithOK()
    // CLAIM: a List page opened without lookup mode that sets it in OnOpenPage still closes with OK and offers no Cancel.
    begin
        Initialize();
        InsertRow();
        Assert.AreEqual(
            'open(false) query(OK,true) => OK',
            RunList(false, 1, false), 'closed with OK');
        Assert.AreEqual(
            'open(false) Cancel:TestActionNotFound query(OK,true) => OK',
            RunList(false, 1, true), 'closed with Cancel');
    end;

    [Test]
    [HandlerFunctions('HandlerList')]
    procedure List_LookupModeOnInAction_Plain_ClosesWithOK()
    // CLAIM: a List page opened without lookup mode that sets it in an action still closes with OK and offers no Cancel.
    begin
        Initialize();
        InsertRow();
        ActionStep := 1;
        Assert.AreEqual(
            'open(false) act(true) query(OK,true) => OK',
            RunList(false, 0, false), 'closed with OK');
        Assert.AreEqual(
            'open(false) act(true) Cancel:TestActionNotFound query(OK,true) => OK',
            RunList(false, 0, true), 'closed with Cancel');
    end;

    [Test]
    [HandlerFunctions('HandlerList')]
    procedure List_LookupModeOffInOnOpenPage_Lookup_ClosesWithLookupAction()
    // CLAIM: a List page opened in lookup mode that clears it in OnOpenPage still closes with LookupOK or LookupCancel.
    begin
        Initialize();
        InsertRow();
        Assert.AreEqual(
            'open(true) query(LookupOK,false) => LookupOK',
            RunList(true, 2, false), 'closed with OK');
        Assert.AreEqual(
            'open(true) query(LookupCancel,false) => LookupCancel',
            RunList(true, 2, true), 'closed with Cancel');
    end;

    [Test]
    [HandlerFunctions('HandlerList')]
    procedure List_LookupModeOffInAction_Lookup_ClosesWithLookupAction()
    // CLAIM: a List page opened in lookup mode that clears it in an action still closes with LookupOK or LookupCancel.
    begin
        Initialize();
        InsertRow();
        ActionStep := 2;
        Assert.AreEqual(
            'open(true) act(false) query(LookupOK,false) => LookupOK',
            RunList(true, 0, false), 'closed with OK');
        Assert.AreEqual(
            'open(true) act(false) query(LookupCancel,false) => LookupCancel',
            RunList(true, 0, true), 'closed with Cancel');
    end;

    [Test]
    [HandlerFunctions('HandlerList')]
    procedure List_New_LookupOverNoRow_OKKeepsTypedRecord()
    // CLAIM: on a List page in lookup mode over no row, OK after New() and typed values returns LookupOK and the record is inserted.
    begin
        Initialize();
        Assert.AreEqual(
            'open(true) query(LookupOK,true) => LookupOK code=N1 rows=1',
            NewRowList(false), 'closed with OK');
    end;

    [Test]
    [HandlerFunctions('HandlerList')]
    procedure List_New_LookupOverNoRow_CancelKeepsTypedRecord()
    // CLAIM: on a List page in lookup mode over no row, Cancel after New() and typed values returns LookupCancel and the record is inserted.
    begin
        Initialize();
        Assert.AreEqual(
            'open(true) query(LookupCancel,true) => LookupCancel code=N1 rows=1',
            NewRowList(true), 'closed with Cancel');
    end;

    local procedure RunCard(Lookup: Boolean; SwitchInOpen: Integer; Cancel: Boolean): Text
    var
        TestedPage: Page "PGA LookupClose Card";
        Result: Action;
    begin
        Log.Reset(SwitchInOpen);
        CloseByCancel := Cancel;
        if Lookup then
            TestedPage.LookupMode(true);
        Result := TestedPage.RunModal();
        exit(Log.Get() + '=> ' + Log.ActionName(Result));
    end;

    local procedure NewRowCard(Cancel: Boolean): Text
    var
        TestedPage: Page "PGA LookupClose Card";
        Row: Record "PGA LookupClose Row";
        Returned: Record "PGA LookupClose Row";
        Result: Action;
    begin
        Commit();
        Log.Reset(0);
        CloseByCancel := Cancel;
        TypeNewRow := true;
        TestedPage.LookupMode(true);
        Result := TestedPage.RunModal();
        TestedPage.GetRecord(Returned);
        exit(Log.Get() + '=> ' + Log.ActionName(Result) + ' code=' + Returned."Code" + ' rows=' + Format(Row.Count(), 0, 9));
    end;

    [ModalPageHandler]
    procedure HandlerCard(var TestedPage: TestPage "PGA LookupClose Card")
    begin
        if TypeNewRow then begin
            TestedPage.New();
            TestedPage."Code".SetValue('N1');
            TestedPage.Name.SetValue('typed');
        end;
        case ActionStep of
            1:
                TestedPage.LookupOn.Invoke();
            2:
                TestedPage.LookupOff.Invoke();
        end;
        if CloseByCancel then begin
            if not TryCancelCard(TestedPage) then
                Log.Add('Cancel:' + GetLastErrorCode());
        end else
            TestedPage.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancelCard(var TestedPage: TestPage "PGA LookupClose Card")
    begin
        TestedPage.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('HandlerCard')]
    procedure Card_LookupModeOnInOnOpenPage_Plain_ClosesWithOK()
    // CLAIM: a Card page opened without lookup mode that sets it in OnOpenPage still closes with OK and offers no Cancel.
    begin
        Initialize();
        InsertRow();
        Assert.AreEqual(
            'open(false) query(OK,true) => OK',
            RunCard(false, 1, false), 'closed with OK');
        Assert.AreEqual(
            'open(false) Cancel:TestActionNotFound query(OK,true) => OK',
            RunCard(false, 1, true), 'closed with Cancel');
    end;

    [Test]
    [HandlerFunctions('HandlerCard')]
    procedure Card_LookupModeOnInAction_Plain_ClosesWithOK()
    // CLAIM: a Card page opened without lookup mode that sets it in an action still closes with OK and offers no Cancel.
    begin
        Initialize();
        InsertRow();
        ActionStep := 1;
        Assert.AreEqual(
            'open(false) act(true) query(OK,true) => OK',
            RunCard(false, 0, false), 'closed with OK');
        Assert.AreEqual(
            'open(false) act(true) Cancel:TestActionNotFound query(OK,true) => OK',
            RunCard(false, 0, true), 'closed with Cancel');
    end;

    [Test]
    [HandlerFunctions('HandlerCard')]
    procedure Card_LookupModeOffInOnOpenPage_Lookup_ClosesWithLookupAction()
    // CLAIM: a Card page opened in lookup mode that clears it in OnOpenPage still closes with LookupOK or LookupCancel.
    begin
        Initialize();
        InsertRow();
        Assert.AreEqual(
            'open(true) query(LookupOK,false) => LookupOK',
            RunCard(true, 2, false), 'closed with OK');
        Assert.AreEqual(
            'open(true) query(LookupCancel,false) => LookupCancel',
            RunCard(true, 2, true), 'closed with Cancel');
    end;

    [Test]
    [HandlerFunctions('HandlerCard')]
    procedure Card_LookupModeOffInAction_Lookup_ClosesWithLookupAction()
    // CLAIM: a Card page opened in lookup mode that clears it in an action still closes with LookupOK or LookupCancel.
    begin
        Initialize();
        InsertRow();
        ActionStep := 2;
        Assert.AreEqual(
            'open(true) act(false) query(LookupOK,false) => LookupOK',
            RunCard(true, 0, false), 'closed with OK');
        Assert.AreEqual(
            'open(true) act(false) query(LookupCancel,false) => LookupCancel',
            RunCard(true, 0, true), 'closed with Cancel');
    end;

    [Test]
    [HandlerFunctions('HandlerCard')]
    procedure Card_New_LookupOverNoRow_OKKeepsTypedRecord()
    // CLAIM: on a Card page in lookup mode over no row, OK after New() and typed values returns LookupOK and the record is inserted.
    begin
        Initialize();
        Assert.AreEqual(
            'open(true) query(LookupOK,true) => LookupOK code=N1 rows=1',
            NewRowCard(false), 'closed with OK');
    end;

    [Test]
    [HandlerFunctions('HandlerCard')]
    procedure Card_New_LookupOverNoRow_CancelKeepsTypedRecord()
    // CLAIM: on a Card page in lookup mode over no row, Cancel after New() and typed values returns LookupCancel and the record is inserted.
    begin
        Initialize();
        Assert.AreEqual(
            'open(true) query(LookupCancel,true) => LookupCancel code=N1 rows=1',
            NewRowCard(true), 'closed with Cancel');
    end;

    local procedure RunWorksheet(Lookup: Boolean; SwitchInOpen: Integer; Cancel: Boolean): Text
    var
        TestedPage: Page "PGA LookupClose Worksheet";
        Result: Action;
    begin
        Log.Reset(SwitchInOpen);
        CloseByCancel := Cancel;
        if Lookup then
            TestedPage.LookupMode(true);
        Result := TestedPage.RunModal();
        exit(Log.Get() + '=> ' + Log.ActionName(Result));
    end;

    local procedure NewRowWorksheet(Cancel: Boolean): Text
    var
        TestedPage: Page "PGA LookupClose Worksheet";
        Row: Record "PGA LookupClose Row";
        Returned: Record "PGA LookupClose Row";
        Result: Action;
    begin
        Commit();
        Log.Reset(0);
        CloseByCancel := Cancel;
        TypeNewRow := true;
        TestedPage.LookupMode(true);
        Result := TestedPage.RunModal();
        TestedPage.GetRecord(Returned);
        exit(Log.Get() + '=> ' + Log.ActionName(Result) + ' code=' + Returned."Code" + ' rows=' + Format(Row.Count(), 0, 9));
    end;

    [ModalPageHandler]
    procedure HandlerWorksheet(var TestedPage: TestPage "PGA LookupClose Worksheet")
    begin
        if TypeNewRow then begin
            TestedPage.New();
            TestedPage."Code".SetValue('N1');
            TestedPage.Name.SetValue('typed');
        end;
        case ActionStep of
            1:
                TestedPage.LookupOn.Invoke();
            2:
                TestedPage.LookupOff.Invoke();
        end;
        if CloseByCancel then begin
            if not TryCancelWorksheet(TestedPage) then
                Log.Add('Cancel:' + GetLastErrorCode());
        end else
            TestedPage.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancelWorksheet(var TestedPage: TestPage "PGA LookupClose Worksheet")
    begin
        TestedPage.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('HandlerWorksheet')]
    procedure Worksheet_LookupModeOnInOnOpenPage_Plain_ClosesWithOK()
    // CLAIM: a Worksheet page opened without lookup mode that sets it in OnOpenPage still closes with OK and offers no Cancel.
    begin
        Initialize();
        InsertRow();
        Assert.AreEqual(
            'open(false) query(OK,true) => OK',
            RunWorksheet(false, 1, false), 'closed with OK');
        Assert.AreEqual(
            'open(false) Cancel:TestActionNotFound query(OK,true) => OK',
            RunWorksheet(false, 1, true), 'closed with Cancel');
    end;

    [Test]
    [HandlerFunctions('HandlerWorksheet')]
    procedure Worksheet_LookupModeOnInAction_Plain_ClosesWithOK()
    // CLAIM: a Worksheet page opened without lookup mode that sets it in an action still closes with OK and offers no Cancel.
    begin
        Initialize();
        InsertRow();
        ActionStep := 1;
        Assert.AreEqual(
            'open(false) act(true) query(OK,true) => OK',
            RunWorksheet(false, 0, false), 'closed with OK');
        Assert.AreEqual(
            'open(false) act(true) Cancel:TestActionNotFound query(OK,true) => OK',
            RunWorksheet(false, 0, true), 'closed with Cancel');
    end;

    [Test]
    [HandlerFunctions('HandlerWorksheet')]
    procedure Worksheet_LookupModeOffInOnOpenPage_Lookup_ClosesWithLookupAction()
    // CLAIM: a Worksheet page opened in lookup mode that clears it in OnOpenPage still closes with LookupOK or LookupCancel.
    begin
        Initialize();
        InsertRow();
        Assert.AreEqual(
            'open(true) query(LookupOK,false) => LookupOK',
            RunWorksheet(true, 2, false), 'closed with OK');
        Assert.AreEqual(
            'open(true) query(LookupCancel,false) => LookupCancel',
            RunWorksheet(true, 2, true), 'closed with Cancel');
    end;

    [Test]
    [HandlerFunctions('HandlerWorksheet')]
    procedure Worksheet_LookupModeOffInAction_Lookup_ClosesWithLookupAction()
    // CLAIM: a Worksheet page opened in lookup mode that clears it in an action still closes with LookupOK or LookupCancel.
    begin
        Initialize();
        InsertRow();
        ActionStep := 2;
        Assert.AreEqual(
            'open(true) act(false) query(LookupOK,false) => LookupOK',
            RunWorksheet(true, 0, false), 'closed with OK');
        Assert.AreEqual(
            'open(true) act(false) query(LookupCancel,false) => LookupCancel',
            RunWorksheet(true, 0, true), 'closed with Cancel');
    end;

    [Test]
    [HandlerFunctions('HandlerWorksheet')]
    procedure Worksheet_New_LookupOverNoRow_OKKeepsTypedRecord()
    // CLAIM: on a Worksheet page in lookup mode over no row, OK after New() and typed values returns LookupOK and the record is inserted.
    begin
        Initialize();
        Assert.AreEqual(
            'open(true) query(LookupOK,true) => LookupOK code=N1 rows=1',
            NewRowWorksheet(false), 'closed with OK');
    end;

    [Test]
    [HandlerFunctions('HandlerWorksheet')]
    procedure Worksheet_New_LookupOverNoRow_CancelKeepsTypedRecord()
    // CLAIM: on a Worksheet page in lookup mode over no row, Cancel after New() and typed values returns LookupCancel and the record is inserted.
    begin
        Initialize();
        Assert.AreEqual(
            'open(true) query(LookupCancel,true) => LookupCancel code=N1 rows=1',
            NewRowWorksheet(true), 'closed with Cancel');
    end;

    local procedure RunNoPageType(Lookup: Boolean; SwitchInOpen: Integer; Cancel: Boolean): Text
    var
        TestedPage: Page "PGA LookupClose NoPageType";
        Result: Action;
    begin
        Log.Reset(SwitchInOpen);
        CloseByCancel := Cancel;
        if Lookup then
            TestedPage.LookupMode(true);
        Result := TestedPage.RunModal();
        exit(Log.Get() + '=> ' + Log.ActionName(Result));
    end;

    local procedure NewRowNoPageType(Cancel: Boolean): Text
    var
        TestedPage: Page "PGA LookupClose NoPageType";
        Row: Record "PGA LookupClose Row";
        Returned: Record "PGA LookupClose Row";
        Result: Action;
    begin
        Commit();
        Log.Reset(0);
        CloseByCancel := Cancel;
        TypeNewRow := true;
        TestedPage.LookupMode(true);
        Result := TestedPage.RunModal();
        TestedPage.GetRecord(Returned);
        exit(Log.Get() + '=> ' + Log.ActionName(Result) + ' code=' + Returned."Code" + ' rows=' + Format(Row.Count(), 0, 9));
    end;

    [ModalPageHandler]
    procedure HandlerNoPageType(var TestedPage: TestPage "PGA LookupClose NoPageType")
    begin
        if TypeNewRow then begin
            TestedPage.New();
            TestedPage."Code".SetValue('N1');
            TestedPage.Name.SetValue('typed');
        end;
        case ActionStep of
            1:
                TestedPage.LookupOn.Invoke();
            2:
                TestedPage.LookupOff.Invoke();
        end;
        if CloseByCancel then begin
            if not TryCancelNoPageType(TestedPage) then
                Log.Add('Cancel:' + GetLastErrorCode());
        end else
            TestedPage.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancelNoPageType(var TestedPage: TestPage "PGA LookupClose NoPageType")
    begin
        TestedPage.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('HandlerNoPageType')]
    procedure NoPageType_LookupModeOnInOnOpenPage_Plain_ClosesWithOK()
    // CLAIM: a page without PageType opened without lookup mode that sets it in OnOpenPage still closes with OK and offers no Cancel.
    begin
        Initialize();
        InsertRow();
        Assert.AreEqual(
            'open(false) query(OK,true) => OK',
            RunNoPageType(false, 1, false), 'closed with OK');
        Assert.AreEqual(
            'open(false) Cancel:TestActionNotFound query(OK,true) => OK',
            RunNoPageType(false, 1, true), 'closed with Cancel');
    end;

    [Test]
    [HandlerFunctions('HandlerNoPageType')]
    procedure NoPageType_LookupModeOnInAction_Plain_ClosesWithOK()
    // CLAIM: a page without PageType opened without lookup mode that sets it in an action still closes with OK and offers no Cancel.
    begin
        Initialize();
        InsertRow();
        ActionStep := 1;
        Assert.AreEqual(
            'open(false) act(true) query(OK,true) => OK',
            RunNoPageType(false, 0, false), 'closed with OK');
        Assert.AreEqual(
            'open(false) act(true) Cancel:TestActionNotFound query(OK,true) => OK',
            RunNoPageType(false, 0, true), 'closed with Cancel');
    end;

    [Test]
    [HandlerFunctions('HandlerNoPageType')]
    procedure NoPageType_LookupModeOffInOnOpenPage_Lookup_ClosesWithLookupAction()
    // CLAIM: a page without PageType opened in lookup mode that clears it in OnOpenPage still closes with LookupOK or LookupCancel.
    begin
        Initialize();
        InsertRow();
        Assert.AreEqual(
            'open(true) query(LookupOK,false) => LookupOK',
            RunNoPageType(true, 2, false), 'closed with OK');
        Assert.AreEqual(
            'open(true) query(LookupCancel,false) => LookupCancel',
            RunNoPageType(true, 2, true), 'closed with Cancel');
    end;

    [Test]
    [HandlerFunctions('HandlerNoPageType')]
    procedure NoPageType_LookupModeOffInAction_Lookup_ClosesWithLookupAction()
    // CLAIM: a page without PageType opened in lookup mode that clears it in an action still closes with LookupOK or LookupCancel.
    begin
        Initialize();
        InsertRow();
        ActionStep := 2;
        Assert.AreEqual(
            'open(true) act(false) query(LookupOK,false) => LookupOK',
            RunNoPageType(true, 0, false), 'closed with OK');
        Assert.AreEqual(
            'open(true) act(false) query(LookupCancel,false) => LookupCancel',
            RunNoPageType(true, 0, true), 'closed with Cancel');
    end;

    [Test]
    [HandlerFunctions('HandlerNoPageType')]
    procedure NoPageType_New_LookupOverNoRow_OKKeepsTypedRecord()
    // CLAIM: on a page without PageType in lookup mode over no row, OK after New() and typed values returns LookupOK and the record is inserted.
    begin
        Initialize();
        Assert.AreEqual(
            'open(true) query(LookupOK,true) => LookupOK code=N1 rows=1',
            NewRowNoPageType(false), 'closed with OK');
    end;

    [Test]
    [HandlerFunctions('HandlerNoPageType')]
    procedure NoPageType_New_LookupOverNoRow_CancelKeepsTypedRecord()
    // CLAIM: on a page without PageType in lookup mode over no row, Cancel after New() and typed values returns LookupCancel and the record is inserted.
    begin
        Initialize();
        Assert.AreEqual(
            'open(true) query(LookupCancel,true) => LookupCancel code=N1 rows=1',
            NewRowNoPageType(true), 'closed with Cancel');
    end;
}
