// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
//
// Probe: written against BC 27.5, 28.5 and 29.0; values measured on 28.5. A generated matrix: one test codeunit per cell,
// each asserting the whole event log of the cell.
// Topic: OnQueryClosePage answers false. Axes: page type, route, what the handler does, who refuses, a write before the
// refusal, a second run, the last error text.
// BC versions: 27, 28, 29
// local object: the pages, their triggers and the log are the thing under test (standing rule 2).
// singleinstance-shared-on-purpose: every test codeunit resets all fields of the log before it uses it.

codeunit 75122 "DRC Log"
{
    SingleInstance = true;

    var
        Trace: Text;
        Refuser: Text;
        DoWrite: Boolean;

    procedure Reset(NewRefuser: Text; NewWrite: Boolean)
    begin
        Trace := '';
        Refuser := NewRefuser;
        DoWrite := NewWrite;
    end;

    procedure Add(EventText: Text)
    begin
        if Trace <> '' then
            Trace += ' ';
        Trace += EventText;
    end;

    procedure Get(): Text
    begin
        exit(Trace);
    end;

    // True when this participant refuses the close. Writes the row first when the cell asks for a write.
    procedure Refuses(Who: Text): Boolean
    var
        Row: Record "DRC Row";
    begin
        if Refuser <> Who then
            exit(false);
        if DoWrite then begin
            if Row.FindLast() then;
            Row.No += 1;
            Row.Insert();
        end;
        exit(true);
    end;

    procedure ParticipantWrites()
    var
        Row: Record "DRC Row";
    begin
        if not DoWrite then
            exit;
        if Row.FindLast() then;
        Row.No += 1;
        Row.Insert();
    end;
}

table 75123 "DRC Row"
{
    fields
    {
        field(1; No; Integer) { }
    }
    keys
    {
        key(PK; No) { Clustered = true; }
    }
}

page 75124 "DRC D"
{
    PageType = StandardDialog;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Details; Details)
            {
                ApplicationArea = All;
                Editable = false;
            }
            field(Note; Note)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('val:' + Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('open[' + Details + '|' + Note + '|' + Format(Counter) + ']');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        if Log.Refuses('page') then begin
            Counter += 1;
            exit(false);
        end;
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    procedure SetDetails(NewDetails: Text)
    begin
        Details := NewDetails;
    end;

    procedure State(): Text
    begin
        exit('[' + Details + '|' + Note + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "DRC Log";
        Details: Text;
        Note: Text;
        Counter: Integer;
}

page 75127 "DRC C"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Details; Details)
            {
                ApplicationArea = All;
                Editable = false;
            }
            field(Note; Note)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('val:' + Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('open[' + Details + '|' + Note + '|' + Format(Counter) + ']');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        if Log.Refuses('page') then begin
            Counter += 1;
            exit(false);
        end;
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    procedure SetDetails(NewDetails: Text)
    begin
        Details := NewDetails;
    end;

    procedure State(): Text
    begin
        exit('[' + Details + '|' + Note + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "DRC Log";
        Details: Text;
        Note: Text;
        Counter: Integer;
}

page 75128 "DRC L"
{
    PageType = List;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Details; Details)
            {
                ApplicationArea = All;
                Editable = false;
            }
            field(Note; Note)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('val:' + Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('open[' + Details + '|' + Note + '|' + Format(Counter) + ']');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        if Log.Refuses('page') then begin
            Counter += 1;
            exit(false);
        end;
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    procedure SetDetails(NewDetails: Text)
    begin
        Details := NewDetails;
    end;

    procedure State(): Text
    begin
        exit('[' + Details + '|' + Note + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "DRC Log";
        Details: Text;
        Note: Text;
        Counter: Integer;
}

page 75129 "DRC F"
{
    PageType = ConfirmationDialog;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Details; Details)
            {
                ApplicationArea = All;
                Editable = false;
            }
            field(Note; Note)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('val:' + Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('open[' + Details + '|' + Note + '|' + Format(Counter) + ']');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        if Log.Refuses('page') then begin
            Counter += 1;
            exit(false);
        end;
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    procedure SetDetails(NewDetails: Text)
    begin
        Details := NewDetails;
    end;

    procedure State(): Text
    begin
        exit('[' + Details + '|' + Note + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "DRC Log";
        Details: Text;
        Note: Text;
        Counter: Integer;
}

page 75131 "DRC DX"
{
    PageType = StandardDialog;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Details; Details)
            {
                ApplicationArea = All;
                Editable = false;
            }
            field(Note; Note)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('val:' + Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('open[' + Details + '|' + Note + '|' + Format(Counter) + ']');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        if Log.Refuses('page') then begin
            Counter += 1;
            exit(false);
        end;
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    procedure SetDetails(NewDetails: Text)
    begin
        Details := NewDetails;
    end;

    procedure State(): Text
    begin
        exit('[' + Details + '|' + Note + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "DRC Log";
        Details: Text;
        Note: Text;
        Counter: Integer;
}

pageextension 75133 "DRC DX Ext" extends "DRC DX"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "DRC Log";
    begin
        Log.Add('extqc:' + Format(CloseAction));
        if Log.Refuses('ext') then
            exit(false);
        Log.ParticipantWrites();
        exit(true);
    end;
}

page 75138 "DRC CX"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Details; Details)
            {
                ApplicationArea = All;
                Editable = false;
            }
            field(Note; Note)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('val:' + Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('open[' + Details + '|' + Note + '|' + Format(Counter) + ']');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        if Log.Refuses('page') then begin
            Counter += 1;
            exit(false);
        end;
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    procedure SetDetails(NewDetails: Text)
    begin
        Details := NewDetails;
    end;

    procedure State(): Text
    begin
        exit('[' + Details + '|' + Note + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "DRC Log";
        Details: Text;
        Note: Text;
        Counter: Integer;
}

pageextension 75148 "DRC CX Ext" extends "DRC CX"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "DRC Log";
    begin
        Log.Add('extqc:' + Format(CloseAction));
        if Log.Refuses('ext') then
            exit(false);
        Log.ParticipantWrites();
        exit(true);
    end;
}

page 75149 "DRC DS"
{
    PageType = StandardDialog;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Details; Details)
            {
                ApplicationArea = All;
                Editable = false;
            }
            field(Note; Note)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('val:' + Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('open[' + Details + '|' + Note + '|' + Format(Counter) + ']');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        if Log.Refuses('page') then begin
            Counter += 1;
            exit(false);
        end;
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    procedure SetDetails(NewDetails: Text)
    begin
        Details := NewDetails;
    end;

    procedure State(): Text
    begin
        exit('[' + Details + '|' + Note + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "DRC Log";
        Details: Text;
        Note: Text;
        Counter: Integer;
}

codeunit 75151 "DRC DS Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"DRC DS", 'OnQueryClosePageEvent', '', false, false)]
    local procedure OnQC(var AllowClose: Boolean)
    var
        Log: Codeunit "DRC Log";
    begin
        Log.Add('subqc:' + Format(AllowClose));
        if Log.Refuses('sub') then
            AllowClose := false
        else
            Log.ParticipantWrites();
    end;
}

page 75161 "DRC CS"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Details; Details)
            {
                ApplicationArea = All;
                Editable = false;
            }
            field(Note; Note)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('val:' + Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('open[' + Details + '|' + Note + '|' + Format(Counter) + ']');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        if Log.Refuses('page') then begin
            Counter += 1;
            exit(false);
        end;
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    procedure SetDetails(NewDetails: Text)
    begin
        Details := NewDetails;
    end;

    procedure State(): Text
    begin
        exit('[' + Details + '|' + Note + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "DRC Log";
        Details: Text;
        Note: Text;
        Counter: Integer;
}

codeunit 75175 "DRC CS Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"DRC CS", 'OnQueryClosePageEvent', '', false, false)]
    local procedure OnQC(var AllowClose: Boolean)
    var
        Log: Codeunit "DRC Log";
    begin
        Log.Add('subqc:' + Format(AllowClose));
        if Log.Refuses('sub') then
            AllowClose := false
        else
            Log.ParticipantWrites();
    end;
}

page 75176 "DRC DR"
{
    PageType = StandardDialog;
    SourceTable = "DRC Row";
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Details; Details)
            {
                ApplicationArea = All;
                Editable = false;
            }
            field(Note; Note)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('val:' + Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('open[' + Details + '|' + Note + '|' + Format(Counter) + ']');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        if Log.Refuses('page') then begin
            Counter += 1;
            exit(false);
        end;
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    procedure SetDetails(NewDetails: Text)
    begin
        Details := NewDetails;
    end;

    procedure State(): Text
    begin
        exit('[' + Details + '|' + Note + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "DRC Log";
        Details: Text;
        Note: Text;
        Counter: Integer;
}

page 75177 "DRC CR"
{
    PageType = Card;
    SourceTable = "DRC Row";
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Details; Details)
            {
                ApplicationArea = All;
                Editable = false;
            }
            field(Note; Note)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('val:' + Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('open[' + Details + '|' + Note + '|' + Format(Counter) + ']');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        if Log.Refuses('page') then begin
            Counter += 1;
            exit(false);
        end;
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    procedure SetDetails(NewDetails: Text)
    begin
        Details := NewDetails;
    end;

    procedure State(): Text
    begin
        exit('[' + Details + '|' + Note + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "DRC Log";
        Details: Text;
        Note: Text;
        Counter: Integer;
}

codeunit 75181 "DRC T 75181"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_type_D_vr()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75182 "DRC T 75182"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_type_D_pr()
    var
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        Answer := Action::LookupOK;
        if TryRun1() then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[||0] h hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1()
    begin
        Page.Run(Page::"DRC D");
    end;
}

codeunit 75186 "DRC T 75186"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_type_D_vm()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75187 "DRC T 75187"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_type_D_pm()
    var
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        Answer := Action::LookupOK;
        if TryRun1() then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[||0] h hend qc:LookupCancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1()
    begin
        Answer := Page.RunModal(Page::"DRC D");
    end;
}

codeunit 75188 "DRC T 75188"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_type_D_vl()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.LookupMode(true);
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:LookupCancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75189 "DRC T 75189"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_type_C_vr()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75195 "DRC T 75195"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_type_C_pr()
    var
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        Answer := Action::LookupOK;
        if TryRun1() then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[||0] h hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1()
    begin
        Page.Run(Page::"DRC C");
    end;
}

