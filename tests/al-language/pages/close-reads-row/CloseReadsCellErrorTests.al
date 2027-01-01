// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 75065 and 75066 and log codeunit 75415 (CloseReadsCellFixtures.al), the pages of CloseReadsCellObjects.al
// local object: the tables and the log codeunit are in CloseReadsCellFixtures.al and only the CloseReadsCell tests use them.
// local object: the trigger declarations of the pages are what the tests check.
// Probe: OnAfterGetRecord raises an error in the read at the close.
// Facts asserted:
//   A test logs the page triggers in the order BC runs them: a letter for the trigger and the page, then the key of Rec.
//   The log taken after Close() or after the closing action holds what the close ran.
//   The error comes out as an error of the close; no close trigger runs.
// Observed on BC 28.5 with a standalone app of these cells.
// BC versions: 27 to 29 (CI matrix)

codeunit 75419 "CRN Fail"
{
    SingleInstance = true;

    var
        Row: Record "CRN Row";
        On: Boolean;
        OfField: Boolean;

    procedure Set(NewOn: Boolean)
    begin
        On := NewOn;
        OfField := false;
    end;

    procedure SetField()
    begin
        On := true;
        OfField := true;
    end;

    procedure Hit()
    begin
        if On then
            if OfField then
                Row.TestField(Name)
            else
                Error('CRN read fails');
    end;
}

page 75748 "CRN Fail List"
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

    var
        Log: Codeunit "CRN Log";
        Fail: Codeunit "CRN Fail";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
        Fail.Hit();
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

page 75749 "CRN Fail Part"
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

    var
        Log: Codeunit "CRN Log";
        Fail: Codeunit "CRN Fail";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
        Fail.Hit();
    end;
}

