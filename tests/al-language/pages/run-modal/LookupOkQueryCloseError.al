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
// Second batch (pages 86574 to 86577, codeunit 87190; a Worksheet and a Card over the persisted table with no row), measured on 28.5 only:
//   OnQueryClosePage that raises without a MessageHandler makes OK().Invoke() raise, and the run still answers LookupOK (OK without lookup
//   mode). An OnQueryClosePageEvent subscriber that raises behaves the same after OK; on a page without OK the run raises; with a
//   MessageHandler the run answers None.
// Not measured in the second batch: the same on Document, ListPlus, List and a page without PageType.
// BC versions: 27, 28, 29

codeunit 87188 "PLE Close Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        AssignEditable: Boolean;
        Mode: Integer;
        OpenCode: Integer;
        SubscriberMode: Integer;

    procedure Reset(NewAssignEditable: Boolean; NewMode: Integer)
    begin
        Entries := '';
        AssignEditable := NewAssignEditable;
        Mode := NewMode;
        OpenCode := 0;
        SubscriberMode := 0;
    end;

    // For the pages 86574 to 86577. OpenCode is what OnOpenPage assigns to CurrPage.Editable:
    // 0 = nothing, 1 = true, 2 = false, 4 = true then false.
    procedure SetRun(NewOpenCode: Integer; NewSubscriberMode: Integer)
    begin
        OpenCode := NewOpenCode;
        SubscriberMode := NewSubscriberMode;
    end;

    procedure OnOpenCode(): Integer
    begin
        exit(OpenCode);
    end;

    // 3 = the OnQueryClosePageEvent subscriber raises
    procedure SubscriberClose()
    begin
        Add('S');
        if SubscriberMode = 3 then
            Error('PLE subscriber error');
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

page 86574 "PLE Close Worksheet"
{
    PageType = Worksheet;
    SourceTable = "PLE Row";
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
        case CloseLog.OnOpenCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
            4:
                begin
                    CurrPage.Editable := true;
                    CurrPage.Editable := false;
                end;
        end;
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
}

page 86575 "PLE Close Card"
{
    PageType = Card;
    SourceTable = "PLE Row";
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
        case CloseLog.OnOpenCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
            4:
                begin
                    CurrPage.Editable := true;
                    CurrPage.Editable := false;
                end;
        end;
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
}

page 86576 "PLE Sub Worksheet"
{
    PageType = Worksheet;
    SourceTable = "PLE Row";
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
        case CloseLog.OnOpenCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
        end;
    end;
}

page 86577 "PLE Sub Card"
{
    PageType = Card;
    SourceTable = "PLE Row";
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
        case CloseLog.OnOpenCode() of
            1:
                CurrPage.Editable := true;
            2:
                CurrPage.Editable := false;
        end;
    end;
}