codeunit 75196 "DRC T 75196"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_type_C_vm()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75203 "DRC T 75203"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_type_C_pm()
    var
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        Answer := Action::LookupOK;
        if TryRun1() then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[||0] h hend qc:LookupCancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1()
    begin
        Answer := Page.RunModal(Page::"DRC C");
    end;
}

codeunit 75204 "DRC T 75204"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_type_C_vl()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.LookupMode(true);
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:LookupCancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75207 "DRC T 75207"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_type_L_vr()
    var
        P: Page "DRC L";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC L")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC L")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC L")
    begin
        StateText := P.State();
    end;
}

codeunit 75208 "DRC T 75208"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_type_L_pr()
    var
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        Answer := Action::LookupOK;
        if TryRun1() then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[||0] h hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC L")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1()
    begin
        Page.Run(Page::"DRC L");
    end;
}

codeunit 75209 "DRC T 75209"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_type_L_vm()
    var
        P: Page "DRC L";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC L")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC L")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC L")
    begin
        StateText := P.State();
    end;
}

codeunit 75213 "DRC T 75213"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_type_L_pm()
    var
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        Answer := Action::LookupOK;
        if TryRun1() then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[||0] h hend qc:LookupCancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC L")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1()
    begin
        Answer := Page.RunModal(Page::"DRC L");
    end;
}

codeunit 75214 "DRC T 75214"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_type_L_vl()
    var
        P: Page "DRC L";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.LookupMode(true);
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:LookupCancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC L")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC L")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC L")
    begin
        StateText := P.State();
    end;
}

codeunit 75215 "DRC T 75215"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_type_F_vr()
    var
        P: Page "DRC F";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC F")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC F")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC F")
    begin
        StateText := P.State();
    end;
}

codeunit 75220 "DRC T 75220"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_type_F_pr()
    var
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        Answer := Action::LookupOK;
        if TryRun1() then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[||0] h hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC F")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1()
    begin
        Page.Run(Page::"DRC F");
    end;
}

codeunit 75221 "DRC T 75221"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_type_F_vm()
    var
        P: Page "DRC F";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC F")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC F")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC F")
    begin
        StateText := P.State();
    end;
}

codeunit 75222 "DRC T 75222"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_type_F_pm()
    var
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        Answer := Action::LookupOK;
        if TryRun1() then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[||0] h hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC F")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1()
    begin
        Answer := Page.RunModal(Page::"DRC F");
    end;
}

codeunit 75230 "DRC T 75230"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_type_F_vl()
    var
        P: Page "DRC F";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.LookupMode(true);
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC F")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC F")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC F")
    begin
        StateText := P.State();
    end;
}

