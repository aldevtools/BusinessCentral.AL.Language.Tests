// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testpage-overview
// Scope: in-scope. A page opened on an empty table, an action that inserts a row through another record variable: whether the page
//   shows the row and when OnAfterGetCurrRecord runs.
// Own objects 86542 to 86549 (LT ERI *)
// Observed: the page shows the inserted row in every cell (Worksheet and List with InsertAllowed = false, OpenView,
//   RefreshOnActivate = true, a modal page as the source of the row, two inserted rows). After the action OnAfterGetRecord runs
//   twice for the row and then OnAfterGetCurrRecord.
// Pinned nearby: the same insert on a List that allows inserts (PnGShowRow.al, codeunit "LT PnG Show Row").
// Cells (one test each):
//   W18 Worksheet, InsertAllowed = false, OpenEdit.
//   W19 as W18, PageType = List.
//   W18B control: Worksheet that allows inserts.
//   W20 as W18, then a second action modifies the row (W20L the same on the List).
//   W21 as W18, OpenView.
//   W22 as W20 on a page run modal; the value computed in OnAfterGetCurrRecord is read in OnQueryClosePage after OK.
//   W23 as W18, the row comes from a modal page the action runs.
//   W24 as W18 with RefreshOnActivate = true.
//   W25 as W18, the action inserts two rows.
//   W26 control: a row is stored before the open, then the second action modifies it.
// Log: O OnOpenPage; N OnNewRecord; R / C OnAfterGetRecord / OnAfterGetCurrRecord with key and, for C, the remaining amount
//   100 - stored sum that the trigger computes; Q OnQueryClosePage with that amount; a:<name> the action's trigger.
// BC versions: 27, 28, 29 by CI

table 86542 "LT ERI Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Integer) { }
        field(2; Amount; Decimal) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

codeunit 86543 "LT ERI Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Reset()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure InsertRow(No: Integer)
    var
        Row: Record "LT ERI Row";
    begin
        Row.K := No;
        Row.Insert();
    end;

    procedure SetAmount()
    var
        Row: Record "LT ERI Row";
    begin
        Row.Get(1);
        Row.Amount := 100;
        Row.Modify();
    end;

    procedure Left(): Decimal
    var
        Row: Record "LT ERI Row";
    begin
        Row.CalcSums(Amount);
        exit(100 - Row.Amount);
    end;
}

page 86544 "LT ERI Wks"
{
    PageType = Worksheet;
    SourceTable = "LT ERI Row";
    InsertAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(K; Rec.K) { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(GetRows)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('a:get');
                    Log.InsertRow(1);
                end;
            }
            action(Suggest)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('a:suggest');
                    Log.SetAmount();
                end;
            }
            action(GetTwo)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('a:two');
                    Log.InsertRow(1);
                    Log.InsertRow(2);
                end;
            }
            action(FromModal)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('a:modal[');
                    Page.RunModal(Page::"LT ERI Source");
                    Log.Add(']modal');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.K));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Remaining := Log.Left();
        Log.Add('C' + Format(Rec.K) + '/' + Format(Remaining, 0, 9));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q' + Format(Remaining, 0, 9));
        exit(true);
    end;

    var
        Log: Codeunit "LT ERI Log";
        Remaining: Decimal;
}

page 86545 "LT ERI List"
{
    PageType = List;
    SourceTable = "LT ERI Row";
    InsertAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(K; Rec.K) { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(GetRows)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('a:get');
                    Log.InsertRow(1);
                end;
            }
            action(Suggest)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('a:suggest');
                    Log.SetAmount();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.K));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Remaining := Log.Left();
        Log.Add('C' + Format(Rec.K) + '/' + Format(Remaining, 0, 9));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q' + Format(Remaining, 0, 9));
        exit(true);
    end;

    var
        Log: Codeunit "LT ERI Log";
        Remaining: Decimal;
}

page 86546 "LT ERI Wks Ins"
{
    PageType = Worksheet;
    SourceTable = "LT ERI Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(K; Rec.K) { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(GetRows)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('a:get');
                    Log.InsertRow(1);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.K));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Remaining := Log.Left();
        Log.Add('C' + Format(Rec.K) + '/' + Format(Remaining, 0, 9));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q' + Format(Remaining, 0, 9));
        exit(true);
    end;

    var
        Log: Codeunit "LT ERI Log";
        Remaining: Decimal;
}

page 86547 "LT ERI Wks Refresh"
{
    PageType = Worksheet;
    SourceTable = "LT ERI Row";
    InsertAllowed = false;
    RefreshOnActivate = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(K; Rec.K) { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(GetRows)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('a:get');
                    Log.InsertRow(1);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.K));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Remaining := Log.Left();
        Log.Add('C' + Format(Rec.K) + '/' + Format(Remaining, 0, 9));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q' + Format(Remaining, 0, 9));
        exit(true);
    end;

    var
        Log: Codeunit "LT ERI Log";
        Remaining: Decimal;
}

