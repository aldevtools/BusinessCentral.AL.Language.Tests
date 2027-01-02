// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 75065 and 75066 and log codeunit 75415 (CloseReadsCellFixtures.al), the pages of CloseReadsCellObjects.al
// local object: the tables and the log codeunit are in CloseReadsCellFixtures.al and only the CloseReadsCell tests use them.
// local object: the trigger declarations of the pages are what the tests check.
// Probe: an action of the page moves Rec, then close.
// Facts asserted:
//   A test logs the page triggers in the order BC runs them: a letter for the trigger and the page, then the key of Rec.
//   The log taken after Close() or after the closing action holds what the close ran.
//   The close reads by the same rule after an action moved Rec.
// Observed on BC 28.5 with a standalone app of these cells.
// BC versions: 27 to 29 (CI matrix)

page 75743 "CRN Act List G"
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
            action(Nop)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                end;
            }
            action(GoC)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.Get('C');
                end;
            }
            action(Walk)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    if Rec.FindSet() then
                        repeat
                        until Rec.Next() = 0;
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

page 75744 "CRN Act List B"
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
            action(Nop)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                end;
            }
            action(GoC)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.Get('C');
                end;
            }
            action(Walk)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    if Rec.FindSet() then
                        repeat
                        until Rec.Next() = 0;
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

page 75745 "CRN Act Sheet G"
{
    PageType = Worksheet;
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
            action(Nop)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                end;
            }
            action(GoC)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.Get('C');
                end;
            }
            action(Walk)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    if Rec.FindSet() then
                        repeat
                        until Rec.Next() = 0;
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

page 75746 "CRN Act Part G"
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
            action(Nop)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                end;
            }
            action(GoC)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.Get('C');
                end;
            }
            action(Walk)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    if Rec.FindSet() then
                        repeat
                        until Rec.Next() = 0;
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
}

page 75747 "CRN Act Host"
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
            part(Lines; "CRN Act Part G")
            {
                ApplicationArea = All;
                SubPageLink = "Host No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "CRN Log";

    trigger OnClosePage()
    begin
        Log.Add('x' + Rec."No.");
    end;
}