codeunit 75231 "DRC T 75231"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_h_D_vr_read()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h d=hello;n= read=ok hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHPR(P) then Log.Add('read=ok') else Log.Add('read!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPR(var P: TestPage "DRC D")
    begin
        Log.Add('d=' + P.Details.Value() + ';n=' + P.Note.Value());
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75242 "DRC T 75242"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_h_D_vr_setvalue()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h val:typed set=ok hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHPS(P) then Log.Add('set=ok') else Log.Add('set!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPS(var P: TestPage "DRC D")
    begin
        P.Note.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75306 "DRC T 75306"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_h_D_vr_ok()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK ok=ok hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHPO(P) then Log.Add('ok=ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPO(var P: TestPage "DRC D")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75366 "DRC T 75366"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_h_D_vr_cancel()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel cancel=ok hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHPC(P) then Log.Add('cancel=ok') else Log.Add('cancel!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPC(var P: TestPage "DRC D")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75374 "DRC T 75374"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_h_D_vr_close()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel tclose=ok hend run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75392 "DRC T 75392"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_h_D_vr_close2()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel tclose=ok tclose2!TestPageNotOpened:The TestPage is not open. hend run1=ok le=TestPageNotOpened:The TestPage is not open. s' +
            't=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryHPY(P) then Log.Add('tclose2=ok') else Log.Add('tclose2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryHPY(var P: TestPage "DRC D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75404 "DRC T 75404"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_h_D_vr_okclose()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK ok=ok qc:Cancel tclose=ok hend run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHPO(P) then Log.Add('ok=ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPO(var P: TestPage "DRC D")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75434 "DRC T 75434"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_h_D_vm_read()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h d=hello;n= read=ok hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] rows=' +
            '0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHMR(P) then Log.Add('read=ok') else Log.Add('read!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMR(var P: TestPage "DRC D")
    begin
        Log.Add('d=' + P.Details.Value() + ';n=' + P.Note.Value());
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75451 "DRC T 75451"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_h_D_vm_setvalue()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h val:typed set=ok hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello|typed|1] ro' +
            'ws=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHMS(P) then Log.Add('set=ok') else Log.Add('set!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMS(var P: TestPage "DRC D")
    begin
        P.Note.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75452 "DRC T 75452"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_h_D_vm_ok()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK ok=ok hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||2] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHMO(P) then Log.Add('ok=ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMO(var P: TestPage "DRC D")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75460 "DRC T 75460"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_h_D_vm_cancel()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel cancel=ok hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||2] rows' +
            '=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHMC(P) then Log.Add('cancel=ok') else Log.Add('cancel!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMC(var P: TestPage "DRC D")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75461 "DRC T 75461"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_h_D_vm_close()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75124 as it has already been' +
            ' closed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75462 "DRC T 75462"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_h_D_vm_close2()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel tclose=ok tclose2!TestPageNotOpened:The TestPage is not open. hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure c' +
            'ould not close the page 75124 as it has already been closed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryHMY(P) then Log.Add('tclose2=ok') else Log.Add('tclose2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryHMY(var P: TestPage "DRC D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75463 "DRC T 75463"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_h_D_vm_okclose()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK ok=ok qc:Cancel tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75124 as it has ' +
            'already been closed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHMO(P) then Log.Add('ok=ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMO(var P: TestPage "DRC D")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75467 "DRC T 75467"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_h_C_vr_read()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h d=hello;n= read=ok hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHPR(P) then Log.Add('read=ok') else Log.Add('read!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPR(var P: TestPage "DRC C")
    begin
        Log.Add('d=' + P.Details.Value() + ';n=' + P.Note.Value());
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75468 "DRC T 75468"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_h_C_vr_setvalue()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h val:typed set=ok hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHPS(P) then Log.Add('set=ok') else Log.Add('set!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPS(var P: TestPage "DRC C")
    begin
        P.Note.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75491 "DRC T 75491"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_h_C_vr_ok()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK ok=ok hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHPO(P) then Log.Add('ok=ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPO(var P: TestPage "DRC C")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75492 "DRC T 75492"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_h_C_vr_cancel()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h cancel!TestActionNotFound:The built-in action = Cancel is not found on the page. hend qc:OK run1=ok le=FormCloseNotAllowed:The page c' +
            'annot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHPC(P) then Log.Add('cancel=ok') else Log.Add('cancel!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPC(var P: TestPage "DRC C")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75493 "DRC T 75493"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_h_C_vr_close()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK tclose=ok hend run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC C")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75502 "DRC T 75502"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_h_C_vr_close2()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK tclose=ok tclose2!TestPageNotOpened:The TestPage is not open. hend run1=ok le=TestPageNotOpened:The TestPage is not open. st=[|' +
            '|0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryHPY(P) then Log.Add('tclose2=ok') else Log.Add('tclose2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC C")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryHPY(var P: TestPage "DRC C")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75503 "DRC T 75503"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_h_C_vr_okclose()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK ok=ok qc:OK tclose=ok hend run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHPO(P) then Log.Add('ok=ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPO(var P: TestPage "DRC C")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC C")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75504 "DRC T 75504"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_h_C_vm_read()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h d=hello;n= read=ok hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHMR(P) then Log.Add('read=ok') else Log.Add('read!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMR(var P: TestPage "DRC C")
    begin
        Log.Add('d=' + P.Details.Value() + ';n=' + P.Note.Value());
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75505 "DRC T 75505"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_h_C_vm_setvalue()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h val:typed set=ok hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello|typed|1] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHMS(P) then Log.Add('set=ok') else Log.Add('set!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMS(var P: TestPage "DRC C")
    begin
        P.Note.SetValue('typed');
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75506 "DRC T 75506"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_h_C_vm_ok()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK ok=ok hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||2] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHMO(P) then Log.Add('ok=ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMO(var P: TestPage "DRC C")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75507 "DRC T 75507"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_h_C_vm_cancel()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h cancel!TestActionNotFound:The built-in action = Cancel is not found on the page. hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:T' +
            'he page cannot be closed at this time. st=[hello||1] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHMC(P) then Log.Add('cancel=ok') else Log.Add('cancel!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMC(var P: TestPage "DRC C")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75515 "DRC T 75515"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_h_C_vm_close()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75127 as it has already been clo' +
            'sed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC C")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75517 "DRC T 75517"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_h_C_vm_close2()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK tclose=ok tclose2!TestPageNotOpened:The TestPage is not open. hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could' +
            ' not close the page 75127 as it has already been closed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryHMY(P) then Log.Add('tclose2=ok') else Log.Add('tclose2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC C")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryHMY(var P: TestPage "DRC C")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75518 "DRC T 75518"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_h_C_vm_okclose()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK ok=ok qc:OK tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75127 as it has alre' +
            'ady been closed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHMO(P) then Log.Add('ok=ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMO(var P: TestPage "DRC C")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC C")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75520 "DRC T 75520"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_h_D_pr_ok()
    var
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        Answer := Action::LookupOK;
        if TryRun1() then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[||0] h qc:OK ok=ok hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHPO(P) then Log.Add('ok=ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPO(var P: TestPage "DRC D")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryRun1()
    begin
        Page.Run(Page::"DRC D");
    end;
}

codeunit 75521 "DRC T 75521"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_h_D_pr_close()
    var
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        Answer := Action::LookupOK;
        if TryRun1() then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[||0] h qc:Cancel tclose=ok hend run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1()
    begin
        Page.Run(Page::"DRC D");
    end;
}

codeunit 75522 "DRC T 75522"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_h_D_pm_ok()
    var
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        Answer := Action::LookupOK;
        if TryRun1() then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[||0] h qc:LookupOK ok=ok hend qc:LookupCancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHMO(P) then Log.Add('ok=ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMO(var P: TestPage "DRC D")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryRun1()
    begin
        Answer := Page.RunModal(Page::"DRC D");
    end;
}

codeunit 75523 "DRC T 75523"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_h_D_pm_close()
    var
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        Answer := Action::LookupOK;
        if TryRun1() then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[||0] h qc:LookupCancel tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75124 as it has already bee' +
            'n closed. rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1()
    begin
        Answer := Page.RunModal(Page::"DRC D");
    end;
}

codeunit 75524 "DRC T 75524"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_h_L_vr_ok()
    var
        P: Page "DRC L";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK ok=ok hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC L")
    begin
        Log.Add('h');
        if TryHPO(P) then Log.Add('ok=ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPO(var P: TestPage "DRC L")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC L")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC L")
    begin
        StateText := P.State();
    end;
}

codeunit 75525 "DRC T 75525"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_h_L_vr_close()
    var
        P: Page "DRC L";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK tclose=ok hend run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC L")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC L")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC L")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC L")
    begin
        StateText := P.State();
    end;
}

codeunit 75526 "DRC T 75526"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_h_L_vm_ok()
    var
        P: Page "DRC L";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK ok=ok hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||2] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC L")
    begin
        Log.Add('h');
        if TryHMO(P) then Log.Add('ok=ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMO(var P: TestPage "DRC L")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC L")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC L")
    begin
        StateText := P.State();
    end;
}

codeunit 75527 "DRC T 75527"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_h_L_vm_close()
    var
        P: Page "DRC L";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75128 as it has already been clo' +
            'sed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC L")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC L")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC L")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC L")
    begin
        StateText := P.State();
    end;
}

codeunit 75531 "DRC T 75531"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_look_D_ok()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.LookupMode(true);
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:LookupOK ok=ok hend qc:LookupCancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||2] ' +
            'rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHMO(P) then Log.Add('ok=ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMO(var P: TestPage "DRC D")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75532 "DRC T 75532"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_look_D_cancel()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.LookupMode(true);
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:LookupCancel cancel=ok hend qc:LookupCancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[he' +
            'llo||2] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHMC(P) then Log.Add('cancel=ok') else Log.Add('cancel!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMC(var P: TestPage "DRC D")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75533 "DRC T 75533"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_look_D_close()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.LookupMode(true);
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:LookupCancel tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75124 as it has alread' +
            'y been closed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75534 "DRC T 75534"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_look_C_ok()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.LookupMode(true);
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:LookupOK ok=ok hend qc:LookupCancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||2] ' +
            'rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHMO(P) then Log.Add('ok=ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMO(var P: TestPage "DRC C")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75535 "DRC T 75535"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_look_C_cancel()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.LookupMode(true);
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:LookupCancel cancel=ok hend qc:LookupCancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[he' +
            'llo||2] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHMC(P) then Log.Add('cancel=ok') else Log.Add('cancel!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMC(var P: TestPage "DRC C")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75536 "DRC T 75536"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_look_C_close()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.LookupMode(true);
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:LookupCancel tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75127 as it has alread' +
            'y been closed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC C")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75537 "DRC T 75537"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_look_L_ok()
    var
        P: Page "DRC L";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.LookupMode(true);
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:LookupOK ok=ok hend qc:LookupCancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||2] ' +
            'rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC L")
    begin
        Log.Add('h');
        if TryHMO(P) then Log.Add('ok=ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMO(var P: TestPage "DRC L")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC L")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC L")
    begin
        StateText := P.State();
    end;
}

codeunit 75538 "DRC T 75538"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_look_L_cancel()
    var
        P: Page "DRC L";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.LookupMode(true);
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:LookupCancel cancel=ok hend qc:LookupCancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[he' +
            'llo||2] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC L")
    begin
        Log.Add('h');
        if TryHMC(P) then Log.Add('cancel=ok') else Log.Add('cancel!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMC(var P: TestPage "DRC L")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC L")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC L")
    begin
        StateText := P.State();
    end;
}

codeunit 75539 "DRC T 75539"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_look_L_close()
    var
        P: Page "DRC L";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.LookupMode(true);
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:LookupCancel tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75128 as it has alread' +
            'y been closed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC L")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC L")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC L")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC L")
    begin
        StateText := P.State();
    end;
}

codeunit 75540 "DRC T 75540"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_who_DX_vr_none()
    var
        P: Page "DRC DX";
        Row: Record "DRC Row";
    begin
        Log.Reset('ext', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel extqc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC DX")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DX")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DX")
    begin
        StateText := P.State();
    end;
}

