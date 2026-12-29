// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: Assert; table 87186 "PLE Row" (LookupOkEditableAssigned.al); own codeunits 87188 and 87189, pages 86562 to 86568
// local object: the FactBoxes, the page properties and the code in OnQueryClosePage are what is under test
// Probe (al-runner issue 6924): a handler presses OK on a Worksheet in lookup mode that stands on a new line and has a FactBox, and OnQueryClosePage
//   refuses the close or raises an error. How does the platform close the page, and what does RunModal answer?
// Cells: Page_RunModal_<page>_<Empty or Row>_<assignment of CurrPage.Editable>_<close>_Closes (_NoClose where OnClosePage does not run). The table of the page is temporary. Empty: the page shows no row,
//   Row: a procedure of the page adds one row before the run. Assignment: None, or OpenTrue (OnOpenPage sets CurrPage.Editable to true).
//   Log: P = OnQueryClosePage of the FactBox, Q = OnQueryClosePage of the page, both with the action; PC and C = OnClosePage; M = the MessageHandler.
// Results: measured on 27.5, 28.5 and 29.0, the same on all three.
//   Refused: the platform closes the page itself with LookupCancel. Raises with a MessageHandler: the error is shown as a message, then the same close.
//   Raises without a MessageHandler: RunModal raises TestWrapped:MissingUIHandler, and no close trigger has run after the first OnQueryClosePage.
//   The FactBox, a row and the assignment of CurrPage.Editable change none of this. A FactBox with its own triggers runs them first.
// Not measured: a page run without lookup mode, Cancel, a typed row, two FactBoxes, a handler that catches the error of OK.
// BC versions: 27, 28, 29

codeunit 87188 "PLE Close Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        AssignEditable: Boolean;
        Mode: Integer;

    procedure Reset(NewAssignEditable: Boolean; NewMode: Integer)
    begin
        Entries := '';
        AssignEditable := NewAssignEditable;
        Mode := NewMode;
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure AssignsEditable(): Boolean
    begin
        exit(AssignEditable);
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;

    // 1 = allowed, 2 = refused, 3 = raises
    procedure Close(CloseAction: Action): Boolean
    begin
        Add('Q ' + Format(CloseAction));
        if (Mode = 1) or (CloseAction = Action::LookupCancel) then
            exit(true);
        if Mode = 3 then
            Error('PLE close error');
        exit(false);
    end;
}

page 86566 "PLE Quiet Part"
{
    PageType = ListPart;
    SourceTable = "PLE Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 86567 "PLE Log Part"
{
    PageType = ListPart;
    SourceTable = "PLE Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        CloseLog: Codeunit "PLE Close Log";
    begin
        CloseLog.Add('P ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        CloseLog: Codeunit "PLE Close Log";
    begin
        CloseLog.Add('PC');
    end;
}

page 86568 "PLE Called Part"
{
    PageType = ListPart;
    SourceTable = "PLE Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Name; Rec.Name) { }
            }
        }
    }

    procedure ShowLine(LineNo: Integer)
    begin
        Rec.SetRange("Line No.", LineNo);
        CurrPage.Update(false);
    end;
}

page 86562 "PLE Close NoPart"
{
    PageType = Worksheet;
    SourceTable = "PLE Row";
    SourceTableTemporary = true;
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnOpenPage()
    var
        CloseLog: Codeunit "PLE Close Log";
    begin
        if CloseLog.AssignsEditable() then
            CurrPage.Editable := true;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Name := 'NEW';
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        CloseLog: Codeunit "PLE Close Log";
    begin
        exit(CloseLog.Close(CloseAction));
    end;

    trigger OnClosePage()
    var
        CloseLog: Codeunit "PLE Close Log";
    begin
        CloseLog.Add('C');
    end;

    procedure AddRow()
    begin
        Rec."Line No." := 10000;
        Rec.Name := 'ROW';
        Rec.Insert();
    end;
}

