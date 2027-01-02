// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 75065 and 75066 and log codeunit 75415 (CloseReadsCellFixtures.al), the pages of CloseReadsCellObjects.al
// local object: the tables and the log codeunit are in CloseReadsCellFixtures.al and only the CloseReadsCell tests use them.
// local object: the trigger declarations of the pages are what the tests check.
// Probe: lookup mode with several pages, and closes no test asks for.
// Facts asserted:
//   A test logs the page triggers in the order BC runs them: a letter for the trigger and the page, then the key of Rec.
//   The log taken after Close() or after the closing action holds what the close ran.
//   Cancel in lookup mode reads where OK does not: the parts first, then the host (HostB_, SheetHost_ and TwoParts_ tests).
//   On the Worksheet new line there is no row to read: SheetNew_Lookup_NextPastEnd_Cancel logs Q X and
//   SheetHost_Lookup_AllNext_Cancel logs g q x, with no part read.
//   A page in a local TestPage variable that goes out of scope runs its close (Next_OutOfScope); while the variable
//   lives, the log holds only the reads of OpenView and Next (Next_StillOpen).
// Observed on BC 28.5 with a standalone app of these cells.
// BC versions: 27 to 29 (CI matrix)

page 75751 "CRN L Part B"
{
    PageType = ListPart;
    SourceTable = "CRN Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CloseIt)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    var
        Log: Codeunit "CRN Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

page 75752 "CRN L Host B"
{
    PageType = Document;
    SourceTable = "CRN Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Part1; "CRN L Part B")
            {
                ApplicationArea = All;
                SubPageLink = "Host No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CloseIt)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    var
        Log: Codeunit "CRN Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('g' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c' + Rec."No.");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('q' + Rec."No.");
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('x' + Rec."No.");
    end;
}

page 75753 "CRN L Sheet Host"
{
    PageType = Worksheet;
    SourceTable = "CRN Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(Part1; "CRN ListPart G")
            {
                ApplicationArea = All;
                SubPageLink = "Host No." = field("No.");
            }
            part(Part2; "CRN ListPart 2")
            {
                ApplicationArea = All;
                SubPageLink = "Host No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CloseIt)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    var
        Log: Codeunit "CRN Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('g' + Rec."No.");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('q' + Rec."No.");
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('x' + Rec."No.");
    end;
}

page 75754 "CRN L List"
{
    PageType = List;
    SourceTable = "CRN Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CloseIt)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    var
        Log: Codeunit "CRN Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q' + Rec."No.");
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('X' + Rec."No.");
    end;
}

codeunit 75422 "CRN Lookup Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Record "CRN Row";
        Host: Record "CRN Host";
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "CRN Log";

    [Test]
    [HandlerFunctions('H_HostB_Lookup_OpenOnly_Cancel')]
    procedure HostB_Lookup_OpenOnly_Cancel()
    var
        Pg: Page "CRN L Host B";
    begin
        Seed(3);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('close', 'GA CA gH1 cH1 qH1 xH1');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_HostB_Lookup_PartNext_Cancel')]
    procedure HostB_Lookup_PartNext_Cancel()
    var
        Pg: Page "CRN L Host B";
    begin
        Seed(3);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('close', 'GB CB gH1 cH1 qH1 xH1');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_HostB_Lookup_PartNext_OK')]
    procedure HostB_Lookup_PartNext_OK()
    var
        Pg: Page "CRN L Host B";
    begin
        Seed(3);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('close', 'qH1 xH1');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_SheetHost_Lookup_OpenOnly_Cancel')]
    procedure SheetHost_Lookup_OpenOnly_Cancel()
    var
        Pg: Page "CRN L Sheet Host";
    begin
        Seed(3);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('close', 'GA HA gH1 qH1 xH1');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_SheetHost_Lookup_AllNext_Cancel')]
    procedure SheetHost_Lookup_AllNext_Cancel()
    var
        Pg: Page "CRN L Sheet Host";
    begin
        Seed(3);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('close', 'g q x');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_SheetHost_Lookup_AllNext_OK')]
    procedure SheetHost_Lookup_AllNext_OK()
    var
        Pg: Page "CRN L Sheet Host";
    begin
        Seed(3);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('close', 'q x');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_TwoParts_Lookup_OpenOnly_Cancel')]
    procedure TwoParts_Lookup_OpenOnly_Cancel()
    var
        Pg: Page "CRN Two Parts";
    begin
        Seed(3);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('close', 'GA HA qH1 xH1');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_TwoParts_Lookup_LinesNext_Cancel')]
    procedure TwoParts_Lookup_LinesNext_Cancel()
    var
        Pg: Page "CRN Two Parts";
    begin
        Seed(3);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('close', 'GB GB HA qH1 xH1');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_TwoParts_Lookup_BothNext_Cancel')]
    procedure TwoParts_Lookup_BothNext_Cancel()
    var
        Pg: Page "CRN Two Parts";
    begin
        Seed(3);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('close', 'GB GB HB HB qH1 xH1');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_SheetNew_Lookup_NextPastEnd_Cancel')]
    procedure SheetNew_Lookup_NextPastEnd_Cancel()
    var
        Pg: Page "CRN Sheet New";
    begin
        Seed(3);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('close', 'Q X');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_Sheet_Lookup_Last_Cancel')]
    procedure Sheet_Lookup_Last_Cancel()
    var
        Pg: Page "CRN Sheet G";
    begin
        Seed(3);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('close', 'GC GC QC XC');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_Dialog_Lookup_OpenOnly_Cancel')]
    procedure Dialog_Lookup_OpenOnly_Cancel()
    var
        Pg: Page "CRN Dialog G";
    begin
        Seed(3);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('close', 'GA QA XA');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_Dialog_Lookup_Next_Cancel')]
    procedure Dialog_Lookup_Next_Cancel()
    var
        Pg: Page "CRN Dialog G";
    begin
        Seed(3);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('close', 'GB GB QB XB');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_List_Lookup_Next_Close')]
    procedure List_Lookup_Next_Close()
    var
        Pg: Page "CRN L List";
    begin
        Seed(3);
        Pg.LookupMode(true);
        asserterror Pg.RunModal();
        Observer.Expect('close', 'GB QB XB');
        Observer.Expect('error', 'The RunModal procedure could not close the page 75754 as it has already been closed.');
        Observer.Expect('code', 'TestCodeUnit');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_List_Modal_Next_Close')]
    procedure List_Modal_Next_Close()
    var
        Pg: Page "CRN L List";
    begin
        Seed(3);
        asserterror Pg.RunModal();
        Observer.Expect('close', 'GB QB XB');
        Observer.Expect('error', 'The RunModal procedure could not close the page 75754 as it has already been closed.');
        Observer.Expect('code', 'TestCodeUnit');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_Left_Modal_OpenOnly')]
    procedure Left_Modal_OpenOnly()
    var
        Pg: Page "CRN L List";
    begin
        Seed(3);
        Pg.RunModal();
        Observer.Expect('close', 'QA XA');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_Left_Modal_AllNext')]
    procedure Left_Modal_AllNext()
    var
        Pg: Page "CRN L Sheet Host";
    begin
        Seed(3);
        Pg.RunModal();
        Observer.Expect('close', 'q x');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_Left_Lookup_AllNext')]
    procedure Left_Lookup_AllNext()
    var
        Pg: Page "CRN L Sheet Host";
    begin
        Seed(3);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('close', 'q x');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_Left_Run_Next')]
    procedure Left_Run_Next()
    begin
        Seed(3);
        Page.Run(Page::"CRN L List");
        Observer.Expect('close', 'GB QB XB');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_Code_Run_Next_CloseIt')]
    procedure Code_Run_Next_CloseIt()
    begin
        Seed(3);
        Page.Run(Page::"CRN L List");
        Observer.Expect('close', 'GB GB QB XB GB');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_Error_Modal_Next')]
    procedure Error_Modal_Next()
    var
        Pg: Page "CRN L List";
    begin
        Seed(3);
        asserterror Pg.RunModal();
        Observer.Expect('close', 'GB QB XB');
        Observer.Expect('error', 'handler');
        Observer.Expect('code', 'Dialog');
        Seen();
    end;

    [Test]
    procedure Code_Next_CloseIt()
    var
        P: TestPage "CRN L List";
    begin
        Seed(3);
        P.OpenView();
        P.Next();
        Log.Take();
        P.CloseIt.Invoke();
        Observer.Expect('close', 'GB GB QB XB GB');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure Next_OutOfScope()
    begin
        Seed(3);
        NextAndLeaveOpen();
        Observer.Expect('close', 'GB QB XB');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    local procedure NextAndLeaveOpen()
    var
        P: TestPage "CRN L List";
    begin
        P.OpenView();
        P.Next();
        Log.Take();
    end;

    [Test]
    procedure Next_StillOpen()
    var
        P: TestPage "CRN L List";
    begin
        Seed(3);
        P.OpenView();
        P.Next();
        Observer.Expect('close', 'GA GB GC GA');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [ModalPageHandler]
    procedure H_HostB_Lookup_OpenOnly_Cancel(var P: TestPage "CRN L Host B")
    begin
        Log.Take();
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure H_HostB_Lookup_PartNext_Cancel(var P: TestPage "CRN L Host B")
    begin
        P.Part1.Next();
        Log.Take();
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure H_HostB_Lookup_PartNext_OK(var P: TestPage "CRN L Host B")
    begin
        P.Part1.Next();
        Log.Take();
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_SheetHost_Lookup_OpenOnly_Cancel(var P: TestPage "CRN L Sheet Host")
    begin
        Log.Take();
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure H_SheetHost_Lookup_AllNext_Cancel(var P: TestPage "CRN L Sheet Host")
    begin
        P.Next();
        P.Part1.Next();
        P.Part2.Next();
        Log.Take();
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure H_SheetHost_Lookup_AllNext_OK(var P: TestPage "CRN L Sheet Host")
    begin
        P.Next();
        P.Part1.Next();
        P.Part2.Next();
        Log.Take();
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_SheetHost_Modal_AllNext_Cancel(var P: TestPage "CRN L Sheet Host")
    begin
        P.Next();
        P.Part1.Next();
        P.Part2.Next();
        Log.Take();
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure H_TwoParts_Lookup_OpenOnly_Cancel(var P: TestPage "CRN Two Parts")
    begin
        Log.Take();
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure H_TwoParts_Lookup_LinesNext_Cancel(var P: TestPage "CRN Two Parts")
    begin
        P.Lines.Next();
        Log.Take();
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure H_TwoParts_Lookup_BothNext_Cancel(var P: TestPage "CRN Two Parts")
    begin
        P.Lines.Next();
        P.More.Next();
        Log.Take();
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure H_SheetNew_Lookup_NextPastEnd_Cancel(var P: TestPage "CRN Sheet New")
    begin
        P.Next();
        P.Next();
        P.Next();
        Log.Take();
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure H_Sheet_Lookup_Last_Cancel(var P: TestPage "CRN Sheet G")
    begin
        P.Last();
        Log.Take();
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure H_Dialog_Lookup_OpenOnly_Cancel(var P: TestPage "CRN Dialog G")
    begin
        Log.Take();
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure H_Dialog_Lookup_Next_Cancel(var P: TestPage "CRN Dialog G")
    begin
        P.Next();
        Log.Take();
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure H_List_Lookup_Next_Close(var P: TestPage "CRN L List")
    begin
        P.Next();
        Log.Take();
        P.Close();
    end;

    [ModalPageHandler]
    procedure H_List_Modal_Next_Close(var P: TestPage "CRN L List")
    begin
        P.Next();
        Log.Take();
        P.Close();
    end;

    [ModalPageHandler]
    procedure H_Left_Modal_OpenOnly(var P: TestPage "CRN L List")
    begin
        Log.Take();
    end;

    [ModalPageHandler]
    procedure H_Left_Modal_AllNext(var P: TestPage "CRN L Sheet Host")
    begin
        P.Next();
        P.Part1.Next();
        P.Part2.Next();
        Log.Take();
    end;

    [ModalPageHandler]
    procedure H_Left_Lookup_AllNext(var P: TestPage "CRN L Sheet Host")
    begin
        P.Next();
        P.Part1.Next();
        P.Part2.Next();
        Log.Take();
    end;

    [PageHandler]
    procedure H_Left_Run_Next(var P: TestPage "CRN L List")
    begin
        P.Next();
        Log.Take();
    end;

    [PageHandler]
    procedure H_Code_Run_Next_CloseIt(var P: TestPage "CRN L List")
    begin
        P.Next();
        Log.Take();
        P.CloseIt.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Error_Modal_Next(var P: TestPage "CRN L List")
    begin
        P.Next();
        Log.Take();
        Error('handler');
    end;

    local procedure Seen()
    begin
        Observer.Observe('close', Log.Take());
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Verify();
    end;

    local procedure Seed(Rows: Integer)
    var
        i: Integer;
    begin
        Observer.Discard();
        ClearLastError();
        Row.DeleteAll();
        Host.DeleteAll();
        for i := 1 to Rows do begin
            Row.Init();
            Row."No." := CopyStr('ABC', i, 1);
            Row."Host No." := 'H1';
            Row.Insert();
        end;
        Host.Init();
        Host."No." := 'H1';
        Host.Insert();
        Commit();
        Log.Take();
    end;
}