codeunit 75545 "DRC T 75545"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_who_DX_vr_close()
    var
        P: Page "DRC DX";
        Row: Record "DRC Row";
    begin
        Log.Reset('ext', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel extqc:Cancel tclose=ok hend run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC DX")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC DX")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DX")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DX")
    begin
        StateText := P.State();
    end;
}

codeunit 75552 "DRC T 75552"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_allow_DX_vr_close()
    var
        P: Page "DRC DX";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel extqc:Cancel close tclose=ok hend run1=ok le=: st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC DX")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC DX")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DX")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DX")
    begin
        StateText := P.State();
    end;
}

codeunit 75553 "DRC T 75553"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_allow_DX_vr_close_w()
    var
        P: Page "DRC DX";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', true);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.Run();
        Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel extqc:Cancel close tclose=ok hend run1=ok le=: st=[||0] rows=1');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC DX")
    begin
        Log.Add('h');
        P.Close();
        Log.Add('tclose=ok');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryState(var P: Page "DRC DX")
    begin
        StateText := P.State();
    end;
}

codeunit 75554 "DRC T 75554"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_allow_DX_vr_none()
    var
        P: Page "DRC DX";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel extqc:Cancel close run1=ok le=: st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC DX")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DX")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DX")
    begin
        StateText := P.State();
    end;
}

codeunit 75555 "DRC T 75555"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_who_DX_vm_none()
    var
        P: Page "DRC DX";
        Row: Record "DRC Row";
    begin
        Log.Reset('ext', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel extqc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC DX")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DX")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DX")
    begin
        StateText := P.State();
    end;
}

codeunit 75556 "DRC T 75556"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_who_DX_vm_close()
    var
        P: Page "DRC DX";
        Row: Record "DRC Row";
    begin
        Log.Reset('ext', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel extqc:Cancel tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75131 as it has' +
            ' already been closed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC DX")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC DX")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DX")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DX")
    begin
        StateText := P.State();
    end;
}

codeunit 75557 "DRC T 75557"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_allow_DX_vm_close()
    var
        P: Page "DRC DX";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel extqc:Cancel close tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75131 as ' +
            'it has already been closed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC DX")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC DX")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DX")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DX")
    begin
        StateText := P.State();
    end;
}

codeunit 75558 "DRC T 75558"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_allow_DX_vm_none()
    var
        P: Page "DRC DX";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel extqc:Cancel close run1=ok ans=Cancel le=: st=[hello||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC DX")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DX")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DX")
    begin
        StateText := P.State();
    end;
}

codeunit 75559 "DRC T 75559"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_who_DS_vr_none()
    var
        P: Page "DRC DS";
        Row: Record "DRC Row";
    begin
        Log.Reset('sub', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel subqc:Yes run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC DS")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DS")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DS")
    begin
        StateText := P.State();
    end;
}

codeunit 75560 "DRC T 75560"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_who_DS_vr_close()
    var
        P: Page "DRC DS";
        Row: Record "DRC Row";
    begin
        Log.Reset('sub', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel subqc:Yes tclose=ok hend run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC DS")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC DS")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DS")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DS")
    begin
        StateText := P.State();
    end;
}

codeunit 75561 "DRC T 75561"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_allow_DS_vr_close()
    var
        P: Page "DRC DS";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel subqc:Yes close tclose=ok hend run1=ok le=: st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC DS")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC DS")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DS")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DS")
    begin
        StateText := P.State();
    end;
}

codeunit 75562 "DRC T 75562"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_allow_DS_vr_close_w()
    var
        P: Page "DRC DS";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', true);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.Run();
        Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel subqc:Yes close tclose=ok hend run1=ok le=: st=[||0] rows=1');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC DS")
    begin
        Log.Add('h');
        P.Close();
        Log.Add('tclose=ok');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryState(var P: Page "DRC DS")
    begin
        StateText := P.State();
    end;
}

codeunit 75563 "DRC T 75563"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_allow_DS_vr_none()
    var
        P: Page "DRC DS";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel subqc:Yes close run1=ok le=: st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC DS")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DS")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DS")
    begin
        StateText := P.State();
    end;
}

codeunit 75564 "DRC T 75564"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_who_DS_vm_none()
    var
        P: Page "DRC DS";
        Row: Record "DRC Row";
    begin
        Log.Reset('sub', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel subqc:Yes run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC DS")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DS")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DS")
    begin
        StateText := P.State();
    end;
}

codeunit 75565 "DRC T 75565"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_who_DS_vm_close()
    var
        P: Page "DRC DS";
        Row: Record "DRC Row";
    begin
        Log.Reset('sub', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel subqc:Yes tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75149 as it has al' +
            'ready been closed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC DS")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC DS")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DS")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DS")
    begin
        StateText := P.State();
    end;
}

codeunit 75566 "DRC T 75566"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_allow_DS_vm_close()
    var
        P: Page "DRC DS";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel subqc:Yes close tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75149 as it ' +
            'has already been closed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC DS")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC DS")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DS")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DS")
    begin
        StateText := P.State();
    end;
}

codeunit 75567 "DRC T 75567"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_allow_DS_vm_none()
    var
        P: Page "DRC DS";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel subqc:Yes close run1=ok ans=Cancel le=: st=[hello||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC DS")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DS")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DS")
    begin
        StateText := P.State();
    end;
}

codeunit 75570 "DRC T 75570"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_who_CX_vr_none()
    var
        P: Page "DRC CX";
        Row: Record "DRC Row";
    begin
        Log.Reset('ext', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK extqc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC CX")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CX")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CX")
    begin
        StateText := P.State();
    end;
}

codeunit 75612 "DRC T 75612"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_who_CX_vr_close()
    var
        P: Page "DRC CX";
        Row: Record "DRC Row";
    begin
        Log.Reset('ext', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK extqc:OK tclose=ok hend run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC CX")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC CX")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CX")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CX")
    begin
        StateText := P.State();
    end;
}

codeunit 75622 "DRC T 75622"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_allow_CX_vr_close()
    var
        P: Page "DRC CX";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK extqc:OK close tclose=ok hend run1=ok le=: st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC CX")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC CX")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CX")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CX")
    begin
        StateText := P.State();
    end;
}

codeunit 75627 "DRC T 75627"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_allow_CX_vr_close_w()
    var
        P: Page "DRC CX";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', true);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.Run();
        Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK extqc:OK close tclose=ok hend run1=ok le=: st=[||0] rows=1');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC CX")
    begin
        Log.Add('h');
        P.Close();
        Log.Add('tclose=ok');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryState(var P: Page "DRC CX")
    begin
        StateText := P.State();
    end;
}

codeunit 75628 "DRC T 75628"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_allow_CX_vr_none()
    var
        P: Page "DRC CX";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK extqc:OK close run1=ok le=: st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC CX")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CX")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CX")
    begin
        StateText := P.State();
    end;
}

codeunit 75629 "DRC T 75629"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_who_CX_vm_none()
    var
        P: Page "DRC CX";
        Row: Record "DRC Row";
    begin
        Log.Reset('ext', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK extqc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC CX")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CX")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CX")
    begin
        StateText := P.State();
    end;
}

codeunit 75633 "DRC T 75633"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_who_CX_vm_close()
    var
        P: Page "DRC CX";
        Row: Record "DRC Row";
    begin
        Log.Reset('ext', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK extqc:OK tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75138 as it has already' +
            ' been closed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC CX")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC CX")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CX")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CX")
    begin
        StateText := P.State();
    end;
}

codeunit 75634 "DRC T 75634"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_allow_CX_vm_close()
    var
        P: Page "DRC CX";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK extqc:OK close tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75138 as it has a' +
            'lready been closed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC CX")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC CX")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CX")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CX")
    begin
        StateText := P.State();
    end;
}

codeunit 75635 "DRC T 75635"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_allow_CX_vm_none()
    var
        P: Page "DRC CX";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK extqc:OK close run1=ok ans=OK le=: st=[hello||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC CX")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CX")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CX")
    begin
        StateText := P.State();
    end;
}

codeunit 75636 "DRC T 75636"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_who_CS_vr_none()
    var
        P: Page "DRC CS";
        Row: Record "DRC Row";
    begin
        Log.Reset('sub', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK subqc:Yes run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC CS")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CS")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CS")
    begin
        StateText := P.State();
    end;
}

codeunit 75637 "DRC T 75637"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_who_CS_vr_close()
    var
        P: Page "DRC CS";
        Row: Record "DRC Row";
    begin
        Log.Reset('sub', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK subqc:Yes tclose=ok hend run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC CS")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC CS")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CS")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CS")
    begin
        StateText := P.State();
    end;
}