page 86563 "PLE Close FactBox"
{
    PageType = Worksheet;
    SourceTable = "PLE Row";
    SourceTableTemporary = true;
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
        area(FactBoxes)
        {
            part(Info; "PLE Quiet Part") { }
        }
    }

    trigger OnOpenPage()
    var
        CloseLog: Codeunit "PLE Close Log";
    begin
        if CloseLog.AssignsEditable() then
            CurrPage.Editable := true;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Name := 'NEW';
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        CloseLog: Codeunit "PLE Close Log";
    begin
        exit(CloseLog.Close(CloseAction));
    end;

    trigger OnClosePage()
    var
        CloseLog: Codeunit "PLE Close Log";
    begin
        CloseLog.Add('C');
    end;

    procedure AddRow()
    begin
        Rec."Line No." := 10000;
        Rec.Name := 'ROW';
        Rec.Insert();
    end;
}

page 86564 "PLE Close FactBoxLog"
{
    PageType = Worksheet;
    SourceTable = "PLE Row";
    SourceTableTemporary = true;
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
        area(FactBoxes)
        {
            part(Info; "PLE Log Part") { }
        }
    }

    trigger OnOpenPage()
    var
        CloseLog: Codeunit "PLE Close Log";
    begin
        if CloseLog.AssignsEditable() then
            CurrPage.Editable := true;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Name := 'NEW';
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        CloseLog: Codeunit "PLE Close Log";
    begin
        exit(CloseLog.Close(CloseAction));
    end;

    trigger OnClosePage()
    var
        CloseLog: Codeunit "PLE Close Log";
    begin
        CloseLog.Add('C');
    end;

    procedure AddRow()
    begin
        Rec."Line No." := 10000;
        Rec.Name := 'ROW';
        Rec.Insert();
    end;
}

page 86565 "PLE Close FactBoxCall"
{
    PageType = Worksheet;
    SourceTable = "PLE Row";
    SourceTableTemporary = true;
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
            }
        }
        area(FactBoxes)
        {
            part(Info; "PLE Called Part") { }
        }
    }

    trigger OnOpenPage()
    var
        CloseLog: Codeunit "PLE Close Log";
    begin
        if CloseLog.AssignsEditable() then
            CurrPage.Editable := true;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Name := 'NEW';
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CurrPage.Info.Page.ShowLine(Rec."Line No.");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        CloseLog: Codeunit "PLE Close Log";
    begin
        exit(CloseLog.Close(CloseAction));
    end;

    trigger OnClosePage()
    var
        CloseLog: Codeunit "PLE Close Log";
    begin
        CloseLog.Add('C');
    end;

    procedure AddRow()
    begin
        Rec."Line No." := 10000;
        Rec.Name := 'ROW';
        Rec.Insert();
    end;
}