codeunit 87190 "PLE Close Subscriber"
{
    [EventSubscriber(ObjectType::Page, Page::"PLE Sub Worksheet", 'OnQueryClosePageEvent', '', false, false)]
    local procedure SubWorksheet(var Rec: Record "PLE Row"; var AllowClose: Boolean)
    var
        CloseLog: Codeunit "PLE Close Log";
    begin
        CloseLog.SubscriberClose();
    end;

    [EventSubscriber(ObjectType::Page, Page::"PLE Sub Card", 'OnQueryClosePageEvent', '', false, false)]
    local procedure SubCard(var Rec: Record "PLE Row"; var AllowClose: Boolean)
    var
        CloseLog: Codeunit "PLE Close Log";
    begin
        CloseLog.SubscriberClose();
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

    // The tests below hold one string per cell: "<OK of the page: f found, n not found, or the error OK raised>,
    // <answer of the run, or E:<error code> when the run raised>,<log>". No row in the table.
    // Route: V = page variable with LookupMode(true), W = page variable without it, S0 = Page.RunModal(Id),
    // SR = Page.RunModal(Id, Rec). Value: o0 = no assignment of CurrPage.Editable, o1 = true, o2 = false,
    // o4 = true then false in OnOpenPage. Log: Q = OnQueryClosePage with the action, C = OnClosePage,
    // S = the OnQueryClosePageEvent subscriber, M = the MessageHandler.
    var
        OkAnswer: Text;

    local procedure Cell(PageId: Integer; Route: Text; OpenCode: Integer; CloseMode: Integer; SubscriberMode: Integer): Text
    var
        Row: Record "PLE Row";
        CloseLog: Codeunit "PLE Close Log";
        Closed: Action;
        Result: Text;
    begin
        Initialize(false, CloseMode);
        CloseLog.SetRun(OpenCode, SubscriberMode);
        OkAnswer := 'nh';
        asserterror
        begin
            case Route of
                'V', 'W':
                    Closed := RunVariable(PageId, Route = 'V');
                'S0':
                    Closed := Page.RunModal(PageId);
                'SR':
                    Closed := Page.RunModal(PageId, Row);
            end;
            Error('PLE marker');
        end;
        if GetLastErrorText() = 'PLE marker' then
            Result := Format(Closed)
        else
            Result := 'E:' + GetLastErrorCode();
        case OkAnswer of
            'found':
                OkAnswer := 'f';
            'TestActionNotFound':
                OkAnswer := 'n';
        end;
        exit(OkAnswer + ',' + Result + ',' + CloseLog.Get());
    end;

    local procedure RunVariable(PageId: Integer; Lookup: Boolean): Action
    var
        CloseWorksheet: Page "PLE Close Worksheet";
        CloseCard: Page "PLE Close Card";
        SubWorksheet: Page "PLE Sub Worksheet";
        SubCard: Page "PLE Sub Card";
    begin
        case PageId of
            Page::"PLE Close Worksheet":
                begin
                    if Lookup then
                        CloseWorksheet.LookupMode(true);
                    exit(CloseWorksheet.RunModal());
                end;
            Page::"PLE Close Card":
                begin
                    if Lookup then
                        CloseCard.LookupMode(true);
                    exit(CloseCard.RunModal());
                end;
            Page::"PLE Sub Worksheet":
                begin
                    if Lookup then
                        SubWorksheet.LookupMode(true);
                    exit(SubWorksheet.RunModal());
                end;
            Page::"PLE Sub Card":
                begin
                    if Lookup then
                        SubCard.LookupMode(true);
                    exit(SubCard.RunModal());
                end;
        end;
    end;

    local procedure AssertTriggerRaisesLookup(PageId: Integer)
    begin
        Assert.AreEqual('TestWrapped:MissingUIHandler,LookupOK,Q LookupOK;', Cell(PageId, 'V', 1, 3, 0), 'V.o1');
        Assert.AreEqual('TestWrapped:MissingUIHandler,LookupOK,Q LookupOK;', Cell(PageId, 'S0', 1, 3, 0), 'S0.o1');
        Assert.AreEqual('TestWrapped:MissingUIHandler,LookupOK,Q LookupOK;', Cell(PageId, 'SR', 1, 3, 0), 'SR.o1');
    end;

    local procedure AssertTriggerRaisesNoLookup(PageId: Integer)
    begin
        Assert.AreEqual('TestWrapped:MissingUIHandler,OK,Q OK;', Cell(PageId, 'W', 0, 3, 0), 'W.o0');
        Assert.AreEqual('TestWrapped:MissingUIHandler,OK,Q OK;', Cell(PageId, 'W', 1, 3, 0), 'W.o1');
        Assert.AreEqual('TestWrapped:MissingUIHandler,OK,Q OK;', Cell(PageId, 'W', 2, 3, 0), 'W.o2');
        Assert.AreEqual('TestWrapped:MissingUIHandler,OK,Q OK;', Cell(PageId, 'W', 4, 3, 0), 'W.o4');
    end;

    local procedure AssertSubscriberRaisesWithOk(PageId: Integer)
    begin
        Assert.AreEqual('TestWrapped:MissingUIHandler,LookupOK,S;', Cell(PageId, 'V', 1, 1, 3), 'V.o1');
        Assert.AreEqual('TestWrapped:MissingUIHandler,LookupOK,S;', Cell(PageId, 'S0', 1, 1, 3), 'S0.o1');
        Assert.AreEqual('TestWrapped:MissingUIHandler,LookupOK,S;', Cell(PageId, 'SR', 1, 1, 3), 'SR.o1');
    end;

    local procedure AssertSubscriberRaisesNoOk(PageId: Integer)
    begin
        Assert.AreEqual('n,E:MissingUIHandler,S;', Cell(PageId, 'V', 2, 1, 3), 'V.o2');
        Assert.AreEqual('n,E:MissingUIHandler,S;', Cell(PageId, 'S0', 2, 1, 3), 'S0.o2');
        Assert.AreEqual('n,E:MissingUIHandler,S;', Cell(PageId, 'SR', 2, 1, 3), 'SR.o2');
    end;

    local procedure AssertSubscriberRaisesNoLookup(PageId: Integer)
    begin
        Assert.AreEqual('TestWrapped:MissingUIHandler,OK,S;', Cell(PageId, 'W', 1, 1, 3), 'W.o1');
        Assert.AreEqual('TestWrapped:MissingUIHandler,OK,S;', Cell(PageId, 'W', 2, 1, 3), 'W.o2');
    end;

    local procedure AssertSubscriberMessageWithOk(PageId: Integer)
    begin
        Assert.AreEqual('f,None,S;M;S;M;', Cell(PageId, 'V', 1, 1, 3), 'V.o1');
        Assert.AreEqual('f,None,S;M;S;M;', Cell(PageId, 'S0', 1, 1, 3), 'S0.o1');
        Assert.AreEqual('f,None,S;M;S;M;', Cell(PageId, 'SR', 1, 1, 3), 'SR.o1');
    end;

    local procedure AssertSubscriberMessageNoOk(PageId: Integer)
    begin
        Assert.AreEqual('n,None,S;M;', Cell(PageId, 'V', 2, 1, 3), 'V.o2');
        Assert.AreEqual('n,None,S;M;', Cell(PageId, 'S0', 2, 1, 3), 'S0.o2');
        Assert.AreEqual('n,None,S;M;', Cell(PageId, 'SR', 2, 1, 3), 'SR.o2');
    end;

    local procedure AssertSubscriberMessageNoLookup(PageId: Integer)
    begin
        Assert.AreEqual('f,None,S;M;S;M;', Cell(PageId, 'W', 1, 1, 3), 'W.o1');
        Assert.AreEqual('f,None,S;M;S;M;', Cell(PageId, 'W', 2, 1, 3), 'W.o2');
    end;

    [Test]
    [HandlerFunctions('CloseWorksheetOk')]
    procedure Page_RunModal_Worksheet_TriggerRaises_Lookup()
    // CLAIM: no row, OnQueryClosePage raises, no MessageHandler: OK raises MissingUIHandler, the run still answers LookupOK.
    begin
        AssertTriggerRaisesLookup(Page::"PLE Close Worksheet");
    end;

    [Test]
    [HandlerFunctions('CloseWorksheetOk')]
    procedure Page_RunModal_Worksheet_TriggerRaises_NoLookup()
    // CLAIM: the same for a page variable not in lookup mode: the run answers OK.
    begin
        AssertTriggerRaisesNoLookup(Page::"PLE Close Worksheet");
    end;

    [Test]
    [HandlerFunctions('CloseCardOk')]
    procedure Page_RunModal_Card_TriggerRaises_Lookup()
    // CLAIM: Card, OnQueryClosePage raises in a lookup run over no row.
    begin
        AssertTriggerRaisesLookup(Page::"PLE Close Card");
    end;

    [Test]
    [HandlerFunctions('CloseCardOk')]
    procedure Page_RunModal_Card_TriggerRaises_NoLookup()
    // CLAIM: Card, OnQueryClosePage raises, page variable not in lookup mode.
    begin
        AssertTriggerRaisesNoLookup(Page::"PLE Close Card");
    end;

    [Test]
    [HandlerFunctions('SubWorksheetOk')]
    procedure Page_RunModal_Worksheet_SubscriberRaises_Ok()
    // CLAIM: the OnQueryClosePageEvent subscriber raises after OK, no MessageHandler: OK raises, the run answers LookupOK.
    begin
        AssertSubscriberRaisesWithOk(Page::"PLE Sub Worksheet");
    end;

    [Test]
    [HandlerFunctions('SubWorksheetOk')]
    procedure Page_RunModal_Worksheet_SubscriberRaises_NoOk()
    // CLAIM: the subscriber raises on a page without OK: the run raises MissingUIHandler.
    begin
        AssertSubscriberRaisesNoOk(Page::"PLE Sub Worksheet");
    end;

    [Test]
    [HandlerFunctions('SubWorksheetOk')]
    procedure Page_RunModal_Worksheet_SubscriberRaises_NoLookup()
    // CLAIM: the subscriber raises, page variable not in lookup mode.
    begin
        AssertSubscriberRaisesNoLookup(Page::"PLE Sub Worksheet");
    end;

    [Test]
    [HandlerFunctions('SubWorksheetOk,CloseMessage')]
    procedure Page_RunModal_Worksheet_SubscriberMessage_Ok()
    // CLAIM: the subscriber raises with a MessageHandler: the run answers None, not LookupCancel as for the trigger.
    begin
        AssertSubscriberMessageWithOk(Page::"PLE Sub Worksheet");
    end;

    [Test]
    [HandlerFunctions('SubWorksheetOk,CloseMessage')]
    procedure Page_RunModal_Worksheet_SubscriberMessage_NoOk()
    // CLAIM: the same on a page without OK.
    begin
        AssertSubscriberMessageNoOk(Page::"PLE Sub Worksheet");
    end;

    [Test]
    [HandlerFunctions('SubWorksheetOk,CloseMessage')]
    procedure Page_RunModal_Worksheet_SubscriberMessage_NoLookup()
    // CLAIM: the same for a page variable not in lookup mode.
    begin
        AssertSubscriberMessageNoLookup(Page::"PLE Sub Worksheet");
    end;

    [Test]
    [HandlerFunctions('SubCardOk')]
    procedure Page_RunModal_Card_SubscriberRaises_Ok()
    // CLAIM: Card, the subscriber raises after OK.
    begin
        AssertSubscriberRaisesWithOk(Page::"PLE Sub Card");
    end;

    [Test]
    [HandlerFunctions('SubCardOk')]
    procedure Page_RunModal_Card_SubscriberRaises_NoOk()
    // CLAIM: Card, the subscriber raises on a page without OK.
    begin
        AssertSubscriberRaisesNoOk(Page::"PLE Sub Card");
    end;

    [Test]
    [HandlerFunctions('SubCardOk')]
    procedure Page_RunModal_Card_SubscriberRaises_NoLookup()
    // CLAIM: Card, the subscriber raises, page variable not in lookup mode.
    begin
        AssertSubscriberRaisesNoLookup(Page::"PLE Sub Card");
    end;

    [Test]
    [HandlerFunctions('SubCardOk,CloseMessage')]
    procedure Page_RunModal_Card_SubscriberMessage_Ok()
    // CLAIM: Card, the subscriber raises with a MessageHandler.
    begin
        AssertSubscriberMessageWithOk(Page::"PLE Sub Card");
    end;

    [Test]
    [HandlerFunctions('SubCardOk,CloseMessage')]
    procedure Page_RunModal_Card_SubscriberMessage_NoOk()
    // CLAIM: Card, the same on a page without OK.
    begin
        AssertSubscriberMessageNoOk(Page::"PLE Sub Card");
    end;

    [Test]
    [HandlerFunctions('SubCardOk,CloseMessage')]
    procedure Page_RunModal_Card_SubscriberMessage_NoLookup()
    // CLAIM: Card, the same for a page variable not in lookup mode.
    begin
        AssertSubscriberMessageNoLookup(Page::"PLE Sub Card");
    end;

    [ModalPageHandler]
    procedure CloseWorksheetOk(var P: TestPage "PLE Close Worksheet")
    begin
        if TryCloseWorksheetOk(P) then
            OkAnswer := 'found'
        else
            OkAnswer := GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TryCloseWorksheetOk(var P: TestPage "PLE Close Worksheet")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure CloseCardOk(var P: TestPage "PLE Close Card")
    begin
        if TryCloseCardOk(P) then
            OkAnswer := 'found'
        else
            OkAnswer := GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TryCloseCardOk(var P: TestPage "PLE Close Card")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure SubWorksheetOk(var P: TestPage "PLE Sub Worksheet")
    begin
        if TrySubWorksheetOk(P) then
            OkAnswer := 'found'
        else
            OkAnswer := GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TrySubWorksheetOk(var P: TestPage "PLE Sub Worksheet")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure SubCardOk(var P: TestPage "PLE Sub Card")
    begin
        if TrySubCardOk(P) then
            OkAnswer := 'found'
        else
            OkAnswer := GetLastErrorCode();
    end;

    [TryFunction]
    local procedure TrySubCardOk(var P: TestPage "PLE Sub Card")
    begin
        P.OK().Invoke();
    end;
}