codeunit 75638 "DRC T 75638"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_allow_CS_vr_close()
    var
        P: Page "DRC CS";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK subqc:Yes close tclose=ok hend run1=ok le=: st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC CS")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC CS")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CS")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CS")
    begin
        StateText := P.State();
    end;
}

codeunit 75639 "DRC T 75639"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_allow_CS_vr_close_w()
    var
        P: Page "DRC CS";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', true);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.Run();
        Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK subqc:Yes close tclose=ok hend run1=ok le=: st=[||0] rows=1');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC CS")
    begin
        Log.Add('h');
        P.Close();
        Log.Add('tclose=ok');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryState(var P: Page "DRC CS")
    begin
        StateText := P.State();
    end;
}

codeunit 75642 "DRC T 75642"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_allow_CS_vr_none()
    var
        P: Page "DRC CS";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK subqc:Yes close run1=ok le=: st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC CS")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CS")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CS")
    begin
        StateText := P.State();
    end;
}

codeunit 75644 "DRC T 75644"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_who_CS_vm_none()
    var
        P: Page "DRC CS";
        Row: Record "DRC Row";
    begin
        Log.Reset('sub', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK subqc:Yes run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC CS")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CS")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CS")
    begin
        StateText := P.State();
    end;
}

codeunit 75645 "DRC T 75645"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_who_CS_vm_close()
    var
        P: Page "DRC CS";
        Row: Record "DRC Row";
    begin
        Log.Reset('sub', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK subqc:Yes tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75161 as it has alread' +
            'y been closed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC CS")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC CS")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CS")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CS")
    begin
        StateText := P.State();
    end;
}

codeunit 75646 "DRC T 75646"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_allow_CS_vm_close()
    var
        P: Page "DRC CS";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK subqc:Yes close tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75161 as it has ' +
            'already been closed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC CS")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC CS")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CS")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CS")
    begin
        StateText := P.State();
    end;
}

codeunit 75647 "DRC T 75647"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_allow_CS_vm_none()
    var
        P: Page "DRC CS";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK subqc:Yes close run1=ok ans=OK le=: st=[hello||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC CS")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CS")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CS")
    begin
        StateText := P.State();
    end;
}

codeunit 75648 "DRC T 75648"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_allow_D_vr_close()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel close tclose=ok hend run1=ok le=: st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75649 "DRC T 75649"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_allow_D_vr_none()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel close run1=ok le=: st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75657 "DRC T 75657"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_allow_C_vr_close()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK close tclose=ok hend run1=ok le=: st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC C")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75658 "DRC T 75658"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_allow_D_vm_close()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel close tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75124 as it has alread' +
            'y been closed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75659 "DRC T 75659"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_allow_D_vm_none()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel close run1=ok ans=Cancel le=: st=[hello||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75660 "DRC T 75660"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_allow_C_vm_close()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK close tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75127 as it has already be' +
            'en closed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC C")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75661 "DRC T 75661"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_wr_D_vr_none()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', true);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.Run();
        Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=1');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75662 "DRC T 75662"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_wr_D_vm_none()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', true);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Answer := P.RunModal();
        Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] rows=1');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75663 "DRC T 75663"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_wr_C_vr_none()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', true);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.Run();
        Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=1');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75666 "DRC T 75666"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_wr_C_vm_none()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', true);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Answer := P.RunModal();
        Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] rows=1');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75667 "DRC T 75667"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_wr_DX_vr_none()
    var
        P: Page "DRC DX";
        Row: Record "DRC Row";
    begin
        Log.Reset('ext', true);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.Run();
        Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel extqc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=1');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC DX")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryState(var P: Page "DRC DX")
    begin
        StateText := P.State();
    end;
}

codeunit 75668 "DRC T 75668"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_wr_DX_vm_none()
    var
        P: Page "DRC DX";
        Row: Record "DRC Row";
    begin
        Log.Reset('ext', true);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Answer := P.RunModal();
        Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel extqc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||0] rows=1');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC DX")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryState(var P: Page "DRC DX")
    begin
        StateText := P.State();
    end;
}

codeunit 75669 "DRC T 75669"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_wr_DS_vr_none()
    var
        P: Page "DRC DS";
        Row: Record "DRC Row";
    begin
        Log.Reset('sub', true);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.Run();
        Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel subqc:Yes run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=1');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC DS")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryState(var P: Page "DRC DS")
    begin
        StateText := P.State();
    end;
}

codeunit 75670 "DRC T 75670"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_wr_DS_vm_none()
    var
        P: Page "DRC DS";
        Row: Record "DRC Row";
    begin
        Log.Reset('sub', true);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Answer := P.RunModal();
        Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel subqc:Yes run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||0] rows=1');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC DS")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryState(var P: Page "DRC DS")
    begin
        StateText := P.State();
    end;
}

codeunit 75672 "DRC T 75672"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_wr_D_vr_close()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', true);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.Run();
        Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel tclose=ok hend run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=1');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        P.Close();
        Log.Add('tclose=ok');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75673 "DRC T 75673"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_wr_D_vr_setvalue()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', true);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.Run();
        Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h val:typed set=ok hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=1');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        P.Note.SetValue('typed');
        Log.Add('set=ok');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75674 "DRC T 75674"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_wr_D_vm_setvalue()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', true);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Answer := P.RunModal();
        Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h val:typed set=ok hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello|typed|1] ro' +
            'ws=1');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        P.Note.SetValue('typed');
        Log.Add('set=ok');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75675 "DRC T 75675"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_wr_C_vr_close()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', true);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.Run();
        Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK tclose=ok hend run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=1');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        P.Close();
        Log.Add('tclose=ok');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75676 "DRC T 75676"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_wr_C_vr_setvalue()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', true);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.Run();
        Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h val:typed set=ok hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=1');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        P.Note.SetValue('typed');
        Log.Add('set=ok');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75677 "DRC T 75677"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_wr_C_vm_setvalue()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', true);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Answer := P.RunModal();
        Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h val:typed set=ok hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello|typed|1] rows=1');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        P.Note.SetValue('typed');
        Log.Add('set=ok');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75678 "DRC T 75678"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_src_DR_vr_none()
    var
        P: Page "DRC DR";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC DR")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DR")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DR")
    begin
        StateText := P.State();
    end;
}

codeunit 75679 "DRC T 75679"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_src_DR_vr_close()
    var
        P: Page "DRC DR";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel tclose=ok hend run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC DR")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC DR")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DR")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DR")
    begin
        StateText := P.State();
    end;
}

codeunit 75686 "DRC T 75686"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_src_DR_vm_none()
    var
        P: Page "DRC DR";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC DR")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DR")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DR")
    begin
        StateText := P.State();
    end;
}

codeunit 75687 "DRC T 75687"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_src_DR_vm_close()
    var
        P: Page "DRC DR";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75176 as it has already been' +
            ' closed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC DR")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC DR")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DR")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DR")
    begin
        StateText := P.State();
    end;
}

codeunit 75688 "DRC T 75688"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_src_CR_vr_none()
    var
        P: Page "DRC CR";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC CR")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CR")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CR")
    begin
        StateText := P.State();
    end;
}

codeunit 75689 "DRC T 75689"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_src_CR_vr_close()
    var
        P: Page "DRC CR";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK tclose=ok hend run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC CR")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC CR")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CR")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CR")
    begin
        StateText := P.State();
    end;
}

codeunit 75692 "DRC T 75692"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_src_CR_vm_none()
    var
        P: Page "DRC CR";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC CR")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CR")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CR")
    begin
        StateText := P.State();
    end;
}

codeunit 75693 "DRC T 75693"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_src_CR_vm_close()
    var
        P: Page "DRC CR";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75177 as it has already been clo' +
            'sed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC CR")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC CR")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CR")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CR")
    begin
        StateText := P.State();
    end;
}

