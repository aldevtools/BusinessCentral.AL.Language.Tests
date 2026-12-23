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

codeunit 96016 "DRC Log"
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

table 96017 "DRC Row"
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

page 96018 "DRC D"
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

page 96019 "DRC C"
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

page 96020 "DRC L"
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

page 96021 "DRC F"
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

page 96022 "DRC DX"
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

pageextension 96023 "DRC DX Ext" extends "DRC DX"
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

page 96024 "DRC CX"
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

pageextension 96025 "DRC CX Ext" extends "DRC CX"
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

page 96026 "DRC DS"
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

codeunit 96027 "DRC DS Sub"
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

page 96029 "DRC CS"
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

codeunit 96030 "DRC CS Sub"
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

page 96031 "DRC DR"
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

page 96032 "DRC CR"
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

codeunit 96033 "DRC T 96033"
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

codeunit 96034 "DRC T 96034"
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

codeunit 96035 "DRC T 96035"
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

codeunit 96037 "DRC T 96037"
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

codeunit 96038 "DRC T 96038"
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

codeunit 96039 "DRC T 96039"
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

codeunit 96040 "DRC T 96040"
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

codeunit 96041 "DRC T 96041"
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

codeunit 96042 "DRC T 96042"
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

codeunit 96043 "DRC T 96043"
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

codeunit 96044 "DRC T 96044"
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

codeunit 96045 "DRC T 96045"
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

codeunit 96046 "DRC T 96046"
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

codeunit 96063 "DRC T 96063"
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

codeunit 96064 "DRC T 96064"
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

codeunit 96065 "DRC T 96065"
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

codeunit 96066 "DRC T 96066"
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

codeunit 96067 "DRC T 96067"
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

codeunit 96068 "DRC T 96068"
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

codeunit 96069 "DRC T 96069"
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

codeunit 96070 "DRC T 96070"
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

codeunit 96074 "DRC T 96074"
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

codeunit 96075 "DRC T 96075"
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

codeunit 96076 "DRC T 96076"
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

codeunit 96077 "DRC T 96077"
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

codeunit 96078 "DRC T 96078"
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

codeunit 96079 "DRC T 96079"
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

codeunit 96083 "DRC T 96083"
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

codeunit 96084 "DRC T 96084"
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

codeunit 96085 "DRC T 96085"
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

codeunit 96086 "DRC T 96086"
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

codeunit 96087 "DRC T 96087"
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
            'open[hello||0] h qc:Cancel tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50100 as it has already been' +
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

codeunit 96088 "DRC T 96088"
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
            'ould not close the page 50100 as it has already been closed. st=[||0] rows=0');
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

codeunit 96089 "DRC T 96089"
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
            'open[hello||0] h qc:OK ok=ok qc:Cancel tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50100 as it has ' +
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

codeunit 96090 "DRC T 96090"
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

codeunit 96091 "DRC T 96091"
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

codeunit 96092 "DRC T 96092"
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

codeunit 96093 "DRC T 96093"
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

codeunit 96094 "DRC T 96094"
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

codeunit 96095 "DRC T 96095"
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

codeunit 96096 "DRC T 96096"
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

codeunit 96097 "DRC T 96097"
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

codeunit 96098 "DRC T 96098"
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

codeunit 96099 "DRC T 96099"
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

codeunit 96102 "DRC T 96102"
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

codeunit 96103 "DRC T 96103"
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
            'open[hello||0] h qc:OK tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50101 as it has already been clo' +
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

codeunit 96104 "DRC T 96104"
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
            ' not close the page 50101 as it has already been closed. st=[||0] rows=0');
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

codeunit 96105 "DRC T 96105"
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
            'open[hello||0] h qc:OK ok=ok qc:OK tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50101 as it has alre' +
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

codeunit 96106 "DRC T 96106"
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

codeunit 96107 "DRC T 96107"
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

codeunit 96108 "DRC T 96108"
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

codeunit 96109 "DRC T 96109"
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
            'open[||0] h qc:LookupCancel tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50100 as it has already bee' +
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

codeunit 96110 "DRC T 96110"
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

codeunit 96111 "DRC T 96111"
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

codeunit 96112 "DRC T 96112"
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

codeunit 96113 "DRC T 96113"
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
            'open[hello||0] h qc:OK tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50102 as it has already been clo' +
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

codeunit 96114 "DRC T 96114"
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

codeunit 96115 "DRC T 96115"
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

