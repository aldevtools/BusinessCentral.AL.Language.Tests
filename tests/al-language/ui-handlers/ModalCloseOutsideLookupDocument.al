// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-onqueryclosepage-trigger
// Scope: in-scope
// Fixtures used: Assert; table "LT MC Close Row" (ModalCloseRow.al)
// Probe: written against BC 27.5, 28.5 and 29.0 (measured standalone; the three versions agree on every cell). Runner issue 6924, corpus pull request 2350 (Worksheet, Card and List cells with a part that declares OnQueryClosePage).
// Facts: a ModalPageHandler (or a page action it invokes) raises an error and leaves a modal Document open. The page runs from a Page variable and not in lookup mode (no LookupMode call, or LookupMode(false)). The platform then closes it:
//  - close allowed: the page gets Action::OK. A part gets Action::None, and only a part that declares OnQueryClosePage is asked (trace Part:None|Page:OK, or Page:OK). RunModal raises the handler error ("Handler failure", code Dialog) or the action error ("Page failure", code TestWrapped:Dialog).
//  - close refused: RunModal raises "The page cannot be closed at this time." with code FormCloseNotAllowed. A refusing part is asked alone (the page is not asked); a page that refuses is asked after its parts.
//  Part with or without OnQueryClosePage, page with or without a source table: same values.
// Refused close and asserterror: every cell here has RunModal in the asserterror statement itself. FormCloseNotAllowed holds only then. When
//   asserterror holds a procedure that calls RunModal, the refused close keeps the handler or action error (master:
//   WbModalHandlerCloseTests.al, cells Twin2352_*_ViaProc_*; ModalCloseErrorOrigin.al separates the call sites).

codeunit 55338 "LT MC Document Trace"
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

page 55339 "LT MC Document Part Trig"
{
    PageType = ListPart;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Document Trace";
    begin
        T.Add('Part', CloseAction);
        exit(T.IsCloseAllowed('Part'));
    end;
}

page 55340 "LT MC Document Part Plain"
{
    PageType = ListPart;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }
}