codeunit 75694 "DRC T 75694"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_D_vr_again()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] open[||0] h hend qc:Cancel run2=ok le=' +
            'FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75695 "DRC T 75695"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_D_vr_lookon()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryLookup(P, true) then Log.Add('lookon=ok') else Log.Add('lookon!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] lookon=ok open[||0] h hend qc:LookupCa' +
            'ncel run2=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryLookup(var P: Page "DRC D"; On: Boolean)
    begin
        P.LookupMode(On);
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75696 "DRC T 75696"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_D_vr_lookoff()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryLookup(P, false) then Log.Add('lookoff=ok') else Log.Add('lookoff!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] lookoff=ok open[||0] h hend qc:Cancel ' +
            'run2=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryLookup(var P: Page "DRC D"; On: Boolean)
    begin
        P.LookupMode(On);
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75697 "DRC T 75697"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_D_vr_close()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryClose(P) then Log.Add('vclose=ok') else Log.Add('vclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] vclose=ok open[||0] h hend qc:Cancel r' +
            'un2=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryClose(var P: Page "DRC D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75698 "DRC T 75698"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_D_vr_proc()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryProc(P) then Log.Add('proc=ok') else Log.Add('proc!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] proc=ok open[again||0] h hend qc:Cance' +
            'l run2=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryProc(var P: Page "DRC D")
    begin
        P.SetDetails('again');
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75699 "DRC T 75699"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_D_vr_read()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('') else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0]  open[||0] h hend qc:Cancel run2=ok le' +
            '=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75722 "DRC T 75722"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_D_vr_clear()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Clear(P);
        Log.Add('cleared');
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] cleared open[||0] h hend qc:Cancel run' +
            '2=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75723 "DRC T 75723"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_3rd_D_vr()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun3(P) then
            Log.Add('run3=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run3!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] open[||0] h hend qc:Cancel run2=ok le=' +
            'FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] open[||0] h hend qc:Cancel run3=ok le=FormCloseNotAllowed:The page cannot be clos' +
            'ed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun3(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75724 "DRC T 75724"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_D_vr_secondclose()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] open[||0] h qc:Cancel tclose=ok hend r' +
            'un2=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        RunNo += 1;
        if RunNo = 1 then
            HPA(P)
        else
            HPB(P);
    end;

    local procedure HPA(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    local procedure HPB(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHPBX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPBX(var P: TestPage "DRC D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75727 "DRC T 75727"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_D_vm_again()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] run2! ans=LookupOK Inval' +
            'idFormHandle:A page with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75728 "DRC T 75728"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_D_vm_lookon()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryLookup(P, true) then Log.Add('lookon=ok') else Log.Add('lookon!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] lookon=ok run2! ans=Look' +
            'upOK InvalidFormHandle:A page with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryLookup(var P: Page "DRC D"; On: Boolean)
    begin
        P.LookupMode(On);
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75729 "DRC T 75729"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_D_vm_lookoff()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryLookup(P, false) then Log.Add('lookoff=ok') else Log.Add('lookoff!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] lookoff=ok run2! ans=Loo' +
            'kupOK InvalidFormHandle:A page with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryLookup(var P: Page "DRC D"; On: Boolean)
    begin
        P.LookupMode(On);
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75736 "DRC T 75736"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_D_vm_close()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryClose(P) then Log.Add('vclose=ok') else Log.Add('vclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] qc:Cancel vclose=ok run2' +
            '! ans=LookupOK InvalidFormHandle:A page with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryClose(var P: Page "DRC D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75743 "DRC T 75743"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_D_vm_proc()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryProc(P) then Log.Add('proc=ok') else Log.Add('proc!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] proc=ok run2! ans=Lookup' +
            'OK InvalidFormHandle:A page with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryProc(var P: Page "DRC D")
    begin
        P.SetDetails('again');
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75744 "DRC T 75744"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_D_vm_read()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('') else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1]  run2! ans=LookupOK Inva' +
            'lidFormHandle:A page with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75745 "DRC T 75745"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_D_vm_clear()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Clear(P);
        Log.Add('cleared');
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] qc:Cancel cleared open[|' +
            '|0] h hend qc:Cancel run2=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||1] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75746 "DRC T 75746"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_3rd_D_vm()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun3(P) then
            Log.Add('run3=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run3!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] run2! ans=LookupOK Inval' +
            'idFormHandle:A page with the identical handle has previously been registered. st=[||0] open[||0] h hend qc:Cancel run3=ok ans=None le=FormCloseNotAllo' +
            'wed:The page cannot be closed at this time. st=[||1] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRun3(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75747 "DRC T 75747"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_D_vm_secondclose()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] run2! ans=LookupOK Inval' +
            'idFormHandle:A page with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        RunNo += 1;
        if RunNo = 1 then
            HMA(P)
        else
            HMB(P);
    end;

    local procedure HMA(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    local procedure HMB(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHMBX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMBX(var P: TestPage "DRC D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75748 "DRC T 75748"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP,HM')]
    procedure A_2nd_D_vr_thenmodal()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] open[||0] h hend qc:Cancel run2=ok ans' +
            '=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||1] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75749 "DRC T 75749"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM,HP')]
    procedure A_2nd_D_vm_thenrun()
    var
        P: Page "DRC D";
        Fresh: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        // run2 stops before BC calls the page handler, and BC fails a test whose listed handler does not run: a second page variable opens the page.
        Fresh.Run();
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] run2! InvalidFormHandle:' +
            'A page with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75750 "DRC T 75750"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM,HP')]
    procedure A_2nd_D_vm_thenrun3()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun3(P) then
            Log.Add('run3=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run3!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] run2! InvalidFormHandle:' +
            'A page with the identical handle has previously been registered. st=[||0] open[||0] h hend qc:Cancel run3=ok le=FormCloseNotAllowed:The page cannot be' +
            ' closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun3(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75752 "DRC T 75752"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_C_vr_again()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] open[||0] h hend qc:OK run2=ok le=FormClos' +
            'eNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75753 "DRC T 75753"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_C_vr_lookon()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryLookup(P, true) then Log.Add('lookon=ok') else Log.Add('lookon!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] lookon=ok open[||0] h hend qc:LookupCancel' +
            ' run2=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryLookup(var P: Page "DRC C"; On: Boolean)
    begin
        P.LookupMode(On);
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75754 "DRC T 75754"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_C_vr_lookoff()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryLookup(P, false) then Log.Add('lookoff=ok') else Log.Add('lookoff!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] lookoff=ok open[||0] h hend qc:OK run2=ok ' +
            'le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryLookup(var P: Page "DRC C"; On: Boolean)
    begin
        P.LookupMode(On);
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75755 "DRC T 75755"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_C_vr_close()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryClose(P) then Log.Add('vclose=ok') else Log.Add('vclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] vclose=ok open[||0] h hend qc:OK run2=ok l' +
            'e=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryClose(var P: Page "DRC C")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75756 "DRC T 75756"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_C_vr_proc()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryProc(P) then Log.Add('proc=ok') else Log.Add('proc!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] proc=ok open[again||0] h hend qc:OK run2=o' +
            'k le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryProc(var P: Page "DRC C")
    begin
        P.SetDetails('again');
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75757 "DRC T 75757"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_C_vr_read()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('') else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0]  open[||0] h hend qc:OK run2=ok le=FormClo' +
            'seNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75758 "DRC T 75758"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_C_vr_clear()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Clear(P);
        Log.Add('cleared');
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] cleared open[||0] h hend qc:OK run2=ok le=' +
            'FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75759 "DRC T 75759"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_3rd_C_vr()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun3(P) then
            Log.Add('run3=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run3!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] open[||0] h hend qc:OK run2=ok le=FormClos' +
            'eNotAllowed:The page cannot be closed at this time. st=[||0] open[||0] h hend qc:OK run3=ok le=FormCloseNotAllowed:The page cannot be closed at this t' +
            'ime. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun3(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75786 "DRC T 75786"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_C_vr_secondclose()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] open[||0] h qc:OK tclose=ok hend run2=ok l' +
            'e=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        RunNo += 1;
        if RunNo = 1 then
            HPA(P)
        else
            HPB(P);
    end;

    local procedure HPA(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    local procedure HPB(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHPBX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPBX(var P: TestPage "DRC C")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75789 "DRC T 75789"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_C_vm_again()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] run2! ans=LookupOK InvalidFo' +
            'rmHandle:A page with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75792 "DRC T 75792"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_C_vm_lookon()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryLookup(P, true) then Log.Add('lookon=ok') else Log.Add('lookon!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] lookon=ok run2! ans=LookupOK' +
            ' InvalidFormHandle:A page with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryLookup(var P: Page "DRC C"; On: Boolean)
    begin
        P.LookupMode(On);
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75793 "DRC T 75793"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_C_vm_lookoff()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryLookup(P, false) then Log.Add('lookoff=ok') else Log.Add('lookoff!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] lookoff=ok run2! ans=LookupO' +
            'K InvalidFormHandle:A page with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryLookup(var P: Page "DRC C"; On: Boolean)
    begin
        P.LookupMode(On);
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75794 "DRC T 75794"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_C_vm_close()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryClose(P) then Log.Add('vclose=ok') else Log.Add('vclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] qc:OK vclose=ok run2! ans=Lo' +
            'okupOK InvalidFormHandle:A page with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryClose(var P: Page "DRC C")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75795 "DRC T 75795"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_C_vm_proc()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryProc(P) then Log.Add('proc=ok') else Log.Add('proc!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] proc=ok run2! ans=LookupOK I' +
            'nvalidFormHandle:A page with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryProc(var P: Page "DRC C")
    begin
        P.SetDetails('again');
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75796 "DRC T 75796"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_C_vm_read()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('') else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1]  run2! ans=LookupOK InvalidF' +
            'ormHandle:A page with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75797 "DRC T 75797"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_C_vm_clear()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Clear(P);
        Log.Add('cleared');
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] qc:OK cleared open[||0] h he' +
            'nd qc:OK run2=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||1] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75798 "DRC T 75798"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_3rd_C_vm()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun3(P) then
            Log.Add('run3=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run3!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] run2! ans=LookupOK InvalidFo' +
            'rmHandle:A page with the identical handle has previously been registered. st=[||0] open[||0] h hend qc:OK run3=ok ans=None le=FormCloseNotAllowed:The ' +
            'page cannot be closed at this time. st=[||1] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRun3(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75799 "DRC T 75799"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_C_vm_secondclose()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] run2! ans=LookupOK InvalidFo' +
            'rmHandle:A page with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        RunNo += 1;
        if RunNo = 1 then
            HMA(P)
        else
            HMB(P);
    end;

    local procedure HMA(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    local procedure HMB(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHMBX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMBX(var P: TestPage "DRC C")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75802 "DRC T 75802"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP,HM')]
    procedure A_2nd_C_vr_thenmodal()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] open[||0] h hend qc:OK run2=ok ans=None le' +
            '=FormCloseNotAllowed:The page cannot be closed at this time. st=[||1] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75803 "DRC T 75803"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM,HP')]
    procedure A_2nd_C_vm_thenrun()
    var
        P: Page "DRC C";
        Fresh: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        // run2 stops before BC calls the page handler, and BC fails a test whose listed handler does not run: a second page variable opens the page.
        Fresh.Run();
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] run2! InvalidFormHandle:A pa' +
            'ge with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75804 "DRC T 75804"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM,HP')]
    procedure A_2nd_C_vm_thenrun3()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun3(P) then
            Log.Add('run3=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run3!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] run2! InvalidFormHandle:A pa' +
            'ge with the identical handle has previously been registered. st=[||0] open[||0] h hend qc:OK run3=ok le=FormCloseNotAllowed:The page cannot be closed ' +
            'at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun3(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75807 "DRC T 75807"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_DR_vr_setrec()
    var
        P: Page "DRC DR";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TrySetRec(P) then Log.Add('setrec=ok') else Log.Add('setrec!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] setrec=ok open[||0] h hend qc:Cancel r' +
            'un2=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC DR")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DR")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TrySetRec(var P: Page "DRC DR")
    var
        Row: Record "DRC Row";
    begin
        Row.No := 7;
        P.SetRecord(Row);
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC DR")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DR")
    begin
        StateText := P.State();
    end;
}

