// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-onqueryclosepage-trigger
// Scope: in-scope
// Fixtures used: Assert; table "LT MC Close Row" (ModalCloseRow.al)
// Probe: written against BC 27.5, 28.5 and 29.0. Runner issue 6924, corpus pull request 2350.
// Facts: as ModalCloseTwoParts.al, with THREE ListParts. TrigTrigTrig: all three declare OnQueryClosePage (layout order A, B, C); PlainTrigPlain: only the middle one (B) declares it. The cell name says what refuses. The asserted trace lists the parts and the page in the order BC asked them.
// Refused close and asserterror: every cell here has RunModal in the asserterror statement itself. FormCloseNotAllowed holds only then. When
//   asserterror holds a procedure that calls RunModal, the refused close keeps the handler or action error (master:
//   WbModalHandlerCloseTests.al, cells Twin2352_*_ViaProc_*; ModalCloseErrorOrigin.al separates the call sites).

codeunit 55387 "LT MC Three Trace"
{
    SingleInstance = true;

    procedure Reset(PageOk: Boolean; PartAOk: Boolean; PartBOk: Boolean; PartCOk: Boolean)
    begin
        Trace := '';
        AllowPage := PageOk;
        AllowPartA := PartAOk;
        AllowPartB := PartBOk;
        AllowPartC := PartCOk;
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
            'PartB':
                exit(AllowPartB);
            else
                exit(AllowPartC);
        end;
    end;

    var
        Trace: Text;
        AllowPage: Boolean;
        AllowPartA: Boolean;
        AllowPartB: Boolean;
        AllowPartC: Boolean;
}

page 55388 "LT MC Three PartA"
{
    PageType = ListPart;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Three Trace";
    begin
        T.Add('PartA', CloseAction);
        exit(T.IsCloseAllowed('PartA'));
    end;
}

page 55389 "LT MC Three PartB"
{
    PageType = ListPart;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Three Trace";
    begin
        T.Add('PartB', CloseAction);
        exit(T.IsCloseAllowed('PartB'));
    end;
}

page 55390 "LT MC Three PartC"
{
    PageType = ListPart;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Three Trace";
    begin
        T.Add('PartC', CloseAction);
        exit(T.IsCloseAllowed('PartC'));
    end;
}

page 55391 "LT MC Three PartPlain"
{
    PageType = ListPart;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }
}