codeunit 75416 "CRN Action Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Record "CRN Row";
        Host: Record "CRN Host";
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "CRN Log";

    [Test]
    procedure ListG_GoC()
    var
        P: TestPage "CRN Act List G";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.GoC.Invoke();
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'C');
        Observer.Expect('calls', 'GA GC GC GB GA');
        Observer.Expect('close', 'GC QC XC');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure ListG_Next_GoC()
    var
        P: TestPage "CRN Act List G";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Next();
        P.GoC.Invoke();
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'C');
        Observer.Expect('calls', 'GB GB GC GC GB GA');
        Observer.Expect('close', 'GC QC XC');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure ListG_Walk()
    var
        P: TestPage "CRN Act List G";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Walk.Invoke();
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'C');
        Observer.Expect('calls', 'GA GC GC GB GA');
        Observer.Expect('close', 'GC QC XC');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure ListG_Next_Walk()
    var
        P: TestPage "CRN Act List G";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Next();
        P.Walk.Invoke();
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'C');
        Observer.Expect('calls', 'GB GB GC GC GB GA');
        Observer.Expect('close', 'GC QC XC');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure ListG_Nop()
    var
        P: TestPage "CRN Act List G";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Nop.Invoke();
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'A');
        Observer.Expect('calls', 'GA GA GA GB GC GA');
        Observer.Expect('close', 'QA XA');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure ListG_Next_Nop()
    var
        P: TestPage "CRN Act List G";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Next();
        P.Nop.Invoke();
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'B');
        Observer.Expect('calls', 'GB GB GB GB GC GB GA');
        Observer.Expect('close', 'GB QB XB');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure ListG_GoC_Previous()
    var
        P: TestPage "CRN Act List G";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.GoC.Invoke();
        P.Previous();
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'B');
        Observer.Expect('calls', 'GA GC GC GB GA');
        Observer.Expect('close', 'GB QB XB');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure ListB_GoC()
    var
        P: TestPage "CRN Act List B";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.GoC.Invoke();
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'C');
        Observer.Expect('calls', 'GA GC GC GB GA GC GC CC');
        Observer.Expect('close', 'QC XC');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure ListB_Next_GoC()
    var
        P: TestPage "CRN Act List B";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Next();
        P.GoC.Invoke();
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'C');
        Observer.Expect('calls', 'GB GB CB GB GC GC GB GA GC GC CC');
        Observer.Expect('close', 'QC XC');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure ListB_Walk()
    var
        P: TestPage "CRN Act List B";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Walk.Invoke();
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'C');
        Observer.Expect('calls', 'GA GC GC GB GA GC GC CC');
        Observer.Expect('close', 'QC XC');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure ListB_Next_Walk()
    var
        P: TestPage "CRN Act List B";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Next();
        P.Walk.Invoke();
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'C');
        Observer.Expect('calls', 'GB GB CB GB GC GC GB GA GC GC CC');
        Observer.Expect('close', 'QC XC');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure ListB_Nop()
    var
        P: TestPage "CRN Act List B";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Nop.Invoke();
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'A');
        Observer.Expect('calls', 'GA GA GA GB GC GA GA CA');
        Observer.Expect('close', 'QA XA');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure ListB_Next_Nop()
    var
        P: TestPage "CRN Act List B";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Next();
        P.Nop.Invoke();
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'B');
        Observer.Expect('calls', 'GB GB CB GB GB GB GC GB GA GB GB CB');
        Observer.Expect('close', 'QB XB');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure ListB_GoC_Previous()
    var
        P: TestPage "CRN Act List B";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.GoC.Invoke();
        P.Previous();
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'B');
        Observer.Expect('calls', 'GA GC GC GB GA GC GC CC GB GB CB');
        Observer.Expect('close', 'QB XB');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure SheetG_GoC()
    var
        P: TestPage "CRN Act Sheet G";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.GoC.Invoke();
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'C');
        Observer.Expect('calls', 'GA GC GC GB GA');
        Observer.Expect('close', 'GC QC XC');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure SheetG_Next_GoC()
    var
        P: TestPage "CRN Act Sheet G";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Next();
        P.GoC.Invoke();
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'C');
        Observer.Expect('calls', 'GB GB GC GC GB GA');
        Observer.Expect('close', 'GC QC XC');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure SheetG_Walk()
    var
        P: TestPage "CRN Act Sheet G";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Walk.Invoke();
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'C');
        Observer.Expect('calls', 'GA GC GC GB GA');
        Observer.Expect('close', 'GC QC XC');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure SheetG_Next_Walk()
    var
        P: TestPage "CRN Act Sheet G";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Next();
        P.Walk.Invoke();
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'C');
        Observer.Expect('calls', 'GB GB GC GC GB GA');
        Observer.Expect('close', 'GC QC XC');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure SheetG_Nop()
    var
        P: TestPage "CRN Act Sheet G";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Nop.Invoke();
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'A');
        Observer.Expect('calls', 'GA GA GA GB GC GA');
        Observer.Expect('close', 'QA XA');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure SheetG_Next_Nop()
    var
        P: TestPage "CRN Act Sheet G";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Next();
        P.Nop.Invoke();
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'B');
        Observer.Expect('calls', 'GB GB GB GB GC GB GA');
        Observer.Expect('close', 'GB QB XB');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure SheetG_GoC_Previous()
    var
        P: TestPage "CRN Act Sheet G";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.GoC.Invoke();
        P.Previous();
        Observer.Observe('at', P."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'B');
        Observer.Expect('calls', 'GA GC GC GB GA');
        Observer.Expect('close', 'GB QB XB');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure PartG_GoC()
    var
        P: TestPage "CRN Act Host";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Lines.GoC.Invoke();
        Observer.Observe('at', P.Lines."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'C');
        Observer.Expect('calls', 'GA GC GC GB GA');
        Observer.Expect('close', 'GC xH1');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure PartG_Next_GoC()
    var
        P: TestPage "CRN Act Host";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Lines.Next();
        P.Lines.GoC.Invoke();
        Observer.Observe('at', P.Lines."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'C');
        Observer.Expect('calls', 'GB GB GC GC GB GA');
        Observer.Expect('close', 'GC xH1');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure PartG_Walk()
    var
        P: TestPage "CRN Act Host";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Lines.Walk.Invoke();
        Observer.Observe('at', P.Lines."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'C');
        Observer.Expect('calls', 'GA GC GC GB GA');
        Observer.Expect('close', 'GC xH1');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure PartG_Next_Walk()
    var
        P: TestPage "CRN Act Host";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Lines.Next();
        P.Lines.Walk.Invoke();
        Observer.Observe('at', P.Lines."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'C');
        Observer.Expect('calls', 'GB GB GC GC GB GA');
        Observer.Expect('close', 'GC xH1');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure PartG_Nop()
    var
        P: TestPage "CRN Act Host";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Lines.Nop.Invoke();
        Observer.Observe('at', P.Lines."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'A');
        Observer.Expect('calls', 'GA GA GA GB GC GA');
        Observer.Expect('close', 'xH1');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure PartG_Next_Nop()
    var
        P: TestPage "CRN Act Host";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Lines.Next();
        P.Lines.Nop.Invoke();
        Observer.Observe('at', P.Lines."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'B');
        Observer.Expect('calls', 'GB GB GB GB GC GB GA');
        Observer.Expect('close', 'GB xH1');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
    end;

    [Test]
    procedure PartG_GoC_Previous()
    var
        P: TestPage "CRN Act Host";
    begin
        Seed(3);
        P.OpenView();
        Log.Take();
        P.Lines.GoC.Invoke();
        P.Lines.Previous();
        Observer.Observe('at', P.Lines."No.".Value());
        Observer.Observe('calls', Log.Take());
        P.Close();
        Observer.Expect('at', 'B');
        Observer.Expect('calls', 'GA GC GC GB GA');
        Observer.Expect('close', 'GB xH1');
        Observer.Expect('error', '');
        Observer.Expect('code', '');
        Seen();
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