page 75750 "CRN Fail Host"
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
            part(Lines; "CRN Fail Part")
            {
                ApplicationArea = All;
                SubPageLink = "Host No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "CRN Log";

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

codeunit 75420 "CRN Error Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Record "CRN Row";
        Host: Record "CRN Host";
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "CRN Log";
        Fail: Codeunit "CRN Fail";

    [Test]
    procedure Err_List_Next_Close()
    var
        P: TestPage "CRN Fail List";
    begin
        Seed(3);
        P.OpenView();
        P.Next();
        Log.Take();
        Fail.Set(true);
        asserterror P.Close();
        Observer.Expect('close', 'GB');
        Observer.Expect('error', 'One or more errors occurred while closing the page.\\CRN read fails');
        Observer.Expect('code', 'TestWrapped');
        Seen();
    end;

    [Test]
    procedure Err_Part_Next_Close()
    var
        P: TestPage "CRN Fail Host";
    begin
        Seed(3);
        P.OpenView();
        P.Lines.Next();
        Log.Take();
        Fail.Set(true);
        asserterror P.Close();
        Observer.Expect('close', 'GB');
        Observer.Expect('error', 'One or more errors occurred while closing the page.\\CRN read fails');
        Observer.Expect('code', 'TestWrapped');
        Seen();
    end;

    [Test]
    [HandlerFunctions('ListOk')]
    procedure Err_List_Modal_Next_OK()
    begin
        Seed(3);
        asserterror Page.RunModal(Page::"CRN Fail List");
        Observer.Expect('close', 'GB');
        Observer.Expect('error', 'One or more errors occurred while closing the page.\\CRN read fails');
        Observer.Expect('code', 'TestWrapped');
        Seen();
    end;

    [Test]
    [HandlerFunctions('ListOkCaught')]
    procedure Err_List_Modal_Next_OK_CaughtInHandler()
    begin
        Seed(3);
        Page.RunModal(Page::"CRN Fail List");
        Observer.Expect('close', 'GB after');
        Observer.Expect('error', 'One or more errors occurred while closing the page.\\CRN read fails');
        Observer.Expect('code', 'TestWrapped');
        Seen();
    end;

    [Test]
    [HandlerFunctions('HostOk')]
    procedure Err_Part_Modal_Next_OK()
    begin
        Seed(3);
        asserterror Page.RunModal(Page::"CRN Fail Host");
        Observer.Expect('close', 'GB');
        Observer.Expect('error', 'One or more errors occurred while closing the page.\\CRN read fails');
        Observer.Expect('code', 'TestWrapped');
        Seen();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure Err_List_Lookup_OpenOnly_Cancel()
    var
        Pg: Page "CRN Fail List";
    begin
        Seed(3);
        Pg.LookupMode(true);
        asserterror Pg.RunModal();
        Observer.Expect('close', 'GA');
        Observer.Expect('error', 'CRN read fails');
        Observer.Expect('code', 'ClientPageAbort:FormAbort');
        Seen();
    end;

    [Test]
    procedure One_List_Edit_Last_Close()
    var
        P: TestPage "CRN List G";
    begin
        Seed(1);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('open', 'GA');
        Observer.Expect('last', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('close', 'GA QA XA');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure Empty_List_Edit_NewRowSaved_Close()
    var
        P: TestPage "CRN List G";
    begin
        Seed(0);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        P.New();
        P."No.".SetValue('N');
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('previous', Format(P.Previous()));
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('next', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('at', 'N');
        Observer.Expect('calls', '');
        Observer.Expect('close', 'GN QN XN');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure Empty_SheetNew_View_Close()
    var
        P: TestPage "CRN Sheet New";
    begin
        Seed(0);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        P.Close();
        Observer.Expect('open', 'W W');
        Observer.Expect('close', 'Q X');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure SheetNew_View_Last_Close()
    var
        P: TestPage "CRN Sheet New";
    begin
        Seed(3);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('last', 'Yes');
        Observer.Expect('calls', 'W');
        Observer.Expect('close', 'GC QC XC');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_Err_Modal_Next_Cancel')]
    procedure Err_Modal_Next_Cancel()
    var
        Pg: Page "CRN Fail List";
    begin
        Seed(3);
        asserterror Pg.RunModal();
        Observer.Expect('close', 'GB');
        Observer.Expect('error', 'One or more errors occurred while closing the page.\\CRN read fails');
        Observer.Expect('code', 'TestWrapped');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_Err_Lookup_Next_Cancel')]
    procedure Err_Lookup_Next_Cancel()
    var
        Pg: Page "CRN Fail List";
    begin
        Seed(3);
        Pg.LookupMode(true);
        asserterror Pg.RunModal();
        Observer.Expect('close', 'GB');
        Observer.Expect('error', 'CRN read fails');
        Observer.Expect('code', 'ClientPageAbort:FormAbort');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_Err_Lookup_Next_OK')]
    procedure Err_Lookup_Next_OK()
    var
        Pg: Page "CRN Fail List";
    begin
        Seed(3);
        Pg.LookupMode(true);
        asserterror Pg.RunModal();
        Observer.Expect('close', 'GB');
        Observer.Expect('error', 'One or more errors occurred while closing the page.\\CRN read fails');
        Observer.Expect('code', 'TestWrapped');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_Err_Lookup_OpenOnly_Close')]
    procedure Err_Lookup_OpenOnly_Close()
    var
        Pg: Page "CRN Fail List";
    begin
        Seed(3);
        Pg.LookupMode(true);
        asserterror Pg.RunModal();
        Observer.Expect('close', 'QA XA');
        Observer.Expect('error', 'The RunModal procedure could not close the page 75748 as it has already been closed.');
        Observer.Expect('code', 'TestCodeUnit');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_Err_TestField_Modal_Next_OK')]
    procedure Err_TestField_Modal_Next_OK()
    var
        Pg: Page "CRN Fail List";
    begin
        Seed(3);
        asserterror Pg.RunModal();
        Observer.Expect('close', 'GB');
        Observer.Expect('error', 'One or more errors occurred while closing the page.\\Name must have a value in CRN Row: No.=. It cannot be zero or empty.');
        Observer.Expect('code', 'TestWrapped');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_Lookup_Host_OpenOnly_Cancel')]
    procedure Lookup_Host_OpenOnly_Cancel()
    var
        Pg: Page "CRN Fail Host";
    begin
        Seed(3);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('close', 'GA qH1 xH1');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_Lookup_Host_PartNext_Cancel')]
    procedure Lookup_Host_PartNext_Cancel()
    var
        Pg: Page "CRN Fail Host";
    begin
        Seed(3);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('close', 'GB GB qH1 xH1');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_Lookup_Host_PartNext_OK')]
    procedure Lookup_Host_PartNext_OK()
    var
        Pg: Page "CRN Fail Host";
    begin
        Seed(3);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('close', 'GB qH1 xH1');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_Modal_Next_HandlerReturns')]
    procedure Modal_Next_HandlerReturns()
    var
        Pg: Page "CRN Fail List";
    begin
        Seed(3);
        Pg.RunModal();
        Observer.Expect('close', 'GB QB XB');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    [HandlerFunctions('H_Lookup_Next_HandlerReturns')]
    procedure Lookup_Next_HandlerReturns()
    var
        Pg: Page "CRN Fail List";
    begin
        Seed(3);
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Expect('close', 'GB QB XB');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure Err_TestField_Next_Close()
    var
        P: TestPage "CRN Fail List";
    begin
        Seed(3);
        P.OpenView();
        P.Next();
        Log.Take();
        Fail.SetField();
        asserterror P.Close();
        Observer.Expect('close', 'GB');
        Observer.Expect('error', 'One or more errors occurred while closing the page.\\Name must have a value in CRN Row: No.=. It cannot be zero or empty.');
        Observer.Expect('code', 'TestWrapped');
        Seen();
    end;

    [ModalPageHandler]
    procedure ListOk(var P: TestPage "CRN Fail List")
    begin
        P.Next();
        Log.Take();
        Fail.Set(true);
        P.OK().Invoke();
        Log.Add('after');
    end;

    [ModalPageHandler]
    procedure ListOkCaught(var P: TestPage "CRN Fail List")
    begin
        P.Next();
        Log.Take();
        Fail.Set(true);
        asserterror P.OK().Invoke();
        Log.Add('after');
    end;

    [ModalPageHandler]
    procedure ListCancel(var P: TestPage "CRN Fail List")
    begin
        Log.Take();
        Fail.Set(true);
        P.Cancel().Invoke();
        Log.Add('after');
    end;

    [ModalPageHandler]
    procedure HostOk(var P: TestPage "CRN Fail Host")
    begin
        P.Lines.Next();
        Log.Take();
        Fail.Set(true);
        P.OK().Invoke();
        Log.Add('after');
    end;

    [ModalPageHandler]
    procedure H_Err_Modal_Next_Cancel(var P: TestPage "CRN Fail List")
    begin
        P.Next();
        Log.Take();
        Fail.Set(true);
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure H_Err_Lookup_Next_Cancel(var P: TestPage "CRN Fail List")
    begin
        P.Next();
        Log.Take();
        Fail.Set(true);
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure H_Err_Lookup_Next_OK(var P: TestPage "CRN Fail List")
    begin
        P.Next();
        Log.Take();
        Fail.Set(true);
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_Err_Lookup_OpenOnly_Close(var P: TestPage "CRN Fail List")
    begin
        Log.Take();
        Fail.Set(true);
        P.Close();
    end;

    [ModalPageHandler]
    procedure H_Err_TestField_Modal_Next_OK(var P: TestPage "CRN Fail List")
    begin
        P.Next();
        Log.Take();
        Fail.SetField();
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_Lookup_OpenOnly_Close(var P: TestPage "CRN Fail List")
    begin
        Log.Take();
        P.Close();
    end;

    [ModalPageHandler]
    procedure H_Lookup_Next_Close(var P: TestPage "CRN Fail List")
    begin
        P.Next();
        Log.Take();
        P.Close();
    end;

    [ModalPageHandler]
    procedure H_Modal_Next_Close(var P: TestPage "CRN Fail List")
    begin
        P.Next();
        Log.Take();
        P.Close();
    end;

    [ModalPageHandler]
    procedure H_Lookup_Host_OpenOnly_Cancel(var P: TestPage "CRN Fail Host")
    begin
        Log.Take();
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure H_Lookup_Host_PartNext_Cancel(var P: TestPage "CRN Fail Host")
    begin
        P.Lines.Next();
        Log.Take();
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure H_Lookup_Host_PartNext_OK(var P: TestPage "CRN Fail Host")
    begin
        P.Lines.Next();
        Log.Take();
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure H_Modal_Next_HandlerReturns(var P: TestPage "CRN Fail List")
    begin
        P.Next();
        Log.Take();
    end;

    [ModalPageHandler]
    procedure H_Lookup_Next_HandlerReturns(var P: TestPage "CRN Fail List")
    begin
        P.Next();
        Log.Take();
    end;

    local procedure Seen()
    begin
        Fail.Set(false);
        Observer.Observe('close', Log.Take());
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Verify();
    end;

    local procedure Seed(Rows: Integer)
    var
        i: Integer;
    begin
        Fail.Set(false);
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