codeunit 75808 "DRC T 75808"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_DR_vm_setrec()
    var
        P: Page "DRC DR";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TrySetRec(P) then Log.Add('setrec=ok') else Log.Add('setrec!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] setrec=ok run2! ans=Look' +
            'upOK InvalidFormHandle:A page with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC DR")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DR")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TrySetRec(var P: Page "DRC DR")
    var
        Row: Record "DRC Row";
    begin
        Row.No := 7;
        P.SetRecord(Row);
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC DR")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DR")
    begin
        StateText := P.State();
    end;
}

codeunit 75809 "DRC T 75809"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_CR_vr_setrec()
    var
        P: Page "DRC CR";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TrySetRec(P) then Log.Add('setrec=ok') else Log.Add('setrec!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] setrec=ok open[||0] h hend qc:OK run2=ok l' +
            'e=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC CR")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CR")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TrySetRec(var P: Page "DRC CR")
    var
        Row: Record "DRC Row";
    begin
        Row.No := 7;
        P.SetRecord(Row);
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC CR")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CR")
    begin
        StateText := P.State();
    end;
}

codeunit 75811 "DRC T 75811"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_CR_vm_setrec()
    var
        P: Page "DRC CR";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TrySetRec(P) then Log.Add('setrec=ok') else Log.Add('setrec!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] setrec=ok run2! ans=LookupOK' +
            ' InvalidFormHandle:A page with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC CR")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC CR")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TrySetRec(var P: Page "DRC CR")
    var
        Row: Record "DRC Row";
    begin
        Row.No := 7;
        P.SetRecord(Row);
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC CR")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC CR")
    begin
        StateText := P.State();
    end;
}

codeunit 75812 "DRC T 75812"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_L_vm_again()
    var
        P: Page "DRC L";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] run2! ans=LookupOK InvalidFo' +
            'rmHandle:A page with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC L")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC L")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC L")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC L")
    begin
        StateText := P.State();
    end;
}

codeunit 75813 "DRC T 75813"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_L_vr_again()
    var
        P: Page "DRC L";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] open[||0] h hend qc:OK run2=ok le=FormClos' +
            'eNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC L")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC L")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC L")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC L")
    begin
        StateText := P.State();
    end;
}

codeunit 75814 "DRC T 75814"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_D_vl_again()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.LookupMode(true);
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        P.LookupMode(true);
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h hend qc:LookupCancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] run2! ans=LookupOK' +
            ' InvalidFormHandle:A page with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75815 "DRC T 75815"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_D_pr_again()
    var
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        Answer := Action::LookupOK;
        if TryRun1() then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2() then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[||0] h hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. open[||0] h hend qc:Cancel run2=ok le=FormCloseNotAl' +
            'lowed:The page cannot be closed at this time. rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1()
    begin
        Page.Run(Page::"DRC D");
    end;

    [TryFunction]
    local procedure TryRun2()
    begin
        Page.Run(Page::"DRC D");
    end;
}

codeunit 75816 "DRC T 75816"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_D_pm_again()
    var
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        Answer := Action::LookupOK;
        if TryRun1() then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2() then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[||0] h hend qc:LookupCancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. open[||0] h hend qc:LookupCancel run2' +
            '=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1()
    begin
        Answer := Page.RunModal(Page::"DRC D");
    end;

    [TryFunction]
    local procedure TryRun2()
    begin
        Answer := Page.RunModal(Page::"DRC D");
    end;
}

codeunit 75817 "DRC T 75817"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_D_vr_closeaction_again()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:Cancel tclose=ok hend run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] open[||0] h qc:Cancel tclose' +
            '=ok hend run2=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;
}

codeunit 75818 "DRC T 75818"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_C_pr_again()
    var
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        Answer := Action::LookupOK;
        if TryRun1() then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2() then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[||0] h hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. open[||0] h hend qc:OK run2=ok le=FormCloseNotAllowed:Th' +
            'e page cannot be closed at this time. rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1()
    begin
        Page.Run(Page::"DRC C");
    end;

    [TryFunction]
    local procedure TryRun2()
    begin
        Page.Run(Page::"DRC C");
    end;
}

codeunit 75819 "DRC T 75819"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_2nd_C_pm_again()
    var
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        Answer := Action::LookupOK;
        if TryRun1() then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2() then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[||0] h hend qc:LookupCancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. open[||0] h hend qc:LookupCancel run2' +
            '=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1()
    begin
        Answer := Page.RunModal(Page::"DRC C");
    end;

    [TryFunction]
    local procedure TryRun2()
    begin
        Answer := Page.RunModal(Page::"DRC C");
    end;
}

codeunit 75826 "DRC T 75826"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_2nd_C_vr_closeaction_again()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open[hello||0] h qc:OK tclose=ok hend run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] open[||0] h qc:OK tclose=ok hend' +
            ' run2=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC C")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;
}

codeunit 75827 "DRC T 75827"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_le_D_vr_older()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        if not TryOlder() then Log.Add('older');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'older open[hello||0] h hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;

    [TryFunction]
    local procedure TryOlder()
    begin
        Error('older error');
    end;
}