page 86548 "LT ERI Source"
{
    PageType = StandardDialog;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(G) { }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT ERI Log";
    begin
        if CloseAction = Action::OK then
            Log.InsertRow(1);
        exit(true);
    end;
}

codeunit 86549 "LT ERI Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT ERI Log";

    local procedure Start()
    var
        Row: Record "LT ERI Row";
    begin
        Row.DeleteAll();
        Log.Reset();
    end;

    local procedure Stored() Result: Text
    var
        Row: Record "LT ERI Row";
    begin
        if Row.FindSet() then
            repeat
                Result += Format(Row.K) + '/' + Format(Row.Amount, 0, 9) + ';';
            until Row.Next() = 0;
    end;

    [Test]
    procedure W18_Worksheet_NoInsert()
    var
        P: TestPage "LT ERI Wks";
    begin
        Start();
        P.OpenEdit();
        Assert.AreEqual('O;N;C0/100;', Log.Take(), 'open log');
        P.GetRows.Invoke();
        Assert.AreEqual('a:get;R1;R1;C1/100;', Log.Take(), 'action log');
        Assert.AreEqual('1', P.K.Value(), 'k');
        Assert.IsTrue(P.First(), 'first');
        Assert.AreEqual('1', P.K.Value(), 'k first');
        Assert.IsFalse(P.Next(), 'next');
        Assert.AreEqual('', Log.Take(), 'read log');
        P.Close();
        Assert.AreEqual('Q100;', Log.Take(), 'close log');
    end;

    [Test]
    procedure W19_List_NoInsert()
    var
        P: TestPage "LT ERI List";
    begin
        Start();
        P.OpenEdit();
        Assert.AreEqual('O;N;C0/100;', Log.Take(), 'open log');
        P.GetRows.Invoke();
        Assert.AreEqual('a:get;R1;R1;C1/100;', Log.Take(), 'action log');
        Assert.AreEqual('1', P.K.Value(), 'k');
        Assert.IsTrue(P.First(), 'first');
        Assert.AreEqual('1', P.K.Value(), 'k first');
        Assert.IsFalse(P.Next(), 'next');
        Assert.AreEqual('', Log.Take(), 'read log');
        P.Close();
        Assert.AreEqual('Q100;', Log.Take(), 'close log');
    end;

    [Test]
    procedure W18B_Worksheet_InsertAllowed_Control()
    var
        P: TestPage "LT ERI Wks Ins";
    begin
        Start();
        P.OpenEdit();
        Assert.AreEqual('O;N;C0/100;N;C0/100;', Log.Take(), 'open log');
        P.GetRows.Invoke();
        Assert.AreEqual('a:get;R1;R1;C1/100;N;C0/100;', Log.Take(), 'action log');
        Assert.AreEqual('0', P.K.Value(), 'k');
        Assert.IsTrue(P.First(), 'first');
        Assert.AreEqual('1', P.K.Value(), 'k first');
        Assert.IsTrue(P.Next(), 'next');
        Assert.AreEqual('R1;R1;C1/100;N;C0/100;', Log.Take(), 'read log');
        P.Close();
        Assert.AreEqual('Q100;', Log.Take(), 'close log');
    end;

    [Test]
    procedure W20_Worksheet_ThenModify()
    var
        P: TestPage "LT ERI Wks";
    begin
        Start();
        P.OpenEdit();
        Assert.AreEqual('O;N;C0/100;', Log.Take(), 'open log');
        P.GetRows.Invoke();
        Assert.AreEqual('a:get;R1;R1;C1/100;', Log.Take(), 'action log');
        P.Suggest.Invoke();
        Assert.AreEqual('R1;a:suggest;R1;R1;R1;C1/0;', Log.Take(), 'second log');
        Assert.AreEqual('1', P.K.Value(), 'k');
        Assert.AreEqual('100.00', P.Amount.Value(), 'amount');
        P.Close();
        Assert.AreEqual('Q0;', Log.Take(), 'close log');
        Assert.AreEqual('1/100;', Stored(), 'stored');
    end;

    [Test]
    procedure W20L_List_ThenModify()
    var
        P: TestPage "LT ERI List";
    begin
        Start();
        P.OpenEdit();
        Assert.AreEqual('O;N;C0/100;', Log.Take(), 'open log');
        P.GetRows.Invoke();
        Assert.AreEqual('a:get;R1;R1;C1/100;', Log.Take(), 'action log');
        P.Suggest.Invoke();
        Assert.AreEqual('R1;a:suggest;R1;R1;R1;C1/0;', Log.Take(), 'second log');
        Assert.AreEqual('1', P.K.Value(), 'k');
        Assert.AreEqual('100.00', P.Amount.Value(), 'amount');
        P.Close();
        Assert.AreEqual('Q0;', Log.Take(), 'close log');
        Assert.AreEqual('1/100;', Stored(), 'stored');
    end;

    [Test]
    procedure W21_Worksheet_OpenView()
    var
        P: TestPage "LT ERI Wks";
    begin
        Start();
        P.OpenView();
        Assert.AreEqual('O;N;C0/100;', Log.Take(), 'open log');
        P.GetRows.Invoke();
        Assert.AreEqual('a:get;R1;R1;C1/100;', Log.Take(), 'action log');
        Assert.AreEqual('1', P.K.Value(), 'k');
        Assert.IsTrue(P.First(), 'first');
        Assert.AreEqual('1', P.K.Value(), 'k first');
        Assert.AreEqual('', Log.Take(), 'read log');
        P.Close();
        Assert.AreEqual('Q100;', Log.Take(), 'close log');
    end;

    [Test]
    [HandlerFunctions('WksModalHandler')]
    procedure W22_Modal_QueryCloseValue()
    begin
        Start();
        Page.RunModal(Page::"LT ERI Wks");
        Assert.AreEqual('O;N;C0/100;a:get;R1;R1;C1/100;R1;a:suggest;R1;R1;R1;C1/0;Q0;', Log.Take(), 'log');
        Assert.AreEqual('1/100;', Stored(), 'stored');
    end;

    [Test]
    [HandlerFunctions('SourceHandler')]
    procedure W23_Worksheet_RowFromModalPage()
    var
        P: TestPage "LT ERI Wks";
    begin
        Start();
        P.OpenEdit();
        Assert.AreEqual('O;N;C0/100;', Log.Take(), 'open log');
        P.FromModal.Invoke();
        Assert.AreEqual('a:modal[;]modal;R1;R1;C1/100;', Log.Take(), 'action log');
        Assert.AreEqual('1/0;', Stored(), 'stored');
        Assert.AreEqual('1', P.K.Value(), 'k');
        Assert.IsTrue(P.First(), 'first');
        Assert.AreEqual('1', P.K.Value(), 'k first');
        Assert.AreEqual('', Log.Take(), 'read log');
        P.Close();
        Assert.AreEqual('Q100;', Log.Take(), 'close log');
    end;

    [Test]
    procedure W24_Worksheet_RefreshOnActivate()
    var
        P: TestPage "LT ERI Wks Refresh";
    begin
        Start();
        P.OpenEdit();
        Assert.AreEqual('O;N;C0/100;', Log.Take(), 'open log');
        P.GetRows.Invoke();
        Assert.AreEqual('a:get;R1;R1;C1/100;', Log.Take(), 'action log');
        Assert.AreEqual('1', P.K.Value(), 'k');
        Assert.IsTrue(P.First(), 'first');
        Assert.AreEqual('1', P.K.Value(), 'k first');
        Assert.AreEqual('', Log.Take(), 'read log');
        P.Close();
        Assert.AreEqual('Q100;', Log.Take(), 'close log');
    end;

    [Test]
    procedure W25_Worksheet_TwoRows()
    var
        P: TestPage "LT ERI Wks";
    begin
        Start();
        P.OpenEdit();
        Assert.AreEqual('O;N;C0/100;', Log.Take(), 'open log');
        P.GetTwo.Invoke();
        Assert.AreEqual('a:two;R1;R2;R1;R1;C1/100;', Log.Take(), 'action log');
        Assert.AreEqual('1', P.K.Value(), 'k');
        Assert.IsTrue(P.Next(), 'next');
        Assert.AreEqual('2', P.K.Value(), 'k next');
        Assert.IsTrue(P.First(), 'first');
        Assert.AreEqual('1', P.K.Value(), 'k first');
        Assert.AreEqual('R2;R2;C2/100;R1;R1;C1/100;', Log.Take(), 'read log');
        P.Close();
        Assert.AreEqual('Q100;', Log.Take(), 'close log');
    end;

    [Test]
    procedure W26_Worksheet_StoredRow_Control()
    var
        P: TestPage "LT ERI Wks";
    begin
        Start();
        Log.InsertRow(1);
        P.OpenEdit();
        Assert.AreEqual('O;R1;R1;C1/100;', Log.Take(), 'open log');
        P.Suggest.Invoke();
        Assert.AreEqual('R1;a:suggest;R1;R1;R1;C1/0;', Log.Take(), 'action log');
        Assert.AreEqual('1', P.K.Value(), 'k');
        Assert.AreEqual('100.00', P.Amount.Value(), 'amount');
        P.Close();
        Assert.AreEqual('Q0;', Log.Take(), 'close log');
    end;

    [ModalPageHandler]
    procedure WksModalHandler(var P: TestPage "LT ERI Wks")
    begin
        P.GetRows.Invoke();
        P.Suggest.Invoke();
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure SourceHandler(var P: TestPage "LT ERI Source")
    begin
        P.OK().Invoke();
    end;
}
