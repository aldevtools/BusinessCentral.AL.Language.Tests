// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-onqueryclosepage-trigger
// Scope: in-scope
// Fixtures used: Assert; table "LT MC Close Row" (ModalCloseRow.al)
// Probe: written against BC 27.5, 28.5 and 29.0. Runner issue 6924, corpus pull request 2350.
// Facts: as ModalCloseOutsideLookup*.al (modal page outside lookup mode, a handler or page action error, the platform closes the page), but the page holds TWO ListParts. Both declare OnQueryClosePage (TrigTrig), or only one does (TrigPlain: the first declares it; PlainTrig: the second). The cell name says what refuses: the page only, one part, or all. BC asks the parts in reverse layout order (the last part first, then the one before it, then the page), asks only parts that declare OnQueryClosePage, and stops at the first part that refuses: a part after it in the walk, and the page, are not asked. Every cell raises "The page cannot be closed at this time." (code FormCloseNotAllowed) when anything refuses.
// Refused close and asserterror: every cell here has RunModal in the asserterror statement itself. FormCloseNotAllowed holds only then. When
//   asserterror holds a procedure that calls RunModal, the refused close keeps the handler or action error (master:
//   WbModalHandlerCloseTests.al, cells Twin2352_*_ViaProc_*; ModalCloseErrorOrigin.al separates the call sites).

codeunit 55370 "LT MC Two Trace"
{
    SingleInstance = true;

    procedure Reset(PageOk: Boolean; PartAOk: Boolean; PartBOk: Boolean)
    begin
        Trace := '';
        AllowPage := PageOk;
        AllowPartA := PartAOk;
        AllowPartB := PartBOk;
    end;

    procedure Add(Source: Text; CloseAction: Action)
    begin
        if Trace <> '' then
            Trace += '|';
        Trace += Source + ':' + Format(CloseAction, 0, 9);
    end;

    procedure GetTrace(): Text
    begin
        exit(Trace);
    end;

    procedure IsCloseAllowed(Source: Text): Boolean
    begin
        case Source of
            'Page':
                exit(AllowPage);
            'Part', 'PartA':
                exit(AllowPartA);
            else
                exit(AllowPartB);
        end;
    end;

    var
        Trace: Text;
        AllowPage: Boolean;
        AllowPartA: Boolean;
        AllowPartB: Boolean;
}

page 55371 "LT MC Two PartA"
{
    PageType = ListPart;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Two Trace";
    begin
        T.Add('PartA', CloseAction);
        exit(T.IsCloseAllowed('PartA'));
    end;
}

page 55372 "LT MC Two PartB"
{
    PageType = ListPart;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Two Trace";
    begin
        T.Add('PartB', CloseAction);
        exit(T.IsCloseAllowed('PartB'));
    end;
}

page 55373 "LT MC Two PartPlain"
{
    PageType = ListPart;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }
}