codeunit 75828 "DRC T 75828"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_le_D_vr_older_allow()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        if not TryOlder() then Log.Add('older');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'older open[hello||0] h hend qc:Cancel close run1=ok le=Dialog:older error st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;

    [TryFunction]
    local procedure TryOlder()
    begin
        Error('older error');
    end;
}

codeunit 75834 "DRC T 75834"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_le_D_vr_older_close()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        if not TryOlder() then Log.Add('older');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'older open[hello||0] h qc:Cancel tclose=ok hend run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;

    [TryFunction]
    local procedure TryOlder()
    begin
        Error('older error');
    end;
}

codeunit 75835 "DRC T 75835"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_le_D_vr_older_2nd()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        if not TryOlder() then Log.Add('older');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'older open[hello||0] h hend qc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] open[||0] h hend qc:Cancel run2=' +
            'ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;

    [TryFunction]
    local procedure TryOlder()
    begin
        Error('older error');
    end;
}

codeunit 75836 "DRC T 75836"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_le_D_vm_older()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        if not TryOlder() then Log.Add('older');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'older open[hello||0] h hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;

    [TryFunction]
    local procedure TryOlder()
    begin
        Error('older error');
    end;
}

codeunit 75837 "DRC T 75837"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_le_D_vm_older_allow()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        if not TryOlder() then Log.Add('older');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'older open[hello||0] h hend qc:Cancel close run1=ok ans=Cancel le=Dialog:older error st=[hello||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;

    [TryFunction]
    local procedure TryOlder()
    begin
        Error('older error');
    end;
}

codeunit 75838 "DRC T 75838"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_le_D_vm_older_close()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        if not TryOlder() then Log.Add('older');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'older open[hello||0] h qc:Cancel tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75124 as it has alread' +
            'y been closed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;

    [TryFunction]
    local procedure TryOlder()
    begin
        Error('older error');
    end;
}

codeunit 75839 "DRC T 75839"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_le_D_vm_older_2nd()
    var
        P: Page "DRC D";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        if not TryOlder() then Log.Add('older');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'older open[hello||0] h hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] run2! ans=LookupOK' +
            ' InvalidFormHandle:A page with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC D")
    begin
        StateText := P.State();
    end;

    [TryFunction]
    local procedure TryOlder()
    begin
        Error('older error');
    end;
}

codeunit 75843 "DRC T 75843"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_le_C_vr_older()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        if not TryOlder() then Log.Add('older');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'older open[hello||0] h hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;

    [TryFunction]
    local procedure TryOlder()
    begin
        Error('older error');
    end;
}

codeunit 75862 "DRC T 75862"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_le_C_vr_older_allow()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        if not TryOlder() then Log.Add('older');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'older open[hello||0] h hend qc:OK close run1=ok le=Dialog:older error st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;

    [TryFunction]
    local procedure TryOlder()
    begin
        Error('older error');
    end;
}

codeunit 75863 "DRC T 75863"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_le_C_vr_older_close()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        if not TryOlder() then Log.Add('older');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'older open[hello||0] h qc:OK tclose=ok hend run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHPX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHPX(var P: TestPage "DRC C")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;

    [TryFunction]
    local procedure TryOlder()
    begin
        Error('older error');
    end;
}

codeunit 75864 "DRC T 75864"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_le_C_vr_older_2nd()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        if not TryOlder() then Log.Add('older');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'older open[hello||0] h hend qc:OK run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] open[||0] h hend qc:OK run2=ok le=Fo' +
            'rmCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;

    [TryFunction]
    local procedure TryOlder()
    begin
        Error('older error');
    end;
}

codeunit 75865 "DRC T 75865"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_le_C_vm_older()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        if not TryOlder() then Log.Add('older');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'older open[hello||0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;

    [TryFunction]
    local procedure TryOlder()
    begin
        Error('older error');
    end;
}

codeunit 75866 "DRC T 75866"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_le_C_vm_older_allow()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('-', false);
        ClearLastError();
        P.SetDetails('hello');
        if not TryOlder() then Log.Add('older');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'older open[hello||0] h hend qc:OK close run1=ok ans=OK le=Dialog:older error st=[hello||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;

    [TryFunction]
    local procedure TryOlder()
    begin
        Error('older error');
    end;
}

codeunit 75867 "DRC T 75867"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_le_C_vm_older_close()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        if not TryOlder() then Log.Add('older');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'older open[hello||0] h qc:OK tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 75127 as it has already be' +
            'en closed. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        if TryHMX(P) then Log.Add('tclose=ok') else Log.Add('tclose!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryHMX(var P: TestPage "DRC C")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;

    [TryFunction]
    local procedure TryOlder()
    begin
        Error('older error');
    end;
}

codeunit 75868 "DRC T 75868"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_le_C_vm_older_2nd()
    var
        P: Page "DRC C";
        Row: Record "DRC Row";
    begin
        Log.Reset('page', false);
        ClearLastError();
        P.SetDetails('hello');
        if not TryOlder() then Log.Add('older');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Answer := Action::LookupOK;
        if TryRun2(P) then
            Log.Add('run2=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run2!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'older open[hello||0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||1] run2! ans=LookupOK Inv' +
            'alidFormHandle:A page with the identical handle has previously been registered. st=[||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryRun2(var P: Page "DRC C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC C")
    begin
        StateText := P.State();
    end;

    [TryFunction]
    local procedure TryOlder()
    begin
        Error('older error');
    end;
}

codeunit 75875 "DRC T 75875"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_le_DX_vr_older()
    var
        P: Page "DRC DX";
        Row: Record "DRC Row";
    begin
        Log.Reset('ext', false);
        ClearLastError();
        P.SetDetails('hello');
        if not TryOlder() then Log.Add('older');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'older open[hello||0] h hend qc:Cancel extqc:Cancel run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC DX")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DX")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DX")
    begin
        StateText := P.State();
    end;

    [TryFunction]
    local procedure TryOlder()
    begin
        Error('older error');
    end;
}

codeunit 75876 "DRC T 75876"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_le_DX_vm_older()
    var
        P: Page "DRC DX";
        Row: Record "DRC Row";
    begin
        Log.Reset('ext', false);
        ClearLastError();
        P.SetDetails('hello');
        if not TryOlder() then Log.Add('older');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'older open[hello||0] h hend qc:Cancel extqc:Cancel run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||0] rows=' +
            '0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC DX")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DX")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DX")
    begin
        StateText := P.State();
    end;

    [TryFunction]
    local procedure TryOlder()
    begin
        Error('older error');
    end;
}

codeunit 75877 "DRC T 75877"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HP')]
    procedure A_le_DS_vr_older()
    var
        P: Page "DRC DS";
        Row: Record "DRC Row";
    begin
        Log.Reset('sub', false);
        ClearLastError();
        P.SetDetails('hello');
        if not TryOlder() then Log.Add('older');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'older open[hello||0] h hend qc:Cancel subqc:Yes run1=ok le=FormCloseNotAllowed:The page cannot be closed at this time. st=[||0] rows=0');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HP(var P: TestPage "DRC DS")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DS")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DS")
    begin
        StateText := P.State();
    end;

    [TryFunction]
    local procedure TryOlder()
    begin
        Error('older error');
    end;
}

codeunit 75878 "DRC T 75878"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "DRC Log";
        Answer: Action;
        StateText: Text;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('HM')]
    procedure A_le_DS_vm_older()
    var
        P: Page "DRC DS";
        Row: Record "DRC Row";
    begin
        Log.Reset('sub', false);
        ClearLastError();
        P.SetDetails('hello');
        if not TryOlder() then Log.Add('older');
        Answer := Action::LookupOK;
        if TryRun1(P) then
            Log.Add('run1=ok' + ' ans=' + Format(Answer) + ' le=' + GetLastErrorCode() + ':' + GetLastErrorText())
        else
            Log.Add('run1!' + ' ans=' + Format(Answer) + ' ' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryState(P) then Log.Add('st=' + StateText) else Log.Add('state!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('rows=' + Format(Row.Count()));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'older open[hello||0] h hend qc:Cancel subqc:Yes run1=ok ans=None le=FormCloseNotAllowed:The page cannot be closed at this time. st=[hello||0] rows=0');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "DRC DS")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;


    [TryFunction]
    local procedure TryRun1(var P: Page "DRC DS")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "DRC DS")
    begin
        StateText := P.State();
    end;

    [TryFunction]
    local procedure TryOlder()
    begin
        Error('older error');
    end;
}