codeunit 96116 "DRC T 96116"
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
            'open[hello||0] h qc:LookupCancel tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50100 as it has alread' +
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

codeunit 96117 "DRC T 96117"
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

codeunit 96118 "DRC T 96118"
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

codeunit 96119 "DRC T 96119"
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
            'open[hello||0] h qc:LookupCancel tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50101 as it has alread' +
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

codeunit 96124 "DRC T 96124"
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

codeunit 96125 "DRC T 96125"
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

codeunit 96126 "DRC T 96126"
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
            'open[hello||0] h qc:LookupCancel tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50102 as it has alread' +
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

codeunit 96127 "DRC T 96127"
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

codeunit 96128 "DRC T 96128"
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

codeunit 96129 "DRC T 96129"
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

codeunit 96130 "DRC T 96130"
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

codeunit 96148 "DRC T 96148"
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

codeunit 96149 "DRC T 96149"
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

codeunit 96150 "DRC T 96150"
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
            'open[hello||0] h qc:Cancel extqc:Cancel tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50104 as it has' +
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

codeunit 96151 "DRC T 96151"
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
            'open[hello||0] h qc:Cancel extqc:Cancel close tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50104 as ' +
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

codeunit 96152 "DRC T 96152"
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

codeunit 96153 "DRC T 96153"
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

codeunit 96154 "DRC T 96154"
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

codeunit 96155 "DRC T 96155"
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

codeunit 96156 "DRC T 96156"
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

codeunit 96157 "DRC T 96157"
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

codeunit 96158 "DRC T 96158"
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

codeunit 96159 "DRC T 96159"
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
            'open[hello||0] h qc:Cancel subqc:Yes tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50106 as it has al' +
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

codeunit 96161 "DRC T 96161"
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
            'open[hello||0] h qc:Cancel subqc:Yes close tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50106 as it ' +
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

codeunit 96166 "DRC T 96166"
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

codeunit 96167 "DRC T 96167"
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

codeunit 96168 "DRC T 96168"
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

codeunit 96169 "DRC T 96169"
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

codeunit 96170 "DRC T 96170"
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

codeunit 96209 "DRC T 96209"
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

codeunit 96234 "DRC T 96234"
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

codeunit 96239 "DRC T 96239"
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
            'open[hello||0] h qc:OK extqc:OK tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50105 as it has already' +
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

codeunit 96241 "DRC T 96241"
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
            'open[hello||0] h qc:OK extqc:OK close tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50105 as it has a' +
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

codeunit 96242 "DRC T 96242"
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

codeunit 96250 "DRC T 96250"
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

codeunit 96251 "DRC T 96251"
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

codeunit 96252 "DRC T 96252"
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

codeunit 96253 "DRC T 96253"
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

codeunit 96254 "DRC T 96254"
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

codeunit 96255 "DRC T 96255"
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

codeunit 96256 "DRC T 96256"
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
            'open[hello||0] h qc:OK subqc:Yes tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50107 as it has alread' +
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

codeunit 96257 "DRC T 96257"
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
            'open[hello||0] h qc:OK subqc:Yes close tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50107 as it has ' +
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

codeunit 96258 "DRC T 96258"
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

codeunit 96259 "DRC T 96259"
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

codeunit 96261 "DRC T 96261"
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

codeunit 96263 "DRC T 96263"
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

codeunit 96264 "DRC T 96264"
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
            'open[hello||0] h qc:Cancel close tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50100 as it has alread' +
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

codeunit 96265 "DRC T 96265"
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

codeunit 96266 "DRC T 96266"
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
            'open[hello||0] h qc:OK close tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50101 as it has already be' +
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

codeunit 96267 "DRC T 96267"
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

codeunit 96268 "DRC T 96268"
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

codeunit 96269 "DRC T 96269"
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

codeunit 96270 "DRC T 96270"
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

codeunit 96271 "DRC T 96271"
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

codeunit 96272 "DRC T 96272"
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

codeunit 96273 "DRC T 96273"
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

codeunit 96274 "DRC T 96274"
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

codeunit 96275 "DRC T 96275"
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

codeunit 96276 "DRC T 96276"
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

codeunit 96277 "DRC T 96277"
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

codeunit 96278 "DRC T 96278"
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

codeunit 96279 "DRC T 96279"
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

codeunit 96281 "DRC T 96281"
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

codeunit 96284 "DRC T 96284"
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

codeunit 96285 "DRC T 96285"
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

codeunit 96286 "DRC T 96286"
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