page 55392 "LT MC Three Doc TrigTrigTrig"
{
    PageType = Document;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { group(G) { field(No; Rec."No.") { ApplicationArea = All; } } part(Lines0; "LT MC Three PartA") { ApplicationArea = All; } part(Lines1; "LT MC Three PartB") { ApplicationArea = All; } part(Lines2; "LT MC Three PartC") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Three Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 55393 "LT MC Three Doc PlainTrigPlain"
{
    PageType = Document;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { group(G) { field(No; Rec."No.") { ApplicationArea = All; } } part(Lines0; "LT MC Three PartPlain") { ApplicationArea = All; } part(Lines1; "LT MC Three PartB") { ApplicationArea = All; } part(Lines2; "LT MC Three PartPlain") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Three Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 55394 "LT MC Three Wor TrigTrigTrig"
{
    PageType = Worksheet;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { part(Lines0; "LT MC Three PartA") { ApplicationArea = All; } part(Lines1; "LT MC Three PartB") { ApplicationArea = All; } part(Lines2; "LT MC Three PartC") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Three Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 55395 "LT MC Three Wor PlainTrigPlain"
{
    PageType = Worksheet;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { part(Lines0; "LT MC Three PartPlain") { ApplicationArea = All; } part(Lines1; "LT MC Three PartB") { ApplicationArea = All; } part(Lines2; "LT MC Three PartPlain") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Three Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

codeunit 55396 "LT MC Three Parts Close"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('H_Document_TrigTrigTrig_Herr')]
    procedure NoLookup_Document_TrigTrigTrig_Herr_AllowAll()
    var
        P: Page "LT MC Three Doc TrigTrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartC:None|PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigTrigTrig_Herr')]
    procedure NoLookup_Document_TrigTrigTrig_Herr_RefuseFirstPart()
    var
        P: Page "LT MC Three Doc TrigTrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartC:None|PartB:None|PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigTrigTrig_Herr')]
    procedure NoLookup_Document_TrigTrigTrig_Herr_RefuseMiddlePart()
    var
        P: Page "LT MC Three Doc TrigTrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartC:None|PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigTrigTrig_Herr')]
    procedure NoLookup_Document_TrigTrigTrig_Herr_RefuseLastPart()
    var
        P: Page "LT MC Three Doc TrigTrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartC:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigTrigTrig_Herr')]
    procedure NoLookup_Document_TrigTrigTrig_Herr_RefusePageOnly()
    var
        P: Page "LT MC Three Doc TrigTrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartC:None|PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigTrigTrig_Aerr')]
    procedure NoLookup_Document_TrigTrigTrig_Aerr_AllowAll()
    var
        P: Page "LT MC Three Doc TrigTrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartC:None|PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigTrigTrig_Aerr')]
    procedure NoLookup_Document_TrigTrigTrig_Aerr_RefuseFirstPart()
    var
        P: Page "LT MC Three Doc TrigTrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartC:None|PartB:None|PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigTrigTrig_Aerr')]
    procedure NoLookup_Document_TrigTrigTrig_Aerr_RefuseMiddlePart()
    var
        P: Page "LT MC Three Doc TrigTrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartC:None|PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigTrigTrig_Aerr')]
    procedure NoLookup_Document_TrigTrigTrig_Aerr_RefuseLastPart()
    var
        P: Page "LT MC Three Doc TrigTrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartC:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_TrigTrigTrig_Aerr')]
    procedure NoLookup_Document_TrigTrigTrig_Aerr_RefusePageOnly()
    var
        P: Page "LT MC Three Doc TrigTrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartC:None|PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_PlainTrigPlain_Herr')]
    procedure NoLookup_Document_PlainTrigPlain_Herr_AllowAll()
    var
        P: Page "LT MC Three Doc PlainTrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_PlainTrigPlain_Herr')]
    procedure NoLookup_Document_PlainTrigPlain_Herr_RefuseMiddlePart()
    var
        P: Page "LT MC Three Doc PlainTrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_PlainTrigPlain_Herr')]
    procedure NoLookup_Document_PlainTrigPlain_Herr_RefusePageOnly()
    var
        P: Page "LT MC Three Doc PlainTrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_PlainTrigPlain_Aerr')]
    procedure NoLookup_Document_PlainTrigPlain_Aerr_AllowAll()
    var
        P: Page "LT MC Three Doc PlainTrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_PlainTrigPlain_Aerr')]
    procedure NoLookup_Document_PlainTrigPlain_Aerr_RefuseMiddlePart()
    var
        P: Page "LT MC Three Doc PlainTrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Document_PlainTrigPlain_Aerr')]
    procedure NoLookup_Document_PlainTrigPlain_Aerr_RefusePageOnly()
    var
        P: Page "LT MC Three Doc PlainTrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigTrigTrig_Herr')]
    procedure NoLookup_Worksheet_TrigTrigTrig_Herr_AllowAll()
    var
        P: Page "LT MC Three Wor TrigTrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartC:None|PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigTrigTrig_Herr')]
    procedure NoLookup_Worksheet_TrigTrigTrig_Herr_RefuseFirstPart()
    var
        P: Page "LT MC Three Wor TrigTrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartC:None|PartB:None|PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigTrigTrig_Herr')]
    procedure NoLookup_Worksheet_TrigTrigTrig_Herr_RefuseMiddlePart()
    var
        P: Page "LT MC Three Wor TrigTrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartC:None|PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigTrigTrig_Herr')]
    procedure NoLookup_Worksheet_TrigTrigTrig_Herr_RefuseLastPart()
    var
        P: Page "LT MC Three Wor TrigTrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartC:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigTrigTrig_Herr')]
    procedure NoLookup_Worksheet_TrigTrigTrig_Herr_RefusePageOnly()
    var
        P: Page "LT MC Three Wor TrigTrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartC:None|PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigTrigTrig_Aerr')]
    procedure NoLookup_Worksheet_TrigTrigTrig_Aerr_AllowAll()
    var
        P: Page "LT MC Three Wor TrigTrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartC:None|PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigTrigTrig_Aerr')]
    procedure NoLookup_Worksheet_TrigTrigTrig_Aerr_RefuseFirstPart()
    var
        P: Page "LT MC Three Wor TrigTrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, false, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartC:None|PartB:None|PartA:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigTrigTrig_Aerr')]
    procedure NoLookup_Worksheet_TrigTrigTrig_Aerr_RefuseMiddlePart()
    var
        P: Page "LT MC Three Wor TrigTrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartC:None|PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigTrigTrig_Aerr')]
    procedure NoLookup_Worksheet_TrigTrigTrig_Aerr_RefuseLastPart()
    var
        P: Page "LT MC Three Wor TrigTrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartC:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_TrigTrigTrig_Aerr')]
    procedure NoLookup_Worksheet_TrigTrigTrig_Aerr_RefusePageOnly()
    var
        P: Page "LT MC Three Wor TrigTrigTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartC:None|PartB:None|PartA:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_PlainTrigPlain_Herr')]
    procedure NoLookup_Worksheet_PlainTrigPlain_Herr_AllowAll()
    var
        P: Page "LT MC Three Wor PlainTrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_PlainTrigPlain_Herr')]
    procedure NoLookup_Worksheet_PlainTrigPlain_Herr_RefuseMiddlePart()
    var
        P: Page "LT MC Three Wor PlainTrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_PlainTrigPlain_Herr')]
    procedure NoLookup_Worksheet_PlainTrigPlain_Herr_RefusePageOnly()
    var
        P: Page "LT MC Three Wor PlainTrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_PlainTrigPlain_Aerr')]
    procedure NoLookup_Worksheet_PlainTrigPlain_Aerr_AllowAll()
    var
        P: Page "LT MC Three Wor PlainTrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_PlainTrigPlain_Aerr')]
    procedure NoLookup_Worksheet_PlainTrigPlain_Aerr_RefuseMiddlePart()
    var
        P: Page "LT MC Three Wor PlainTrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, false, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Worksheet_PlainTrigPlain_Aerr')]
    procedure NoLookup_Worksheet_PlainTrigPlain_Aerr_RefusePageOnly()
    var
        P: Page "LT MC Three Wor PlainTrigPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Three Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('PartB:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [ModalPageHandler]
    procedure H_Document_TrigTrigTrig_Herr(var Modal: TestPage "LT MC Three Doc TrigTrigTrig")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Document_TrigTrigTrig_Aerr(var Modal: TestPage "LT MC Three Doc TrigTrigTrig")
    begin
        Modal.RaiseErr.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Document_PlainTrigPlain_Herr(var Modal: TestPage "LT MC Three Doc PlainTrigPlain")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Document_PlainTrigPlain_Aerr(var Modal: TestPage "LT MC Three Doc PlainTrigPlain")
    begin
        Modal.RaiseErr.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Worksheet_TrigTrigTrig_Herr(var Modal: TestPage "LT MC Three Wor TrigTrigTrig")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Worksheet_TrigTrigTrig_Aerr(var Modal: TestPage "LT MC Three Wor TrigTrigTrig")
    begin
        Modal.RaiseErr.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Worksheet_PlainTrigPlain_Herr(var Modal: TestPage "LT MC Three Wor PlainTrigPlain")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Worksheet_PlainTrigPlain_Aerr(var Modal: TestPage "LT MC Three Wor PlainTrigPlain")
    begin
        Modal.RaiseErr.Invoke();
    end;

    var
        Assert: Codeunit Assert;
}
