// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 75065 and 75066 and log codeunit 75415 (CloseReadsCellFixtures.al), the pages of CloseReadsCellObjects.al
// local object: the tables and the log codeunit are in CloseReadsCellFixtures.al and only the CloseReadsCell tests use them.
// local object: the trigger declarations of the pages are what the tests check.
// Probe: a host with three parts that each stand on their last row.
// Facts asserted:
//   A test logs the page triggers in the order BC runs them: a letter for the trigger and the page, then the key of Rec.
//   The log taken after Close() or after the closing action holds what the close ran.
//   Each of the three parts reads at the close, the last part first.
// Observed on BC 28.5 with a standalone app of these cells.
// BC versions: 27 to 29 (CI matrix)

page 75755 "CRN ListPart 3"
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
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "CRN Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('K' + Rec."No.");
    end;
}

page 75756 "CRN Three Parts"
{
    PageType = Document;
    SourceTable = "CRN Host";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "CRN ListPart G")
            {
                ApplicationArea = All;
                SubPageLink = "Host No." = field("No.");
            }
            part(More; "CRN ListPart 2")
            {
                ApplicationArea = All;
                SubPageLink = "Host No." = field("No.");
            }
            part(Third; "CRN ListPart 3")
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

codeunit 75426 "CRN Three Parts Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Record "CRN Row";
        Host: Record "CRN Host";
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "CRN Log";

    [Test]
    procedure ThreeParts_AllNext()
    var
        P: TestPage "CRN Three Parts";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('Lines', Format(P.Lines.Next()));
        Observer.Observe('More', Format(P.More.Next()));
        Observer.Observe('Third', Format(P.Third.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        Observer.Observe('at', P.More."No.".Value());
        Observer.Observe('at', P.Third."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA HA HB HA KA KB KA');
        Observer.Expect('Lines', 'Yes');
        Observer.Expect('More', 'Yes');
        Observer.Expect('Third', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('at', 'B');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'KB HB GB qH1 xH1');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeParts_AllLast()
    var
        P: TestPage "CRN Three Parts";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('Lines', Format(P.Lines.Last()));
        Observer.Observe('More', Format(P.More.Last()));
        Observer.Observe('Third', Format(P.Third.Last()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        Observer.Observe('at', P.More."No.".Value());
        Observer.Observe('at', P.Third."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA HA HB HA KA KB KA');
        Observer.Expect('Lines', 'Yes');
        Observer.Expect('More', 'Yes');
        Observer.Expect('Third', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('at', 'B');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'KB HB GB qH1 xH1');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeParts_AllNext_OK()
    var
        P: TestPage "CRN Three Parts";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('Lines', Format(P.Lines.Next()));
        Observer.Observe('More', Format(P.More.Next()));
        Observer.Observe('Third', Format(P.Third.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        Observer.Observe('at', P.More."No.".Value());
        Observer.Observe('at', P.Third."No.".Value());
        P.OK().Invoke();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GA HA HB HA KA KB KA');
        Observer.Expect('Lines', 'Yes');
        Observer.Expect('More', 'Yes');
        Observer.Expect('Third', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('at', 'B');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'KB HB GB qH1 xH1');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Observer.Discard();
        Row.DeleteAll();
        Host.DeleteAll();
        AddRow('A', 'H1');
        AddRow('B', 'H1');
        Host.Init();
        Host."No." := 'H1';
        Host.Insert();
        Log.Take();
    end;

    local procedure AddRow(No: Code[10]; HostNo: Code[10])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := 'n' + No;
        Row."Host No." := HostNo;
        Row.Insert();
    end;
}