codeunit 96287 "DRC T 96287"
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
            'open[hello||0] h qc:Cancel tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50108 as it has already been' +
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

codeunit 96288 "DRC T 96288"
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

codeunit 96289 "DRC T 96289"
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

codeunit 96297 "DRC T 96297"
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

codeunit 96299 "DRC T 96299"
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
            'open[hello||0] h qc:OK tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50109 as it has already been clo' +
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

codeunit 96303 "DRC T 96303"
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

codeunit 96304 "DRC T 96304"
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

codeunit 96308 "DRC T 96308"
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

codeunit 96309 "DRC T 96309"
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

codeunit 96311 "DRC T 96311"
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

codeunit 96312 "DRC T 96312"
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

codeunit 96313 "DRC T 96313"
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

codeunit 96314 "DRC T 96314"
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

codeunit 96318 "DRC T 96318"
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

codeunit 96319 "DRC T 96319"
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

codeunit 96328 "DRC T 96328"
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

codeunit 96329 "DRC T 96329"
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

codeunit 96330 "DRC T 96330"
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

codeunit 96331 "DRC T 96331"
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

codeunit 96332 "DRC T 96332"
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

codeunit 96333 "DRC T 96333"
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

codeunit 96334 "DRC T 96334"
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

codeunit 96335 "DRC T 96335"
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

codeunit 96336 "DRC T 96336"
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

codeunit 96337 "DRC T 96337"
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

codeunit 96338 "DRC T 96338"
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

codeunit 96339 "DRC T 96339"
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

codeunit 96341 "DRC T 96341"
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

codeunit 96342 "DRC T 96342"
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

codeunit 96343 "DRC T 96343"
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

codeunit 96344 "DRC T 96344"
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

codeunit 96345 "DRC T 96345"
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

codeunit 96346 "DRC T 96346"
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

codeunit 96347 "DRC T 96347"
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

codeunit 96348 "DRC T 96348"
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

codeunit 96349 "DRC T 96349"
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

codeunit 96375 "DRC T 96375"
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

codeunit 96376 "DRC T 96376"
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

codeunit 96377 "DRC T 96377"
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

codeunit 96378 "DRC T 96378"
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

codeunit 96379 "DRC T 96379"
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

codeunit 96384 "DRC T 96384"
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

codeunit 96393 "DRC T 96393"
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

codeunit 96394 "DRC T 96394"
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

codeunit 96396 "DRC T 96396"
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

codeunit 96397 "DRC T 96397"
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

codeunit 96398 "DRC T 96398"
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

codeunit 96399 "DRC T 96399"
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

codeunit 96400 "DRC T 96400"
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

codeunit 96404 "DRC T 96404"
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

codeunit 96406 "DRC T 96406"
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

codeunit 96412 "DRC T 96412"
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

codeunit 96413 "DRC T 96413"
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

codeunit 96414 "DRC T 96414"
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

codeunit 96415 "DRC T 96415"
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

codeunit 96416 "DRC T 96416"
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

codeunit 96417 "DRC T 96417"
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

codeunit 96418 "DRC T 96418"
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

codeunit 96419 "DRC T 96419"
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

codeunit 96423 "DRC T 96423"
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

codeunit 96424 "DRC T 96424"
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

codeunit 96425 "DRC T 96425"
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

codeunit 96426 "DRC T 96426"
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

codeunit 96427 "DRC T 96427"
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

codeunit 96428 "DRC T 96428"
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

codeunit 96429 "DRC T 96429"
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

codeunit 96437 "DRC T 96437"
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
            'older open[hello||0] h qc:Cancel tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50100 as it has alread' +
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

codeunit 96446 "DRC T 96446"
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

codeunit 96447 "DRC T 96447"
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

codeunit 96448 "DRC T 96448"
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

codeunit 96449 "DRC T 96449"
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

codeunit 96454 "DRC T 96454"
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

codeunit 96459 "DRC T 96459"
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

codeunit 96461 "DRC T 96461"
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

codeunit 96462 "DRC T 96462"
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
            'older open[hello||0] h qc:OK tclose=ok hend run1! ans=LookupOK TestCodeUnit:The RunModal procedure could not close the page 50101 as it has already be' +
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

codeunit 96463 "DRC T 96463"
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

codeunit 96464 "DRC T 96464"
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

codeunit 96465 "DRC T 96465"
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

codeunit 96466 "DRC T 96466"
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

codeunit 96467 "DRC T 96467"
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