page 55374 "LT MC Two Document TrigTrig"
{
    PageType = Document;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { group(G) { field(No; Rec."No.") { ApplicationArea = All; } } part(Lines0; "LT MC Two PartA") { ApplicationArea = All; } part(Lines1; "LT MC Two PartB") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Two Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 55375 "LT MC Two Document TrigPlain"
{
    PageType = Document;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { group(G) { field(No; Rec."No.") { ApplicationArea = All; } } part(Lines0; "LT MC Two PartA") { ApplicationArea = All; } part(Lines1; "LT MC Two PartPlain") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Two Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 55376 "LT MC Two Document PlainTrig"
{
    PageType = Document;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { group(G) { field(No; Rec."No.") { ApplicationArea = All; } } part(Lines0; "LT MC Two PartPlain") { ApplicationArea = All; } part(Lines1; "LT MC Two PartB") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Two Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 55377 "LT MC Two Card TrigTrig"
{
    PageType = Card;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { group(G) { field(No; Rec."No.") { ApplicationArea = All; } } part(Lines0; "LT MC Two PartA") { ApplicationArea = All; } part(Lines1; "LT MC Two PartB") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Two Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 55378 "LT MC Two Card TrigPlain"
{
    PageType = Card;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { group(G) { field(No; Rec."No.") { ApplicationArea = All; } } part(Lines0; "LT MC Two PartA") { ApplicationArea = All; } part(Lines1; "LT MC Two PartPlain") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Two Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 55379 "LT MC Two Card PlainTrig"
{
    PageType = Card;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { group(G) { field(No; Rec."No.") { ApplicationArea = All; } } part(Lines0; "LT MC Two PartPlain") { ApplicationArea = All; } part(Lines1; "LT MC Two PartB") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Two Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 55380 "LT MC Two List TrigTrig"
{
    PageType = List;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { part(Lines0; "LT MC Two PartA") { ApplicationArea = All; } part(Lines1; "LT MC Two PartB") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Two Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 55381 "LT MC Two List TrigPlain"
{
    PageType = List;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { part(Lines0; "LT MC Two PartA") { ApplicationArea = All; } part(Lines1; "LT MC Two PartPlain") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Two Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 55382 "LT MC Two List PlainTrig"
{
    PageType = List;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { part(Lines0; "LT MC Two PartPlain") { ApplicationArea = All; } part(Lines1; "LT MC Two PartB") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Two Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 55383 "LT MC Two Worksheet TrigTrig"
{
    PageType = Worksheet;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { part(Lines0; "LT MC Two PartA") { ApplicationArea = All; } part(Lines1; "LT MC Two PartB") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Two Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 55384 "LT MC Two Worksheet TrigPlain"
{
    PageType = Worksheet;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { part(Lines0; "LT MC Two PartA") { ApplicationArea = All; } part(Lines1; "LT MC Two PartPlain") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Two Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 55385 "LT MC Two Worksheet PlainTrig"
{
    PageType = Worksheet;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { part(Lines0; "LT MC Two PartPlain") { ApplicationArea = All; } part(Lines1; "LT MC Two PartB") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Two Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

codeunit 55386 "LT MC Two Parts Close"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('H_Document_TrigTrig_Herr')]
    procedure NoLookup_Document_TrigTrig_Herr_AllowAll()
    var
        P: Page "LT MC Two Document TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigTrig_Herr')]
    procedure NoLookup_Document_TrigTrig_Herr_RefuseAll()
    var
        P: Page "LT MC Two Document TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigTrig_Herr')]
    procedure NoLookup_Document_TrigTrig_Herr_RefuseFirstPart()
    var
        P: Page "LT MC Two Document TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigTrig_Herr')]
    procedure NoLookup_Document_TrigTrig_Herr_RefuseSecondPart()
    var
        P: Page "LT MC Two Document TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigTrig_Herr')]
    procedure NoLookup_Document_TrigTrig_Herr_RefusePageOnly()
    var
        P: Page "LT MC Two Document TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigTrig_Aerr')]
    procedure NoLookup_Document_TrigTrig_Aerr_AllowAll()
    var
        P: Page "LT MC Two Document TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigTrig_Aerr')]
    procedure NoLookup_Document_TrigTrig_Aerr_RefuseAll()
    var
        P: Page "LT MC Two Document TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigTrig_Aerr')]
    procedure NoLookup_Document_TrigTrig_Aerr_RefuseFirstPart()
    var
        P: Page "LT MC Two Document TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigTrig_Aerr')]
    procedure NoLookup_Document_TrigTrig_Aerr_RefuseSecondPart()
    var
        P: Page "LT MC Two Document TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigTrig_Aerr')]
    procedure NoLookup_Document_TrigTrig_Aerr_RefusePageOnly()
    var
        P: Page "LT MC Two Document TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigPlain_Herr')]
    procedure NoLookup_Document_TrigPlain_Herr_AllowAll()
    var
        P: Page "LT MC Two Document TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigPlain_Herr')]
    procedure NoLookup_Document_TrigPlain_Herr_RefuseAll()
    var
        P: Page "LT MC Two Document TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigPlain_Herr')]
    procedure NoLookup_Document_TrigPlain_Herr_RefuseTrigPart()
    var
        P: Page "LT MC Two Document TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigPlain_Herr')]
    procedure NoLookup_Document_TrigPlain_Herr_RefusePageOnly()
    var
        P: Page "LT MC Two Document TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigPlain_Aerr')]
    procedure NoLookup_Document_TrigPlain_Aerr_AllowAll()
    var
        P: Page "LT MC Two Document TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigPlain_Aerr')]
    procedure NoLookup_Document_TrigPlain_Aerr_RefuseAll()
    var
        P: Page "LT MC Two Document TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigPlain_Aerr')]
    procedure NoLookup_Document_TrigPlain_Aerr_RefuseTrigPart()
    var
        P: Page "LT MC Two Document TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigPlain_Aerr')]
    procedure NoLookup_Document_TrigPlain_Aerr_RefusePageOnly()
    var
        P: Page "LT MC Two Document TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_PlainTrig_Herr')]
    procedure NoLookup_Document_PlainTrig_Herr_AllowAll()
    var
        P: Page "LT MC Two Document PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_PlainTrig_Herr')]
    procedure NoLookup_Document_PlainTrig_Herr_RefuseAll()
    var
        P: Page "LT MC Two Document PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_PlainTrig_Herr')]
    procedure NoLookup_Document_PlainTrig_Herr_RefuseTrigPart()
    var
        P: Page "LT MC Two Document PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_PlainTrig_Herr')]
    procedure NoLookup_Document_PlainTrig_Herr_RefusePageOnly()
    var
        P: Page "LT MC Two Document PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_PlainTrig_Aerr')]
    procedure NoLookup_Document_PlainTrig_Aerr_AllowAll()
    var
        P: Page "LT MC Two Document PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_PlainTrig_Aerr')]
    procedure NoLookup_Document_PlainTrig_Aerr_RefuseAll()
    var
        P: Page "LT MC Two Document PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_PlainTrig_Aerr')]
    procedure NoLookup_Document_PlainTrig_Aerr_RefuseTrigPart()
    var
        P: Page "LT MC Two Document PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_PlainTrig_Aerr')]
    procedure NoLookup_Document_PlainTrig_Aerr_RefusePageOnly()
    var
        P: Page "LT MC Two Document PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_TrigTrig_Herr')]
    procedure NoLookup_Card_TrigTrig_Herr_AllowAll()
    var
        P: Page "LT MC Two Card TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_TrigTrig_Herr')]
    procedure NoLookup_Card_TrigTrig_Herr_RefuseAll()
    var
        P: Page "LT MC Two Card TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_TrigTrig_Herr')]
    procedure NoLookup_Card_TrigTrig_Herr_RefuseFirstPart()
    var
        P: Page "LT MC Two Card TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_TrigTrig_Herr')]
    procedure NoLookup_Card_TrigTrig_Herr_RefuseSecondPart()
    var
        P: Page "LT MC Two Card TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_TrigTrig_Herr')]
    procedure NoLookup_Card_TrigTrig_Herr_RefusePageOnly()
    var
        P: Page "LT MC Two Card TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_TrigTrig_Aerr')]
    procedure NoLookup_Card_TrigTrig_Aerr_AllowAll()
    var
        P: Page "LT MC Two Card TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_TrigTrig_Aerr')]
    procedure NoLookup_Card_TrigTrig_Aerr_RefuseAll()
    var
        P: Page "LT MC Two Card TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_TrigTrig_Aerr')]
    procedure NoLookup_Card_TrigTrig_Aerr_RefuseFirstPart()
    var
        P: Page "LT MC Two Card TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_TrigTrig_Aerr')]
    procedure NoLookup_Card_TrigTrig_Aerr_RefuseSecondPart()
    var
        P: Page "LT MC Two Card TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_TrigTrig_Aerr')]
    procedure NoLookup_Card_TrigTrig_Aerr_RefusePageOnly()
    var
        P: Page "LT MC Two Card TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_TrigPlain_Herr')]
    procedure NoLookup_Card_TrigPlain_Herr_AllowAll()
    var
        P: Page "LT MC Two Card TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_TrigPlain_Herr')]
    procedure NoLookup_Card_TrigPlain_Herr_RefuseAll()
    var
        P: Page "LT MC Two Card TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_TrigPlain_Herr')]
    procedure NoLookup_Card_TrigPlain_Herr_RefuseTrigPart()
    var
        P: Page "LT MC Two Card TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_TrigPlain_Herr')]
    procedure NoLookup_Card_TrigPlain_Herr_RefusePageOnly()
    var
        P: Page "LT MC Two Card TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_TrigPlain_Aerr')]
    procedure NoLookup_Card_TrigPlain_Aerr_AllowAll()
    var
        P: Page "LT MC Two Card TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_TrigPlain_Aerr')]
    procedure NoLookup_Card_TrigPlain_Aerr_RefuseAll()
    var
        P: Page "LT MC Two Card TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_TrigPlain_Aerr')]
    procedure NoLookup_Card_TrigPlain_Aerr_RefuseTrigPart()
    var
        P: Page "LT MC Two Card TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_TrigPlain_Aerr')]
    procedure NoLookup_Card_TrigPlain_Aerr_RefusePageOnly()
    var
        P: Page "LT MC Two Card TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_PlainTrig_Herr')]
    procedure NoLookup_Card_PlainTrig_Herr_AllowAll()
    var
        P: Page "LT MC Two Card PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_PlainTrig_Herr')]
    procedure NoLookup_Card_PlainTrig_Herr_RefuseAll()
    var
        P: Page "LT MC Two Card PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_PlainTrig_Herr')]
    procedure NoLookup_Card_PlainTrig_Herr_RefuseTrigPart()
    var
        P: Page "LT MC Two Card PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_PlainTrig_Herr')]
    procedure NoLookup_Card_PlainTrig_Herr_RefusePageOnly()
    var
        P: Page "LT MC Two Card PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_PlainTrig_Aerr')]
    procedure NoLookup_Card_PlainTrig_Aerr_AllowAll()
    var
        P: Page "LT MC Two Card PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_PlainTrig_Aerr')]
    procedure NoLookup_Card_PlainTrig_Aerr_RefuseAll()
    var
        P: Page "LT MC Two Card PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_PlainTrig_Aerr')]
    procedure NoLookup_Card_PlainTrig_Aerr_RefuseTrigPart()
    var
        P: Page "LT MC Two Card PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Card_PlainTrig_Aerr')]
    procedure NoLookup_Card_PlainTrig_Aerr_RefusePageOnly()
    var
        P: Page "LT MC Two Card PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_TrigTrig_Herr')]
    procedure NoLookup_List_TrigTrig_Herr_AllowAll()
    var
        P: Page "LT MC Two List TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_TrigTrig_Herr')]
    procedure NoLookup_List_TrigTrig_Herr_RefuseAll()
    var
        P: Page "LT MC Two List TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_TrigTrig_Herr')]
    procedure NoLookup_List_TrigTrig_Herr_RefuseFirstPart()
    var
        P: Page "LT MC Two List TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_TrigTrig_Herr')]
    procedure NoLookup_List_TrigTrig_Herr_RefuseSecondPart()
    var
        P: Page "LT MC Two List TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_TrigTrig_Herr')]
    procedure NoLookup_List_TrigTrig_Herr_RefusePageOnly()
    var
        P: Page "LT MC Two List TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_TrigTrig_Aerr')]
    procedure NoLookup_List_TrigTrig_Aerr_AllowAll()
    var
        P: Page "LT MC Two List TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_TrigTrig_Aerr')]
    procedure NoLookup_List_TrigTrig_Aerr_RefuseAll()
    var
        P: Page "LT MC Two List TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_TrigTrig_Aerr')]
    procedure NoLookup_List_TrigTrig_Aerr_RefuseFirstPart()
    var
        P: Page "LT MC Two List TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_TrigTrig_Aerr')]
    procedure NoLookup_List_TrigTrig_Aerr_RefuseSecondPart()
    var
        P: Page "LT MC Two List TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_TrigTrig_Aerr')]
    procedure NoLookup_List_TrigTrig_Aerr_RefusePageOnly()
    var
        P: Page "LT MC Two List TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_TrigPlain_Herr')]
    procedure NoLookup_List_TrigPlain_Herr_AllowAll()
    var
        P: Page "LT MC Two List TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_TrigPlain_Herr')]
    procedure NoLookup_List_TrigPlain_Herr_RefuseAll()
    var
        P: Page "LT MC Two List TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_TrigPlain_Herr')]
    procedure NoLookup_List_TrigPlain_Herr_RefuseTrigPart()
    var
        P: Page "LT MC Two List TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_TrigPlain_Herr')]
    procedure NoLookup_List_TrigPlain_Herr_RefusePageOnly()
    var
        P: Page "LT MC Two List TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_TrigPlain_Aerr')]
    procedure NoLookup_List_TrigPlain_Aerr_AllowAll()
    var
        P: Page "LT MC Two List TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_TrigPlain_Aerr')]
    procedure NoLookup_List_TrigPlain_Aerr_RefuseAll()
    var
        P: Page "LT MC Two List TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_TrigPlain_Aerr')]
    procedure NoLookup_List_TrigPlain_Aerr_RefuseTrigPart()
    var
        P: Page "LT MC Two List TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_TrigPlain_Aerr')]
    procedure NoLookup_List_TrigPlain_Aerr_RefusePageOnly()
    var
        P: Page "LT MC Two List TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_PlainTrig_Herr')]
    procedure NoLookup_List_PlainTrig_Herr_AllowAll()
    var
        P: Page "LT MC Two List PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_PlainTrig_Herr')]
    procedure NoLookup_List_PlainTrig_Herr_RefuseAll()
    var
        P: Page "LT MC Two List PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_PlainTrig_Herr')]
    procedure NoLookup_List_PlainTrig_Herr_RefuseTrigPart()
    var
        P: Page "LT MC Two List PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_PlainTrig_Herr')]
    procedure NoLookup_List_PlainTrig_Herr_RefusePageOnly()
    var
        P: Page "LT MC Two List PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_PlainTrig_Aerr')]
    procedure NoLookup_List_PlainTrig_Aerr_AllowAll()
    var
        P: Page "LT MC Two List PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_PlainTrig_Aerr')]
    procedure NoLookup_List_PlainTrig_Aerr_RefuseAll()
    var
        P: Page "LT MC Two List PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_PlainTrig_Aerr')]
    procedure NoLookup_List_PlainTrig_Aerr_RefuseTrigPart()
    var
        P: Page "LT MC Two List PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_List_PlainTrig_Aerr')]
    procedure NoLookup_List_PlainTrig_Aerr_RefusePageOnly()
    var
        P: Page "LT MC Two List PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigTrig_Herr')]
    procedure NoLookup_Worksheet_TrigTrig_Herr_AllowAll()
    var
        P: Page "LT MC Two Worksheet TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigTrig_Herr')]
    procedure NoLookup_Worksheet_TrigTrig_Herr_RefuseAll()
    var
        P: Page "LT MC Two Worksheet TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigTrig_Herr')]
    procedure NoLookup_Worksheet_TrigTrig_Herr_RefuseFirstPart()
    var
        P: Page "LT MC Two Worksheet TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigTrig_Herr')]
    procedure NoLookup_Worksheet_TrigTrig_Herr_RefuseSecondPart()
    var
        P: Page "LT MC Two Worksheet TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigTrig_Herr')]
    procedure NoLookup_Worksheet_TrigTrig_Herr_RefusePageOnly()
    var
        P: Page "LT MC Two Worksheet TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigTrig_Aerr')]
    procedure NoLookup_Worksheet_TrigTrig_Aerr_AllowAll()
    var
        P: Page "LT MC Two Worksheet TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigTrig_Aerr')]
    procedure NoLookup_Worksheet_TrigTrig_Aerr_RefuseAll()
    var
        P: Page "LT MC Two Worksheet TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigTrig_Aerr')]
    procedure NoLookup_Worksheet_TrigTrig_Aerr_RefuseFirstPart()
    var
        P: Page "LT MC Two Worksheet TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigTrig_Aerr')]
    procedure NoLookup_Worksheet_TrigTrig_Aerr_RefuseSecondPart()
    var
        P: Page "LT MC Two Worksheet TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigTrig_Aerr')]
    procedure NoLookup_Worksheet_TrigTrig_Aerr_RefusePageOnly()
    var
        P: Page "LT MC Two Worksheet TrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigPlain_Herr')]
    procedure NoLookup_Worksheet_TrigPlain_Herr_AllowAll()
    var
        P: Page "LT MC Two Worksheet TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigPlain_Herr')]
    procedure NoLookup_Worksheet_TrigPlain_Herr_RefuseAll()
    var
        P: Page "LT MC Two Worksheet TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigPlain_Herr')]
    procedure NoLookup_Worksheet_TrigPlain_Herr_RefuseTrigPart()
    var
        P: Page "LT MC Two Worksheet TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigPlain_Herr')]
    procedure NoLookup_Worksheet_TrigPlain_Herr_RefusePageOnly()
    var
        P: Page "LT MC Two Worksheet TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigPlain_Aerr')]
    procedure NoLookup_Worksheet_TrigPlain_Aerr_AllowAll()
    var
        P: Page "LT MC Two Worksheet TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigPlain_Aerr')]
    procedure NoLookup_Worksheet_TrigPlain_Aerr_RefuseAll()
    var
        P: Page "LT MC Two Worksheet TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigPlain_Aerr')]
    procedure NoLookup_Worksheet_TrigPlain_Aerr_RefuseTrigPart()
    var
        P: Page "LT MC Two Worksheet TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigPlain_Aerr')]
    procedure NoLookup_Worksheet_TrigPlain_Aerr_RefusePageOnly()
    var
        P: Page "LT MC Two Worksheet TrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_PlainTrig_Herr')]
    procedure NoLookup_Worksheet_PlainTrig_Herr_AllowAll()
    var
        P: Page "LT MC Two Worksheet PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_PlainTrig_Herr')]
    procedure NoLookup_Worksheet_PlainTrig_Herr_RefuseAll()
    var
        P: Page "LT MC Two Worksheet PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_PlainTrig_Herr')]
    procedure NoLookup_Worksheet_PlainTrig_Herr_RefuseTrigPart()
    var
        P: Page "LT MC Two Worksheet PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_PlainTrig_Herr')]
    procedure NoLookup_Worksheet_PlainTrig_Herr_RefusePageOnly()
    var
        P: Page "LT MC Two Worksheet PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_PlainTrig_Aerr')]
    procedure NoLookup_Worksheet_PlainTrig_Aerr_AllowAll()
    var
        P: Page "LT MC Two Worksheet PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_PlainTrig_Aerr')]
    procedure NoLookup_Worksheet_PlainTrig_Aerr_RefuseAll()
    var
        P: Page "LT MC Two Worksheet PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_PlainTrig_Aerr')]
    procedure NoLookup_Worksheet_PlainTrig_Aerr_RefuseTrigPart()
    var
        P: Page "LT MC Two Worksheet PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_PlainTrig_Aerr')]
    procedure NoLookup_Worksheet_PlainTrig_Aerr_RefusePageOnly()
    var
        P: Page "LT MC Two Worksheet PlainTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Two Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [ModalPageHandler]
    procedure H_Document_TrigTrig_Herr(var Modal: TestPage "LT MC Two Document TrigTrig")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Document_TrigTrig_Aerr(var Modal: TestPage "LT MC Two Document TrigTrig")
    begin
        Modal.RaiseErr.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Document_TrigPlain_Herr(var Modal: TestPage "LT MC Two Document TrigPlain")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Document_TrigPlain_Aerr(var Modal: TestPage "LT MC Two Document TrigPlain")
    begin
        Modal.RaiseErr.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Document_PlainTrig_Herr(var Modal: TestPage "LT MC Two Document PlainTrig")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Document_PlainTrig_Aerr(var Modal: TestPage "LT MC Two Document PlainTrig")
    begin
        Modal.RaiseErr.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Card_TrigTrig_Herr(var Modal: TestPage "LT MC Two Card TrigTrig")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Card_TrigTrig_Aerr(var Modal: TestPage "LT MC Two Card TrigTrig")
    begin
        Modal.RaiseErr.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Card_TrigPlain_Herr(var Modal: TestPage "LT MC Two Card TrigPlain")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Card_TrigPlain_Aerr(var Modal: TestPage "LT MC Two Card TrigPlain")
    begin
        Modal.RaiseErr.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Card_PlainTrig_Herr(var Modal: TestPage "LT MC Two Card PlainTrig")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Card_PlainTrig_Aerr(var Modal: TestPage "LT MC Two Card PlainTrig")
    begin
        Modal.RaiseErr.Invoke();
    end;

    [ModalPageHandler]
    procedure H_List_TrigTrig_Herr(var Modal: TestPage "LT MC Two List TrigTrig")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_List_TrigTrig_Aerr(var Modal: TestPage "LT MC Two List TrigTrig")
    begin
        Modal.RaiseErr.Invoke();
    end;

    [ModalPageHandler]
    procedure H_List_TrigPlain_Herr(var Modal: TestPage "LT MC Two List TrigPlain")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_List_TrigPlain_Aerr(var Modal: TestPage "LT MC Two List TrigPlain")
    begin
        Modal.RaiseErr.Invoke();
    end;

    [ModalPageHandler]
    procedure H_List_PlainTrig_Herr(var Modal: TestPage "LT MC Two List PlainTrig")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_List_PlainTrig_Aerr(var Modal: TestPage "LT MC Two List PlainTrig")
    begin
        Modal.RaiseErr.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Worksheet_TrigTrig_Herr(var Modal: TestPage "LT MC Two Worksheet TrigTrig")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Worksheet_TrigTrig_Aerr(var Modal: TestPage "LT MC Two Worksheet TrigTrig")
    begin
        Modal.RaiseErr.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Worksheet_TrigPlain_Herr(var Modal: TestPage "LT MC Two Worksheet TrigPlain")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Worksheet_TrigPlain_Aerr(var Modal: TestPage "LT MC Two Worksheet TrigPlain")
    begin
        Modal.RaiseErr.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Worksheet_PlainTrig_Herr(var Modal: TestPage "LT MC Two Worksheet PlainTrig")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Worksheet_PlainTrig_Aerr(var Modal: TestPage "LT MC Two Worksheet PlainTrig")
    begin
        Modal.RaiseErr.Invoke();
    end;

    var
        Assert: Codeunit Assert;
}