page 55341 "LT MC Document Src PartTrig"
{
    PageType = Document;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { group(G) { field(No; Rec."No.") { ApplicationArea = All; } } part(Lines0; "LT MC Document Part Trig") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Document Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 55342 "LT MC Document Src PartPlain"
{
    PageType = Document;
    SourceTable = "LT MC Close Row";
    layout { area(Content) { group(G) { field(No; Rec."No.") { ApplicationArea = All; } } part(Lines0; "LT MC Document Part Plain") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Document Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 55343 "LT MC Document NoSrc PartTrig"
{
    PageType = Document;
    layout { area(Content) { part(Lines0; "LT MC Document Part Trig") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Document Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

page 55344 "LT MC Document NoSrc PartPlain"
{
    PageType = Document;
    layout { area(Content) { part(Lines0; "LT MC Document Part Plain") { ApplicationArea = All; } } }
    actions { area(Processing) { action(RaiseErr) { ApplicationArea = All; trigger OnAction() begin Error('Page failure'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MC Document Trace";
    begin
        T.Add('Page', CloseAction);
        exit(T.IsCloseAllowed('Page'));
    end;
}

codeunit 55345 "LT MC Document Close"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('H_Src_PartTrig_Herr')]
    procedure NoLookup_Document_Src_PartTrig_Herr_Allowed()
    var
        P: Page "LT MC Document Src PartTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Document Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Part:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Src_PartTrig_Herr')]
    procedure NoLookup_Document_Src_PartTrig_Herr_Refused()
    var
        P: Page "LT MC Document Src PartTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Document Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Part:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Src_PartTrig_Aerr')]
    procedure NoLookup_Document_Src_PartTrig_Aerr_Allowed()
    var
        P: Page "LT MC Document Src PartTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Document Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Part:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Src_PartTrig_Aerr')]
    procedure NoLookup_Document_Src_PartTrig_Aerr_Refused()
    var
        P: Page "LT MC Document Src PartTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Document Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Part:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Src_PartPlain_Herr')]
    procedure NoLookup_Document_Src_PartPlain_Herr_Allowed()
    var
        P: Page "LT MC Document Src PartPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Document Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Src_PartPlain_Herr')]
    procedure NoLookup_Document_Src_PartPlain_Herr_Refused()
    var
        P: Page "LT MC Document Src PartPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Document Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Src_PartPlain_Aerr')]
    procedure NoLookup_Document_Src_PartPlain_Aerr_Allowed()
    var
        P: Page "LT MC Document Src PartPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Document Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Src_PartPlain_Aerr')]
    procedure NoLookup_Document_Src_PartPlain_Aerr_Refused()
    var
        P: Page "LT MC Document Src PartPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Document Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_NoSrc_PartTrig_Herr')]
    procedure NoLookup_Document_NoSrc_PartTrig_Herr_Allowed()
    var
        P: Page "LT MC Document NoSrc PartTrig";
        T: Codeunit "LT MC Document Trace";
    begin
        T.Reset(true, true, true);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Part:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_NoSrc_PartTrig_Herr')]
    procedure NoLookup_Document_NoSrc_PartTrig_Herr_Refused()
    var
        P: Page "LT MC Document NoSrc PartTrig";
        T: Codeunit "LT MC Document Trace";
    begin
        T.Reset(false, false, false);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Part:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_NoSrc_PartTrig_Aerr')]
    procedure NoLookup_Document_NoSrc_PartTrig_Aerr_Allowed()
    var
        P: Page "LT MC Document NoSrc PartTrig";
        T: Codeunit "LT MC Document Trace";
    begin
        T.Reset(true, true, true);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Part:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_NoSrc_PartTrig_Aerr')]
    procedure NoLookup_Document_NoSrc_PartTrig_Aerr_Refused()
    var
        P: Page "LT MC Document NoSrc PartTrig";
        T: Codeunit "LT MC Document Trace";
    begin
        T.Reset(false, false, false);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Part:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_NoSrc_PartPlain_Herr')]
    procedure NoLookup_Document_NoSrc_PartPlain_Herr_Allowed()
    var
        P: Page "LT MC Document NoSrc PartPlain";
        T: Codeunit "LT MC Document Trace";
    begin
        T.Reset(true, true, true);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_NoSrc_PartPlain_Herr')]
    procedure NoLookup_Document_NoSrc_PartPlain_Herr_Refused()
    var
        P: Page "LT MC Document NoSrc PartPlain";
        T: Codeunit "LT MC Document Trace";
    begin
        T.Reset(false, false, false);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_NoSrc_PartPlain_Aerr')]
    procedure NoLookup_Document_NoSrc_PartPlain_Aerr_Allowed()
    var
        P: Page "LT MC Document NoSrc PartPlain";
        T: Codeunit "LT MC Document Trace";
    begin
        T.Reset(true, true, true);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_NoSrc_PartPlain_Aerr')]
    procedure NoLookup_Document_NoSrc_PartPlain_Aerr_Refused()
    var
        P: Page "LT MC Document NoSrc PartPlain";
        T: Codeunit "LT MC Document Trace";
    begin
        T.Reset(false, false, false);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Src_PartTrig_Herr')]
    procedure LookupFalse_Document_Src_PartTrig_Herr_Allowed()
    var
        P: Page "LT MC Document Src PartTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Document Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        P.LookupMode(false);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Part:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Src_PartTrig_Herr')]
    procedure LookupFalse_Document_Src_PartTrig_Herr_Refused()
    var
        P: Page "LT MC Document Src PartTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Document Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        P.LookupMode(false);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Part:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Src_PartTrig_Aerr')]
    procedure LookupFalse_Document_Src_PartTrig_Aerr_Allowed()
    var
        P: Page "LT MC Document Src PartTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Document Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        P.LookupMode(false);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Part:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Src_PartTrig_Aerr')]
    procedure LookupFalse_Document_Src_PartTrig_Aerr_Refused()
    var
        P: Page "LT MC Document Src PartTrig";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Document Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        P.LookupMode(false);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Part:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Src_PartPlain_Herr')]
    procedure LookupFalse_Document_Src_PartPlain_Herr_Allowed()
    var
        P: Page "LT MC Document Src PartPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Document Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        P.LookupMode(false);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Src_PartPlain_Herr')]
    procedure LookupFalse_Document_Src_PartPlain_Herr_Refused()
    var
        P: Page "LT MC Document Src PartPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Document Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        P.LookupMode(false);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Src_PartPlain_Aerr')]
    procedure LookupFalse_Document_Src_PartPlain_Aerr_Allowed()
    var
        P: Page "LT MC Document Src PartPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Document Trace";
    begin
        Row.DeleteAll();
        T.Reset(true, true, true);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        P.LookupMode(false);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_Src_PartPlain_Aerr')]
    procedure LookupFalse_Document_Src_PartPlain_Aerr_Refused()
    var
        P: Page "LT MC Document Src PartPlain";
        Row: Record "LT MC Close Row";
        T: Codeunit "LT MC Document Trace";
    begin
        Row.DeleteAll();
        T.Reset(false, false, false);
        Row."No." := 'R1';
        Row.Insert();
        P.SetRecord(Row);
        P.LookupMode(false);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_NoSrc_PartTrig_Herr')]
    procedure LookupFalse_Document_NoSrc_PartTrig_Herr_Allowed()
    var
        P: Page "LT MC Document NoSrc PartTrig";
        T: Codeunit "LT MC Document Trace";
    begin
        T.Reset(true, true, true);
        P.LookupMode(false);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Part:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_NoSrc_PartTrig_Herr')]
    procedure LookupFalse_Document_NoSrc_PartTrig_Herr_Refused()
    var
        P: Page "LT MC Document NoSrc PartTrig";
        T: Codeunit "LT MC Document Trace";
    begin
        T.Reset(false, false, false);
        P.LookupMode(false);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Part:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_NoSrc_PartTrig_Aerr')]
    procedure LookupFalse_Document_NoSrc_PartTrig_Aerr_Allowed()
    var
        P: Page "LT MC Document NoSrc PartTrig";
        T: Codeunit "LT MC Document Trace";
    begin
        T.Reset(true, true, true);
        P.LookupMode(false);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Part:None|Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_NoSrc_PartTrig_Aerr')]
    procedure LookupFalse_Document_NoSrc_PartTrig_Aerr_Refused()
    var
        P: Page "LT MC Document NoSrc PartTrig";
        T: Codeunit "LT MC Document Trace";
    begin
        T.Reset(false, false, false);
        P.LookupMode(false);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Part:None', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_NoSrc_PartPlain_Herr')]
    procedure LookupFalse_Document_NoSrc_PartPlain_Herr_Allowed()
    var
        P: Page "LT MC Document NoSrc PartPlain";
        T: Codeunit "LT MC Document Trace";
    begin
        T.Reset(true, true, true);
        P.LookupMode(false);
        asserterror P.RunModal();
        Assert.AreEqual('Handler failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_NoSrc_PartPlain_Herr')]
    procedure LookupFalse_Document_NoSrc_PartPlain_Herr_Refused()
    var
        P: Page "LT MC Document NoSrc PartPlain";
        T: Codeunit "LT MC Document Trace";
    begin
        T.Reset(false, false, false);
        P.LookupMode(false);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_NoSrc_PartPlain_Aerr')]
    procedure LookupFalse_Document_NoSrc_PartPlain_Aerr_Allowed()
    var
        P: Page "LT MC Document NoSrc PartPlain";
        T: Codeunit "LT MC Document Trace";
    begin
        T.Reset(true, true, true);
        P.LookupMode(false);
        asserterror P.RunModal();
        Assert.AreEqual('Page failure', GetLastErrorText(), 'Error text');
        Assert.AreEqual('TestWrapped:Dialog', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Page:OK', T.GetTrace(), 'Close trace');
    end;

    [Test]
    [HandlerFunctions('H_NoSrc_PartPlain_Aerr')]
    procedure LookupFalse_Document_NoSrc_PartPlain_Aerr_Refused()
    var
        P: Page "LT MC Document NoSrc PartPlain";
        T: Codeunit "LT MC Document Trace";
    begin
        T.Reset(false, false, false);
        P.LookupMode(false);
        asserterror P.RunModal();
        Assert.AreEqual('The page cannot be closed at this time.', GetLastErrorText(), 'Error text');
        Assert.AreEqual('FormCloseNotAllowed', GetLastErrorCode(), 'Error code');
        Assert.AreEqual('Page:OK', T.GetTrace(), 'Close trace');
    end;

    [ModalPageHandler]
    procedure H_Src_PartTrig_Herr(var Modal: TestPage "LT MC Document Src PartTrig")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Src_PartTrig_Aerr(var Modal: TestPage "LT MC Document Src PartTrig")
    begin
        Modal.RaiseErr.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Src_PartPlain_Herr(var Modal: TestPage "LT MC Document Src PartPlain")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_Src_PartPlain_Aerr(var Modal: TestPage "LT MC Document Src PartPlain")
    begin
        Modal.RaiseErr.Invoke();
    end;

    [ModalPageHandler]
    procedure H_NoSrc_PartTrig_Herr(var Modal: TestPage "LT MC Document NoSrc PartTrig")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_NoSrc_PartTrig_Aerr(var Modal: TestPage "LT MC Document NoSrc PartTrig")
    begin
        Modal.RaiseErr.Invoke();
    end;

    [ModalPageHandler]
    procedure H_NoSrc_PartPlain_Herr(var Modal: TestPage "LT MC Document NoSrc PartPlain")
    begin
        Error('Handler failure');
    end;

    [ModalPageHandler]
    procedure H_NoSrc_PartPlain_Aerr(var Modal: TestPage "LT MC Document NoSrc PartPlain")
    begin
        Modal.RaiseErr.Invoke();
    end;

    var
        Assert: Codeunit Assert;
}