codeunit 87189 "PLE Lookup Close Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize(AssignEditable: Boolean; Mode: Integer)
    var
        Row: Record "PLE Row";
        CloseLog: Codeunit "PLE Close Log";
    begin
        Row.DeleteAll();
        CloseLog.Reset(AssignEditable, Mode);
        Commit();
    end;

    [Test]
    [HandlerFunctions('NoPartOk')]
    procedure Page_RunModal_NoPart_Empty_None_Allowed_Closes()
    // CLAIM: OK on a Worksheet without a part, on a new line of an empty table; OnQueryClosePage allows the close: Answer=LookupOK;Log=Q LookupOK;C;
    var
        Pg: Page "PLE Close NoPart";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 1);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupOK;Log=Q LookupOK;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('NoPartOk')]
    procedure Page_RunModal_NoPart_Empty_None_Refused_Closes()
    // CLAIM: OK on a Worksheet without a part, on a new line of an empty table; OnQueryClosePage answers false for every action but LookupCancel: Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;
    var
        Pg: Page "PLE Close NoPart";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 2);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('NoPartOk')]
    procedure Page_RunModal_NoPart_Empty_None_Raises_NoClose()
    // CLAIM: OK on a Worksheet without a part, on a new line of an empty table; OnQueryClosePage raises an error for every action but LookupCancel, no MessageHandler: Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;
    var
        Pg: Page "PLE Close NoPart";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 3);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('NoPartOk,CloseMessage')]
    procedure Page_RunModal_NoPart_Empty_None_RaisesMsg_Closes()
    // CLAIM: OK on a Worksheet without a part, on a new line of an empty table; OnQueryClosePage raises an error for every action but LookupCancel, with a MessageHandler: Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;
    var
        Pg: Page "PLE Close NoPart";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 3);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('NoPartOk')]
    procedure Page_RunModal_NoPart_Empty_OpenTrue_Allowed_Closes()
    // CLAIM: OK on a Worksheet without a part, on a new line of an empty table, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage allows the close: Answer=LookupOK;Log=Q LookupOK;C;
    var
        Pg: Page "PLE Close NoPart";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 1);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupOK;Log=Q LookupOK;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('NoPartOk')]
    procedure Page_RunModal_NoPart_Empty_OpenTrue_Refused_Closes()
    // CLAIM: OK on a Worksheet without a part, on a new line of an empty table, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage answers false for every action but LookupCancel: Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;
    var
        Pg: Page "PLE Close NoPart";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 2);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('NoPartOk')]
    procedure Page_RunModal_NoPart_Empty_OpenTrue_Raises_NoClose()
    // CLAIM: OK on a Worksheet without a part, on a new line of an empty table, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage raises an error for every action but LookupCancel, no MessageHandler: Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;
    var
        Pg: Page "PLE Close NoPart";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 3);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('NoPartOk,CloseMessage')]
    procedure Page_RunModal_NoPart_Empty_OpenTrue_RaisesMsg_Closes()
    // CLAIM: OK on a Worksheet without a part, on a new line of an empty table, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage raises an error for every action but LookupCancel, with a MessageHandler: Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;
    var
        Pg: Page "PLE Close NoPart";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 3);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('NoPartOk')]
    procedure Page_RunModal_NoPart_Row_None_Allowed_Closes()
    // CLAIM: OK on a Worksheet without a part, on a row; OnQueryClosePage allows the close: Answer=LookupOK;Log=Q LookupOK;C;
    var
        Pg: Page "PLE Close NoPart";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 1);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupOK;Log=Q LookupOK;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('NoPartOk')]
    procedure Page_RunModal_NoPart_Row_None_Refused_Closes()
    // CLAIM: OK on a Worksheet without a part, on a row; OnQueryClosePage answers false for every action but LookupCancel: Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;
    var
        Pg: Page "PLE Close NoPart";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 2);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('NoPartOk')]
    procedure Page_RunModal_NoPart_Row_None_Raises_NoClose()
    // CLAIM: OK on a Worksheet without a part, on a row; OnQueryClosePage raises an error for every action but LookupCancel, no MessageHandler: Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;
    var
        Pg: Page "PLE Close NoPart";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 3);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('NoPartOk,CloseMessage')]
    procedure Page_RunModal_NoPart_Row_None_RaisesMsg_Closes()
    // CLAIM: OK on a Worksheet without a part, on a row; OnQueryClosePage raises an error for every action but LookupCancel, with a MessageHandler: Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;
    var
        Pg: Page "PLE Close NoPart";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 3);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('NoPartOk')]
    procedure Page_RunModal_NoPart_Row_OpenTrue_Allowed_Closes()
    // CLAIM: OK on a Worksheet without a part, on a row, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage allows the close: Answer=LookupOK;Log=Q LookupOK;C;
    var
        Pg: Page "PLE Close NoPart";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 1);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupOK;Log=Q LookupOK;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('NoPartOk')]
    procedure Page_RunModal_NoPart_Row_OpenTrue_Refused_Closes()
    // CLAIM: OK on a Worksheet without a part, on a row, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage answers false for every action but LookupCancel: Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;
    var
        Pg: Page "PLE Close NoPart";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 2);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('NoPartOk')]
    procedure Page_RunModal_NoPart_Row_OpenTrue_Raises_NoClose()
    // CLAIM: OK on a Worksheet without a part, on a row, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage raises an error for every action but LookupCancel, no MessageHandler: Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;
    var
        Pg: Page "PLE Close NoPart";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 3);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('NoPartOk,CloseMessage')]
    procedure Page_RunModal_NoPart_Row_OpenTrue_RaisesMsg_Closes()
    // CLAIM: OK on a Worksheet without a part, on a row, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage raises an error for every action but LookupCancel, with a MessageHandler: Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;
    var
        Pg: Page "PLE Close NoPart";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 3);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxOk')]
    procedure Page_RunModal_FactBox_Empty_None_Allowed_Closes()
    // CLAIM: OK on a Worksheet with a FactBox without triggers, on a new line of an empty table; OnQueryClosePage allows the close: Answer=LookupOK;Log=Q LookupOK;C;
    var
        Pg: Page "PLE Close FactBox";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 1);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupOK;Log=Q LookupOK;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxOk')]
    procedure Page_RunModal_FactBox_Empty_None_Refused_Closes()
    // CLAIM: OK on a Worksheet with a FactBox without triggers, on a new line of an empty table; OnQueryClosePage answers false for every action but LookupCancel: Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;
    var
        Pg: Page "PLE Close FactBox";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 2);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxOk')]
    procedure Page_RunModal_FactBox_Empty_None_Raises_NoClose()
    // CLAIM: OK on a Worksheet with a FactBox without triggers, on a new line of an empty table; OnQueryClosePage raises an error for every action but LookupCancel, no MessageHandler: Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;
    var
        Pg: Page "PLE Close FactBox";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 3);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxOk,CloseMessage')]
    procedure Page_RunModal_FactBox_Empty_None_RaisesMsg_Closes()
    // CLAIM: OK on a Worksheet with a FactBox without triggers, on a new line of an empty table; OnQueryClosePage raises an error for every action but LookupCancel, with a MessageHandler: Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;
    var
        Pg: Page "PLE Close FactBox";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 3);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxOk')]
    procedure Page_RunModal_FactBox_Empty_OpenTrue_Allowed_Closes()
    // CLAIM: OK on a Worksheet with a FactBox without triggers, on a new line of an empty table, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage allows the close: Answer=LookupOK;Log=Q LookupOK;C;
    var
        Pg: Page "PLE Close FactBox";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 1);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupOK;Log=Q LookupOK;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxOk')]
    procedure Page_RunModal_FactBox_Empty_OpenTrue_Refused_Closes()
    // CLAIM: OK on a Worksheet with a FactBox without triggers, on a new line of an empty table, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage answers false for every action but LookupCancel: Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;
    var
        Pg: Page "PLE Close FactBox";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 2);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxOk')]
    procedure Page_RunModal_FactBox_Empty_OpenTrue_Raises_NoClose()
    // CLAIM: OK on a Worksheet with a FactBox without triggers, on a new line of an empty table, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage raises an error for every action but LookupCancel, no MessageHandler: Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;
    var
        Pg: Page "PLE Close FactBox";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 3);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxOk,CloseMessage')]
    procedure Page_RunModal_FactBox_Empty_OpenTrue_RaisesMsg_Closes()
    // CLAIM: OK on a Worksheet with a FactBox without triggers, on a new line of an empty table, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage raises an error for every action but LookupCancel, with a MessageHandler: Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;
    var
        Pg: Page "PLE Close FactBox";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 3);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxOk')]
    procedure Page_RunModal_FactBox_Row_None_Allowed_Closes()
    // CLAIM: OK on a Worksheet with a FactBox without triggers, on a row; OnQueryClosePage allows the close: Answer=LookupOK;Log=Q LookupOK;C;
    var
        Pg: Page "PLE Close FactBox";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 1);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupOK;Log=Q LookupOK;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxOk')]
    procedure Page_RunModal_FactBox_Row_None_Refused_Closes()
    // CLAIM: OK on a Worksheet with a FactBox without triggers, on a row; OnQueryClosePage answers false for every action but LookupCancel: Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;
    var
        Pg: Page "PLE Close FactBox";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 2);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxOk')]
    procedure Page_RunModal_FactBox_Row_None_Raises_NoClose()
    // CLAIM: OK on a Worksheet with a FactBox without triggers, on a row; OnQueryClosePage raises an error for every action but LookupCancel, no MessageHandler: Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;
    var
        Pg: Page "PLE Close FactBox";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 3);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxOk,CloseMessage')]
    procedure Page_RunModal_FactBox_Row_None_RaisesMsg_Closes()
    // CLAIM: OK on a Worksheet with a FactBox without triggers, on a row; OnQueryClosePage raises an error for every action but LookupCancel, with a MessageHandler: Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;
    var
        Pg: Page "PLE Close FactBox";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 3);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxOk')]
    procedure Page_RunModal_FactBox_Row_OpenTrue_Allowed_Closes()
    // CLAIM: OK on a Worksheet with a FactBox without triggers, on a row, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage allows the close: Answer=LookupOK;Log=Q LookupOK;C;
    var
        Pg: Page "PLE Close FactBox";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 1);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupOK;Log=Q LookupOK;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxOk')]
    procedure Page_RunModal_FactBox_Row_OpenTrue_Refused_Closes()
    // CLAIM: OK on a Worksheet with a FactBox without triggers, on a row, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage answers false for every action but LookupCancel: Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;
    var
        Pg: Page "PLE Close FactBox";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 2);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxOk')]
    procedure Page_RunModal_FactBox_Row_OpenTrue_Raises_NoClose()
    // CLAIM: OK on a Worksheet with a FactBox without triggers, on a row, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage raises an error for every action but LookupCancel, no MessageHandler: Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;
    var
        Pg: Page "PLE Close FactBox";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 3);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxOk,CloseMessage')]
    procedure Page_RunModal_FactBox_Row_OpenTrue_RaisesMsg_Closes()
    // CLAIM: OK on a Worksheet with a FactBox without triggers, on a row, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage raises an error for every action but LookupCancel, with a MessageHandler: Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;
    var
        Pg: Page "PLE Close FactBox";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 3);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxLogOk')]
    procedure Page_RunModal_FactBoxLog_Empty_None_Allowed_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that has OnQueryClosePage and OnClosePage, on a new line of an empty table; OnQueryClosePage allows the close: Answer=LookupOK;Log=P None;Q LookupOK;PC;C;
    var
        Pg: Page "PLE Close FactBoxLog";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 1);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupOK;Log=P None;Q LookupOK;PC;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxLogOk')]
    procedure Page_RunModal_FactBoxLog_Empty_None_Refused_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that has OnQueryClosePage and OnClosePage, on a new line of an empty table; OnQueryClosePage answers false for every action but LookupCancel: Answer=LookupCancel;Log=P None;Q LookupOK;P None;Q LookupCancel;PC;C;
    var
        Pg: Page "PLE Close FactBoxLog";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 2);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=P None;Q LookupOK;P None;Q LookupCancel;PC;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxLogOk')]
    procedure Page_RunModal_FactBoxLog_Empty_None_Raises_NoClose()
    // CLAIM: OK on a Worksheet with a FactBox that has OnQueryClosePage and OnClosePage, on a new line of an empty table; OnQueryClosePage raises an error for every action but LookupCancel, no MessageHandler: Answer=error TestWrapped:MissingUIHandler;Log=P None;Q LookupOK;
    var
        Pg: Page "PLE Close FactBoxLog";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 3);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=error TestWrapped:MissingUIHandler;Log=P None;Q LookupOK;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxLogOk,CloseMessage')]
    procedure Page_RunModal_FactBoxLog_Empty_None_RaisesMsg_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that has OnQueryClosePage and OnClosePage, on a new line of an empty table; OnQueryClosePage raises an error for every action but LookupCancel, with a MessageHandler: Answer=LookupCancel;Log=P None;Q LookupOK;M;P None;Q LookupCancel;PC;C;
    var
        Pg: Page "PLE Close FactBoxLog";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 3);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=P None;Q LookupOK;M;P None;Q LookupCancel;PC;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxLogOk')]
    procedure Page_RunModal_FactBoxLog_Empty_OpenTrue_Allowed_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that has OnQueryClosePage and OnClosePage, on a new line of an empty table, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage allows the close: Answer=LookupOK;Log=P None;Q LookupOK;PC;C;
    var
        Pg: Page "PLE Close FactBoxLog";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 1);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupOK;Log=P None;Q LookupOK;PC;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxLogOk')]
    procedure Page_RunModal_FactBoxLog_Empty_OpenTrue_Refused_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that has OnQueryClosePage and OnClosePage, on a new line of an empty table, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage answers false for every action but LookupCancel: Answer=LookupCancel;Log=P None;Q LookupOK;P None;Q LookupCancel;PC;C;
    var
        Pg: Page "PLE Close FactBoxLog";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 2);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=P None;Q LookupOK;P None;Q LookupCancel;PC;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxLogOk')]
    procedure Page_RunModal_FactBoxLog_Empty_OpenTrue_Raises_NoClose()
    // CLAIM: OK on a Worksheet with a FactBox that has OnQueryClosePage and OnClosePage, on a new line of an empty table, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage raises an error for every action but LookupCancel, no MessageHandler: Answer=error TestWrapped:MissingUIHandler;Log=P None;Q LookupOK;
    var
        Pg: Page "PLE Close FactBoxLog";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 3);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=error TestWrapped:MissingUIHandler;Log=P None;Q LookupOK;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxLogOk,CloseMessage')]
    procedure Page_RunModal_FactBoxLog_Empty_OpenTrue_RaisesMsg_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that has OnQueryClosePage and OnClosePage, on a new line of an empty table, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage raises an error for every action but LookupCancel, with a MessageHandler: Answer=LookupCancel;Log=P None;Q LookupOK;M;P None;Q LookupCancel;PC;C;
    var
        Pg: Page "PLE Close FactBoxLog";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 3);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=P None;Q LookupOK;M;P None;Q LookupCancel;PC;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxLogOk')]
    procedure Page_RunModal_FactBoxLog_Row_None_Allowed_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that has OnQueryClosePage and OnClosePage, on a row; OnQueryClosePage allows the close: Answer=LookupOK;Log=P None;Q LookupOK;PC;C;
    var
        Pg: Page "PLE Close FactBoxLog";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 1);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupOK;Log=P None;Q LookupOK;PC;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxLogOk')]
    procedure Page_RunModal_FactBoxLog_Row_None_Refused_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that has OnQueryClosePage and OnClosePage, on a row; OnQueryClosePage answers false for every action but LookupCancel: Answer=LookupCancel;Log=P None;Q LookupOK;P None;Q LookupCancel;PC;C;
    var
        Pg: Page "PLE Close FactBoxLog";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 2);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=P None;Q LookupOK;P None;Q LookupCancel;PC;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxLogOk')]
    procedure Page_RunModal_FactBoxLog_Row_None_Raises_NoClose()
    // CLAIM: OK on a Worksheet with a FactBox that has OnQueryClosePage and OnClosePage, on a row; OnQueryClosePage raises an error for every action but LookupCancel, no MessageHandler: Answer=error TestWrapped:MissingUIHandler;Log=P None;Q LookupOK;
    var
        Pg: Page "PLE Close FactBoxLog";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 3);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=error TestWrapped:MissingUIHandler;Log=P None;Q LookupOK;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxLogOk,CloseMessage')]
    procedure Page_RunModal_FactBoxLog_Row_None_RaisesMsg_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that has OnQueryClosePage and OnClosePage, on a row; OnQueryClosePage raises an error for every action but LookupCancel, with a MessageHandler: Answer=LookupCancel;Log=P None;Q LookupOK;M;P None;Q LookupCancel;PC;C;
    var
        Pg: Page "PLE Close FactBoxLog";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 3);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=P None;Q LookupOK;M;P None;Q LookupCancel;PC;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxLogOk')]
    procedure Page_RunModal_FactBoxLog_Row_OpenTrue_Allowed_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that has OnQueryClosePage and OnClosePage, on a row, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage allows the close: Answer=LookupOK;Log=P None;Q LookupOK;PC;C;
    var
        Pg: Page "PLE Close FactBoxLog";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 1);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupOK;Log=P None;Q LookupOK;PC;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxLogOk')]
    procedure Page_RunModal_FactBoxLog_Row_OpenTrue_Refused_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that has OnQueryClosePage and OnClosePage, on a row, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage answers false for every action but LookupCancel: Answer=LookupCancel;Log=P None;Q LookupOK;P None;Q LookupCancel;PC;C;
    var
        Pg: Page "PLE Close FactBoxLog";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 2);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=P None;Q LookupOK;P None;Q LookupCancel;PC;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxLogOk')]
    procedure Page_RunModal_FactBoxLog_Row_OpenTrue_Raises_NoClose()
    // CLAIM: OK on a Worksheet with a FactBox that has OnQueryClosePage and OnClosePage, on a row, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage raises an error for every action but LookupCancel, no MessageHandler: Answer=error TestWrapped:MissingUIHandler;Log=P None;Q LookupOK;
    var
        Pg: Page "PLE Close FactBoxLog";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 3);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=error TestWrapped:MissingUIHandler;Log=P None;Q LookupOK;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxLogOk,CloseMessage')]
    procedure Page_RunModal_FactBoxLog_Row_OpenTrue_RaisesMsg_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that has OnQueryClosePage and OnClosePage, on a row, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage raises an error for every action but LookupCancel, with a MessageHandler: Answer=LookupCancel;Log=P None;Q LookupOK;M;P None;Q LookupCancel;PC;C;
    var
        Pg: Page "PLE Close FactBoxLog";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 3);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=P None;Q LookupOK;M;P None;Q LookupCancel;PC;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxCallOk')]
    procedure Page_RunModal_FactBoxCall_Empty_None_Allowed_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that OnAfterGetCurrRecord of the page calls, on a new line of an empty table; OnQueryClosePage allows the close: Answer=LookupOK;Log=Q LookupOK;C;
    var
        Pg: Page "PLE Close FactBoxCall";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 1);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupOK;Log=Q LookupOK;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxCallOk')]
    procedure Page_RunModal_FactBoxCall_Empty_None_Refused_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that OnAfterGetCurrRecord of the page calls, on a new line of an empty table; OnQueryClosePage answers false for every action but LookupCancel: Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;
    var
        Pg: Page "PLE Close FactBoxCall";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 2);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxCallOk')]
    procedure Page_RunModal_FactBoxCall_Empty_None_Raises_NoClose()
    // CLAIM: OK on a Worksheet with a FactBox that OnAfterGetCurrRecord of the page calls, on a new line of an empty table; OnQueryClosePage raises an error for every action but LookupCancel, no MessageHandler: Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;
    var
        Pg: Page "PLE Close FactBoxCall";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 3);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxCallOk,CloseMessage')]
    procedure Page_RunModal_FactBoxCall_Empty_None_RaisesMsg_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that OnAfterGetCurrRecord of the page calls, on a new line of an empty table; OnQueryClosePage raises an error for every action but LookupCancel, with a MessageHandler: Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;
    var
        Pg: Page "PLE Close FactBoxCall";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 3);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxCallOk')]
    procedure Page_RunModal_FactBoxCall_Empty_OpenTrue_Allowed_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that OnAfterGetCurrRecord of the page calls, on a new line of an empty table, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage allows the close: Answer=LookupOK;Log=Q LookupOK;C;
    var
        Pg: Page "PLE Close FactBoxCall";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 1);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupOK;Log=Q LookupOK;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxCallOk')]
    procedure Page_RunModal_FactBoxCall_Empty_OpenTrue_Refused_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that OnAfterGetCurrRecord of the page calls, on a new line of an empty table, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage answers false for every action but LookupCancel: Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;
    var
        Pg: Page "PLE Close FactBoxCall";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 2);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxCallOk')]
    procedure Page_RunModal_FactBoxCall_Empty_OpenTrue_Raises_NoClose()
    // CLAIM: OK on a Worksheet with a FactBox that OnAfterGetCurrRecord of the page calls, on a new line of an empty table, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage raises an error for every action but LookupCancel, no MessageHandler: Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;
    var
        Pg: Page "PLE Close FactBoxCall";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 3);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxCallOk,CloseMessage')]
    procedure Page_RunModal_FactBoxCall_Empty_OpenTrue_RaisesMsg_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that OnAfterGetCurrRecord of the page calls, on a new line of an empty table, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage raises an error for every action but LookupCancel, with a MessageHandler: Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;
    var
        Pg: Page "PLE Close FactBoxCall";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 3);
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxCallOk')]
    procedure Page_RunModal_FactBoxCall_Row_None_Allowed_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that OnAfterGetCurrRecord of the page calls, on a row; OnQueryClosePage allows the close: Answer=LookupOK;Log=Q LookupOK;C;
    var
        Pg: Page "PLE Close FactBoxCall";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 1);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupOK;Log=Q LookupOK;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxCallOk')]
    procedure Page_RunModal_FactBoxCall_Row_None_Refused_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that OnAfterGetCurrRecord of the page calls, on a row; OnQueryClosePage answers false for every action but LookupCancel: Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;
    var
        Pg: Page "PLE Close FactBoxCall";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 2);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxCallOk')]
    procedure Page_RunModal_FactBoxCall_Row_None_Raises_NoClose()
    // CLAIM: OK on a Worksheet with a FactBox that OnAfterGetCurrRecord of the page calls, on a row; OnQueryClosePage raises an error for every action but LookupCancel, no MessageHandler: Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;
    var
        Pg: Page "PLE Close FactBoxCall";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 3);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxCallOk,CloseMessage')]
    procedure Page_RunModal_FactBoxCall_Row_None_RaisesMsg_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that OnAfterGetCurrRecord of the page calls, on a row; OnQueryClosePage raises an error for every action but LookupCancel, with a MessageHandler: Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;
    var
        Pg: Page "PLE Close FactBoxCall";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(false, 3);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxCallOk')]
    procedure Page_RunModal_FactBoxCall_Row_OpenTrue_Allowed_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that OnAfterGetCurrRecord of the page calls, on a row, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage allows the close: Answer=LookupOK;Log=Q LookupOK;C;
    var
        Pg: Page "PLE Close FactBoxCall";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 1);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupOK;Log=Q LookupOK;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxCallOk')]
    procedure Page_RunModal_FactBoxCall_Row_OpenTrue_Refused_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that OnAfterGetCurrRecord of the page calls, on a row, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage answers false for every action but LookupCancel: Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;
    var
        Pg: Page "PLE Close FactBoxCall";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 2);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxCallOk')]
    procedure Page_RunModal_FactBoxCall_Row_OpenTrue_Raises_NoClose()
    // CLAIM: OK on a Worksheet with a FactBox that OnAfterGetCurrRecord of the page calls, on a row, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage raises an error for every action but LookupCancel, no MessageHandler: Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;
    var
        Pg: Page "PLE Close FactBoxCall";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 3);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=error TestWrapped:MissingUIHandler;Log=Q LookupOK;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [Test]
    [HandlerFunctions('FactBoxCallOk,CloseMessage')]
    procedure Page_RunModal_FactBoxCall_Row_OpenTrue_RaisesMsg_Closes()
    // CLAIM: OK on a Worksheet with a FactBox that OnAfterGetCurrRecord of the page calls, on a row, OnOpenPage sets CurrPage.Editable to true; OnQueryClosePage raises an error for every action but LookupCancel, with a MessageHandler: Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;
    var
        Pg: Page "PLE Close FactBoxCall";
        CloseLog: Codeunit "PLE Close Log";
        Answer: Text;
    begin
        Initialize(true, 3);
        Pg.AddRow();
        Pg.LookupMode(true);
        asserterror
        begin
            Answer := Format(Pg.RunModal());
            Error('PLE marker');
        end;
        if GetLastErrorText() <> 'PLE marker' then
            Answer := 'error ' + GetLastErrorCode();
        Assert.AreEqual('Answer=LookupCancel;Log=Q LookupOK;M;Q LookupCancel;C;', 'Answer=' + Answer + ';Log=' + CloseLog.Get(), 'the answer of the run and the close triggers');
    end;

    [ModalPageHandler]
    procedure NoPartOk(var P: TestPage "PLE Close NoPart")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure FactBoxOk(var P: TestPage "PLE Close FactBox")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure FactBoxLogOk(var P: TestPage "PLE Close FactBoxLog")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure FactBoxCallOk(var P: TestPage "PLE Close FactBoxCall")
    begin
        P.OK().Invoke();
    end;

    [MessageHandler]
    procedure CloseMessage(Message: Text[1024])
    var
        CloseLog: Codeunit "PLE Close Log";
    begin
        CloseLog.Add('M');
    end;
}
