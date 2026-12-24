// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-run--method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
//
// Probe: written against BC 27.5, 28.5 and 29.0; values measured on 28.5. A generated matrix: one test per cell,
// each asserting the whole event log of the cell.
// Topic: what a Page variable holds after a run, a refused close, or TestPage.Close() in a handler. Runs, next uses, rows, properties.
// BC versions: 27, 28, 29
// local object: the pages, their triggers and the log are the thing under test (standing rule 2).
// singleinstance-shared-on-purpose: every test resets all fields of the log before it uses it.

codeunit 76676 "PVR Log"
{
    SingleInstance = true;

    var
        Trace: Text;
        Refuser: Text;

    procedure Reset(NewRefuser: Text)
    begin
        Trace := '';
        Refuser := NewRefuser;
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

    // True when this participant refuses the close.
    procedure Refuses(Who: Text): Boolean
    begin
        exit(Refuser = Who);
    end;

    // The result of a call: its error when it raised, else ok.
    procedure Result(Name: Text; Succeeded: Boolean)
    begin
        if Succeeded then
            Add(Name + '=ok')
        else
            Add(Name + '!' + GetLastErrorCode() + ':' + GetLastErrorText());
    end;
}

codeunit 76677 "PVR Held"
{
    var
        Kept: Integer;

    procedure Put(NewKept: Integer)
    begin
        Kept := NewKept;
    end;

    procedure Get(): Integer
    begin
        exit(Kept);
    end;
}

table 76679 "PVR Row"
{
    fields
    {
        field(1; No; Integer) { }
        field(2; Note; Text[30]) { }
    }
    keys
    {
        key(PK; No) { Clustered = true; }
    }
}

page 76680 "PVR D"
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
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State());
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
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVR Log";
        Details: Text;
        Counter: Integer;
}

page 76688 "PVR DX"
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
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State());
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
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVR Log";
        Details: Text;
        Counter: Integer;
}

pageextension 76730 "PVR DX Ext" extends "PVR DX"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVR Log";
    begin
        Log.Add('extqc:' + Format(CloseAction));
        exit(not Log.Refuses('ext'));
    end;
}

page 76793 "PVR DS"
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
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State());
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
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVR Log";
        Details: Text;
        Counter: Integer;
}

codeunit 76794 "PVR DS Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"PVR DS", 'OnQueryClosePageEvent', '', false, false)]
    local procedure OnQC(var AllowClose: Boolean)
    var
        Log: Codeunit "PVR Log";
    begin
        Log.Add('subqc:' + Format(AllowClose));
        if Log.Refuses('sub') then
            AllowClose := false;
    end;
}

page 76795 "PVR C"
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
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State());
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
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVR Log";
        Details: Text;
        Counter: Integer;
}

page 76796 "PVR CX"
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
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State());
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
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVR Log";
        Details: Text;
        Counter: Integer;
}

pageextension 76797 "PVR CX Ext" extends "PVR CX"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVR Log";
    begin
        Log.Add('extqc:' + Format(CloseAction));
        exit(not Log.Refuses('ext'));
    end;
}

page 76798 "PVR CS"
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
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State());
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
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVR Log";
        Details: Text;
        Counter: Integer;
}

codeunit 76799 "PVR CS Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"PVR CS", 'OnQueryClosePageEvent', '', false, false)]
    local procedure OnQC(var AllowClose: Boolean)
    var
        Log: Codeunit "PVR Log";
    begin
        Log.Add('subqc:' + Format(AllowClose));
        if Log.Refuses('sub') then
            AllowClose := false;
    end;
}

page 76806 "PVR L"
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
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State());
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
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVR Log";
        Details: Text;
        Counter: Integer;
}

page 76807 "PVR LX"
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
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State());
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
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVR Log";
        Details: Text;
        Counter: Integer;
}

pageextension 76808 "PVR LX Ext" extends "PVR LX"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVR Log";
    begin
        Log.Add('extqc:' + Format(CloseAction));
        exit(not Log.Refuses('ext'));
    end;
}

page 76809 "PVR LS"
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
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State());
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
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVR Log";
        Details: Text;
        Counter: Integer;
}

codeunit 76825 "PVR LS Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"PVR LS", 'OnQueryClosePageEvent', '', false, false)]
    local procedure OnQC(var AllowClose: Boolean)
    var
        Log: Codeunit "PVR Log";
    begin
        Log.Add('subqc:' + Format(AllowClose));
        if Log.Refuses('sub') then
            AllowClose := false;
    end;
}

page 76826 "PVR F"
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
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State());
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
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVR Log";
        Details: Text;
        Counter: Integer;
}

page 76827 "PVR FX"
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
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State());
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
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVR Log";
        Details: Text;
        Counter: Integer;
}

pageextension 76828 "PVR FX Ext" extends "PVR FX"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVR Log";
    begin
        Log.Add('extqc:' + Format(CloseAction));
        exit(not Log.Refuses('ext'));
    end;
}

page 76829 "PVR FS"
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
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State());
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
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVR Log";
        Details: Text;
        Counter: Integer;
}

codeunit 76834 "PVR FS Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"PVR FS", 'OnQueryClosePageEvent', '', false, false)]
    local procedure OnQC(var AllowClose: Boolean)
    var
        Log: Codeunit "PVR Log";
    begin
        Log.Add('subqc:' + Format(AllowClose));
        if Log.Refuses('sub') then
            AllowClose := false;
    end;
}

page 76835 "PVR DR"
{
    PageType = StandardDialog;
    SourceTable = "PVR Row";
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
            field(RowNote; Rec.Note)
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State() + 'r' + Format(Rec.No) + '{' + Rec.GetFilters() + '}');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('mod' + Format(Rec.No) + ':' + Rec.Note);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('ins' + Format(Rec.No) + ':' + Rec.Note);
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
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVR Log";
        Details: Text;
        Counter: Integer;
}

page 76836 "PVR CR"
{
    PageType = Card;
    SourceTable = "PVR Row";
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
            field(RowNote; Rec.Note)
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State() + 'r' + Format(Rec.No) + '{' + Rec.GetFilters() + '}');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('mod' + Format(Rec.No) + ':' + Rec.Note);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('ins' + Format(Rec.No) + ':' + Rec.Note);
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
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVR Log";
        Details: Text;
        Counter: Integer;
}

page 76837 "PVR LR"
{
    PageType = List;
    SourceTable = "PVR Row";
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
            field(RowNote; Rec.Note)
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State() + 'r' + Format(Rec.No) + '{' + Rec.GetFilters() + '}');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('mod' + Format(Rec.No) + ':' + Rec.Note);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('ins' + Format(Rec.No) + ':' + Rec.Note);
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
        exit('[' + Details + '|' + Format(Counter) + ']');
    end;

    var
        Log: Codeunit "PVR Log";
        Details: Text;
        Counter: Integer;
}

page 76838 "PVR CT"
{
    PageType = Card;
    SourceTable = "PVR Row";
    SourceTableTemporary = true;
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
            field(RowNote; Rec.Note)
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State() + 'r' + Format(Rec.No) + '{' + Rec.GetFilters() + '}');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('mod' + Format(Rec.No) + ':' + Rec.Note);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('ins' + Format(Rec.No) + ':' + Rec.Note);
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
        Rec.No := 5;
        Rec.Insert();
    end;

    procedure State(): Text
    begin
        exit('[' + Details + '|' + Format(Counter) + '|' + Format(Rec.No) + '|' + Format(Rec.Count()) + ']');
    end;

    var
        Log: Codeunit "PVR Log";
        Details: Text;
        Counter: Integer;
}

page 76839 "PVR CG"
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
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open' + State());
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
        ADate := 20260102D;
        ATime := 101112T;
        ADateTime := CreateDateTime(20260102D, 101112T);
        AGuid := '{11111111-2222-3333-4444-555555555555}';
        ADuration := 5000;
        ARow.No := 4;
        AnArray[2] := 6;
        ACodeunit.Put(8);
        AVariant := 9;
        AJson.Add('k', 1);
    end;

    procedure State(): Text
    begin
        exit('[' + Details + '|' + Format(ADate <> 0D) + '|' + Format(ATime <> 0T) + '|' + Format(ADateTime <> 0DT) + '|' +
            Format(IsNullGuid(AGuid)) + '|' + Format(ADuration <> 0) + '|' + Format(ARow.No) + '|' + Format(AnArray[2]) + '|' +
            Format(ACodeunit.Get()) + '|' + Format(AVariant.IsInteger()) + '|' + Format(AJson.Contains('k')) + ']');
    end;

    var
        Log: Codeunit "PVR Log";
        Details: Text;
        Counter: Integer;
        ADate: Date;
        ATime: Time;
        ADateTime: DateTime;
        AGuid: Guid;
        ADuration: Duration;
        ARow: Record "PVR Row";
        AnArray: array[2] of Integer;
        ACodeunit: Codeunit "PVR Held";
        AVariant: Variant;
        AJson: JsonObject;
}

codeunit 76861 "PVR T D"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PVR Log";
        Answer: Action;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('RunClose')]
    procedure R3_one_D_vk_close_r()
    var
        P: Page "PVR D";
    begin
        Log.Reset('page');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.LookupMode(true);
        Log.Result('run1', TryRun(P));
        Log.Add('le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h qc:LookupCancel close=ok hle=FormCloseNotAllowed hend run1=ok le=FormCloseNotAllowed init [|0] state=ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalNone')]
    procedure R3_one_D_vl_none_a()
    var
        P: Page "PVR D";
    begin
        Log.Reset('-');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.LookupMode(true);
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h hend qc:LookupCancel close run1=ok ans=LookupCancel le= [hello|0] state=ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalNone,RunNone')]
    procedure R3_next_D_vm_none_r_vr()
    var
        P: Page "PVR D";
        Fresh: Page "PVR D";
    begin
        Log.Reset('page');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRun(P));
        Log.Add('le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        // run2 stops before BC calls the page handler, and BC fails a test whose listed handler does not run: a second page variable opens the page.
        Fresh.Run();
        Observer.Expect('log',
            'init open[hello|0] h hend qc:Cancel run1=ok ans=None le=FormCloseNotAllowed [hello|1] state=ok run2!InvalidFormHandle:A page with the identical handle' +
            ' has previously been registered. le=InvalidFormHandle init [|0] state=ok');
        Observer.Verify();
    end;

    [PageHandler]
    procedure RunNone(var P: TestPage "PVR D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunClose(var P: TestPage "PVR D")
    begin
        Log.Add('h');
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalNone(var P: TestPage "PVR D")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalClose(var P: TestPage "PVR D")
    begin
        Log.Add('h');
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunOk(var P: TestPage "PVR D")
    begin
        Log.Add('h');
        Log.Result('ok', TryOk(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunCancel(var P: TestPage "PVR D")
    begin
        Log.Add('h');
        Log.Result('cancel', TryCancel(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunCloseThenRunNone(var P: TestPage "PVR D")
    begin
        RunNo += 1;
        if RunNo = 1 then
            RunClose(P)
        else
            RunNone(P);
    end;

    [ModalPageHandler]
    procedure ModalCloseThenModalNone(var P: TestPage "PVR D")
    begin
        RunNo += 1;
        if RunNo = 1 then
            ModalClose(P)
        else
            ModalNone(P);
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVR D")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "PVR D")
    begin
        Log.Add(P.State());
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "PVR D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRunModal(var P: Page "PVR D")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryStaticRun()
    begin
        Page.Run(Page::"PVR D");
    end;

    [TryFunction]
    local procedure TryStaticRunModal()
    begin
        Answer := Page.RunModal(Page::"PVR D");
    end;

    [TryFunction]
    local procedure TryOk(var P: TestPage "PVR D")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel(var P: TestPage "PVR D")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryVarClose(var P: Page "PVR D")
    begin
        P.Close();
    end;

    [ModalPageHandler]
    procedure ModalOk(var P: TestPage "PVR D")
    begin
        Log.Add('h');
        Log.Result('ok', TryOk(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalCancel(var P: TestPage "PVR D")
    begin
        Log.Add('h');
        Log.Result('cancel', TryCancel(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;
}

codeunit 76877 "PVR T C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PVR Log";
        Answer: Action;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('RunNone')]
    procedure R3_one_C_vr_none_a()
    var
        P: Page "PVR C";
    begin
        Log.Reset('-');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRun(P));
        Log.Add('le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h hend qc:OK close run1=ok le= init [|0] state=ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunNone')]
    procedure R3_one_C_vk_none_r()
    var
        P: Page "PVR C";
    begin
        Log.Reset('page');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.LookupMode(true);
        Log.Result('run1', TryRun(P));
        Log.Add('le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h hend qc:LookupCancel run1=ok le=FormCloseNotAllowed init [|0] state=ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalNone')]
    procedure R3_one_C_vm_none_a()
    var
        P: Page "PVR C";
    begin
        Log.Reset('-');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h hend qc:OK close run1=ok ans=OK le= [hello|0] state=ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalClose')]
    procedure R3_one_C_vl_close_a()
    var
        P: Page "PVR C";
    begin
        Log.Reset('-');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.LookupMode(true);
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h qc:LookupCancel close close=ok hle= hend run1!TestCodeUnit:The RunModal procedure could not close the page 76795 as it has alread' +
            'y been closed. ans=LookupOK le=TestCodeUnit init [|0] state=ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunClose,ModalNone')]
    procedure R3_next_C_vk_close_r_vm()
    var
        P: Page "PVR C";
    begin
        Log.Reset('page');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.LookupMode(true);
        Log.Result('run1', TryRun(P));
        Log.Add('le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h qc:LookupCancel close=ok hle=FormCloseNotAllowed hend run1=ok le=FormCloseNotAllowed init [|0] state=ok open[|0] h hend qc:OK run' +
            '2=ok ans=None le=FormCloseNotAllowed [|1] state=ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalNone')]
    procedure R3_next_C_vm_none_a_vm()
    var
        P: Page "PVR C";
    begin
        Log.Reset('-');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h hend qc:OK close run1=ok ans=OK le= [hello|0] state=ok open[hello|0] h hend qc:OK close run2=ok ans=OK le= [hello|0] state=ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCloseThenModalNone')]
    procedure R3_next_C_vm_close_a_vm()
    var
        P: Page "PVR C";
    begin
        RunNo := 0;
        Log.Reset('-');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h qc:OK close close=ok hle= hend run1!TestCodeUnit:The RunModal procedure could not close the page 76795 as it has already been clo' +
            'sed. ans=LookupOK le=TestCodeUnit init [|0] state=ok open[|0] h hend qc:OK close run2=ok ans=OK le=TestCodeUnit [|0] state=ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalNone')]
    procedure R3_use_C_vm_none_r_then_clear_vm()
    var
        P: Page "PVR C";
    begin
        Log.Reset('page');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Clear(P);
        Log.Add('cleared');
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed qc:OK cleared init [|0] state=ok open[|0] h hend qc:OK run2=ok ans=None le=For' +
            'mCloseNotAllowed [|1] state=ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunClose')]
    procedure R3_prop_C_vk_close_r_setprop_then_getprop()
    var
        P: Page "PVR C";
    begin
        Log.Reset('page');
        ClearLastError();
        P.SetDetails('hello');
        P.Caption := 'capset';
        P.Editable(false);
        Answer := Action::LookupOK;
        P.LookupMode(true);
        Log.Result('run1', TryRun(P));
        Log.Add('le=' + GetLastErrorCode());
        Log.Add('cap=' + P.Caption() + '|ed=' + Format(P.Editable()) + '|oid=' + P.ObjectId(false));
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h qc:LookupCancel close=ok hle=FormCloseNotAllowed hend run1=ok le=FormCloseNotAllowed init cap=PVR C|ed=Yes|oid=Page 76795 [|0] st' +
            'ate=ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalNone')]
    procedure R3_prop_C_vm_none_a_setprop_then_getprop()
    var
        P: Page "PVR C";
    begin
        Log.Reset('-');
        ClearLastError();
        P.SetDetails('hello');
        P.Caption := 'capset';
        P.Editable(false);
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Add('cap=' + P.Caption() + '|ed=' + Format(P.Editable()) + '|oid=' + P.ObjectId(false));
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h hend qc:OK close run1=ok ans=OK le= cap=capset|ed=No|oid=Page 76795 [hello|0] state=ok');
        Observer.Verify();
    end;

    [PageHandler]
    procedure RunNone(var P: TestPage "PVR C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunClose(var P: TestPage "PVR C")
    begin
        Log.Add('h');
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalNone(var P: TestPage "PVR C")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalClose(var P: TestPage "PVR C")
    begin
        Log.Add('h');
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunOk(var P: TestPage "PVR C")
    begin
        Log.Add('h');
        Log.Result('ok', TryOk(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunCancel(var P: TestPage "PVR C")
    begin
        Log.Add('h');
        Log.Result('cancel', TryCancel(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunCloseThenRunNone(var P: TestPage "PVR C")
    begin
        RunNo += 1;
        if RunNo = 1 then
            RunClose(P)
        else
            RunNone(P);
    end;

    [ModalPageHandler]
    procedure ModalCloseThenModalNone(var P: TestPage "PVR C")
    begin
        RunNo += 1;
        if RunNo = 1 then
            ModalClose(P)
        else
            ModalNone(P);
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVR C")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "PVR C")
    begin
        Log.Add(P.State());
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "PVR C")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRunModal(var P: Page "PVR C")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryStaticRun()
    begin
        Page.Run(Page::"PVR C");
    end;

    [TryFunction]
    local procedure TryStaticRunModal()
    begin
        Answer := Page.RunModal(Page::"PVR C");
    end;

    [TryFunction]
    local procedure TryOk(var P: TestPage "PVR C")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel(var P: TestPage "PVR C")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryVarClose(var P: Page "PVR C")
    begin
        P.Close();
    end;

    [ModalPageHandler]
    procedure ModalOk(var P: TestPage "PVR C")
    begin
        Log.Add('h');
        Log.Result('ok', TryOk(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalCancel(var P: TestPage "PVR C")
    begin
        Log.Add('h');
        Log.Result('cancel', TryCancel(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;
}

codeunit 76878 "PVR T L"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PVR Log";
        Answer: Action;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('RunClose')]
    procedure R3_one_L_vr_close_a()
    var
        P: Page "PVR L";
    begin
        Log.Reset('-');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRun(P));
        Log.Add('le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h qc:OK close close=ok hle= hend run1=ok le= init [|0] state=ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalNone')]
    procedure R3_one_L_vm_none_a()
    var
        P: Page "PVR L";
    begin
        Log.Reset('-');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h hend qc:OK close run1=ok ans=OK le= [hello|0] state=ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalClose')]
    procedure R3_one_L_vm_close_a()
    var
        P: Page "PVR L";
    begin
        Log.Reset('-');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h qc:OK close close=ok hle= hend run1!TestCodeUnit:The RunModal procedure could not close the page 76806 as it has already been clo' +
            'sed. ans=LookupOK le=TestCodeUnit init [|0] state=ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalNone')]
    procedure R3_next_L_vm_none_r_vm()
    var
        P: Page "PVR L";
    begin
        Log.Reset('page');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed [hello|1] state=ok run2!InvalidFormHandle:A page with the identical handle has' +
            ' previously been registered. ans=LookupOK le=InvalidFormHandle init [|0] state=ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalNone')]
    procedure R3_next_L_vm_none_a_vm()
    var
        P: Page "PVR L";
    begin
        Log.Reset('-');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h hend qc:OK close run1=ok ans=OK le= [hello|0] state=ok open[hello|0] h hend qc:OK close run2=ok ans=OK le= [hello|0] state=ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalNone,RunNone')]
    procedure R3_next_L_vl_none_a_vr()
    var
        P: Page "PVR L";
    begin
        Log.Reset('-');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        P.LookupMode(true);
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRun(P));
        Log.Add('le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h hend qc:LookupCancel close run1=ok ans=LookupCancel le= [hello|0] state=ok open[hello|0] h hend qc:LookupCancel close run2=ok le=' +
            ' init [|0] state=ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalNone')]
    procedure R3_use_L_vm_none_r_then_close_vm()
    var
        P: Page "PVR L";
    begin
        Log.Reset('page');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('vclose', TryVarClose(P));
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed qc:OK vclose=ok [hello|2] state=ok run2!InvalidFormHandle:A page with the iden' +
            'tical handle has previously been registered. ans=LookupOK le=InvalidFormHandle init [|0] state=ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalClose')]
    procedure R3_prop_L_vm_close_a_setprop_then_getprop()
    var
        P: Page "PVR L";
    begin
        Log.Reset('-');
        ClearLastError();
        P.SetDetails('hello');
        P.Caption := 'capset';
        P.Editable(false);
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Add('cap=' + P.Caption() + '|ed=' + Format(P.Editable()) + '|oid=' + P.ObjectId(false));
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h qc:OK close close=ok hle= hend run1!TestCodeUnit:The RunModal procedure could not close the page 76806 as it has already been clo' +
            'sed. ans=LookupOK le=TestCodeUnit init cap=PVR L|ed=Yes|oid=Page 76806 [|0] state=ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalNone')]
    procedure R3_prop_L_vl_none_a_setprop_then_getprop()
    var
        P: Page "PVR L";
    begin
        Log.Reset('-');
        ClearLastError();
        P.SetDetails('hello');
        P.Caption := 'capset';
        P.Editable(false);
        Answer := Action::LookupOK;
        P.LookupMode(true);
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Add('cap=' + P.Caption() + '|ed=' + Format(P.Editable()) + '|oid=' + P.ObjectId(false));
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h hend qc:LookupCancel close run1=ok ans=LookupCancel le= cap=capset|ed=No|oid=Page 76806 [hello|0] state=ok');
        Observer.Verify();
    end;

    [PageHandler]
    procedure RunNone(var P: TestPage "PVR L")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunClose(var P: TestPage "PVR L")
    begin
        Log.Add('h');
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalNone(var P: TestPage "PVR L")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalClose(var P: TestPage "PVR L")
    begin
        Log.Add('h');
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunOk(var P: TestPage "PVR L")
    begin
        Log.Add('h');
        Log.Result('ok', TryOk(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunCancel(var P: TestPage "PVR L")
    begin
        Log.Add('h');
        Log.Result('cancel', TryCancel(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunCloseThenRunNone(var P: TestPage "PVR L")
    begin
        RunNo += 1;
        if RunNo = 1 then
            RunClose(P)
        else
            RunNone(P);
    end;

    [ModalPageHandler]
    procedure ModalCloseThenModalNone(var P: TestPage "PVR L")
    begin
        RunNo += 1;
        if RunNo = 1 then
            ModalClose(P)
        else
            ModalNone(P);
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVR L")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "PVR L")
    begin
        Log.Add(P.State());
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "PVR L")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRunModal(var P: Page "PVR L")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryStaticRun()
    begin
        Page.Run(Page::"PVR L");
    end;

    [TryFunction]
    local procedure TryStaticRunModal()
    begin
        Answer := Page.RunModal(Page::"PVR L");
    end;

    [TryFunction]
    local procedure TryOk(var P: TestPage "PVR L")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel(var P: TestPage "PVR L")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryVarClose(var P: Page "PVR L")
    begin
        P.Close();
    end;

    [ModalPageHandler]
    procedure ModalOk(var P: TestPage "PVR L")
    begin
        Log.Add('h');
        Log.Result('ok', TryOk(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalCancel(var P: TestPage "PVR L")
    begin
        Log.Add('h');
        Log.Result('cancel', TryCancel(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;
}

codeunit 76879 "PVR T F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PVR Log";
        Answer: Action;
        Runs: Integer;

    [Test]
    [HandlerFunctions('RunNone')]
    procedure R3_one_F_vr_none_a()
    var
        P: Page "PVR F";
    begin
        Log.Reset('-');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRun(P));
        Log.Add('le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h hend qc:Cancel close run1=ok le= init [|0] state=ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalClose')]
    procedure R3_one_F_vm_close_a()
    var
        P: Page "PVR F";
    begin
        Log.Reset('-');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0] h qc:Cancel close close=ok hle= hend run1!TestCodeUnit:The RunModal procedure could not close the page 76826 as it has already been' +
            ' closed. ans=LookupOK le=TestCodeUnit init [|0] state=ok');
        Observer.Verify();
    end;

    [PageHandler]
    procedure RunNone(var P: TestPage "PVR F")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunClose(var P: TestPage "PVR F")
    begin
        Log.Add('h');
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalNone(var P: TestPage "PVR F")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalClose(var P: TestPage "PVR F")
    begin
        Log.Add('h');
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunOk(var P: TestPage "PVR F")
    begin
        Log.Add('h');
        Log.Result('ok', TryOk(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunCancel(var P: TestPage "PVR F")
    begin
        Log.Add('h');
        Log.Result('cancel', TryCancel(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunCloseThenRunNone(var P: TestPage "PVR F")
    begin
        Runs += 1;
        if Runs = 1 then
            RunClose(P)
        else
            RunNone(P);
    end;

    [ModalPageHandler]
    procedure ModalCloseThenModalNone(var P: TestPage "PVR F")
    begin
        Runs += 1;
        if Runs = 1 then
            ModalClose(P)
        else
            ModalNone(P);
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVR F")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "PVR F")
    begin
        Log.Add(P.State());
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "PVR F")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRunModal(var P: Page "PVR F")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryStaticRun()
    begin
        Page.Run(Page::"PVR F");
    end;

    [TryFunction]
    local procedure TryStaticRunModal()
    begin
        Answer := Page.RunModal(Page::"PVR F");
    end;

    [TryFunction]
    local procedure TryOk(var P: TestPage "PVR F")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel(var P: TestPage "PVR F")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryVarClose(var P: Page "PVR F")
    begin
        P.Close();
    end;

    [PageHandler]
    procedure RunYes(var P: TestPage "PVR F")
    begin
        Log.Add('h');
        Log.Result('yes', TryYes(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunNo(var P: TestPage "PVR F")
    begin
        Log.Add('h');
        Log.Result('no', TryNo(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalYes(var P: TestPage "PVR F")
    begin
        Log.Add('h');
        Log.Result('yes', TryYes(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalNo(var P: TestPage "PVR F")
    begin
        Log.Add('h');
        Log.Result('no', TryNo(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryYes(var P: TestPage "PVR F")
    begin
        P.Yes().Invoke();
    end;

    [TryFunction]
    local procedure TryNo(var P: TestPage "PVR F")
    begin
        P.No().Invoke();
    end;
}

codeunit 76913 "PVR T CR"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PVR Log";
        Answer: Action;
        RunNo: Integer;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    [HandlerFunctions('RunNone')]
    procedure R3_row_CR_vr_none_r_setrec_then_getrec()
    var
        P: Page "PVR CR";
        Row: Record "PVR Row";
    begin
        Log.Reset('page');
        PrepareRows();
        ClearLastError();
        P.SetDetails('hello');
        Row.Get(2);
        P.SetRecord(Row);
        Answer := Action::LookupOK;
        Log.Result('run1', TryRun(P));
        Log.Add('le=' + GetLastErrorCode());
        Log.Result('getrec', TryGetRec(P));
        Log.Result('state', TryState(P));
        LogRows();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0]r2{} h hend qc:OK run1=ok le=FormCloseNotAllowed init gr0{} getrec=ok [|0] state=ok row1= row2= row3=');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    [HandlerFunctions('RunEdit')]
    procedure R3_save_CR_vr_edit_r_setrec()
    var
        P: Page "PVR CR";
        Row: Record "PVR Row";
    begin
        Log.Reset('page');
        PrepareRows();
        ClearLastError();
        P.SetDetails('hello');
        Row.Get(2);
        P.SetRecord(Row);
        Answer := Action::LookupOK;
        P.Run();
        Log.Add('run1=ok');
        Log.Add('le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        LogRows();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0]r2{} h edit=ok hend mod2:typed qc:OK run1=ok le=FormCloseNotAllowed init [|0] state=ok row1= row2=typed row3=');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    [HandlerFunctions('ModalNone')]
    procedure R3_view_CR_vm_none_a_setview_vm()
    var
        P: Page "PVR CR";
        Row: Record "PVR Row";
    begin
        Log.Reset('-');
        PrepareRows();
        ClearLastError();
        P.SetDetails('hello');
        Row.SetRange(No, 3);
        P.SetTableView(Row);
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        LogRows();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0]r0{No: 3} h hend qc:OK close run1=ok ans=OK le= [hello|0] state=ok open[hello|0]r3{No: 3} h hend qc:OK close run2=ok ans=OK le= [hel' +
            'lo|0] state=ok row1= row2= row3=');
        Observer.Verify();
    end;

    [PageHandler]
    procedure RunNone(var P: TestPage "PVR CR")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunClose(var P: TestPage "PVR CR")
    begin
        Log.Add('h');
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunCloseThenRunNone(var P: TestPage "PVR CR")
    begin
        RunNo += 1;
        if RunNo = 1 then
            RunClose(P)
        else
            RunNone(P);
    end;

    [ModalPageHandler]
    procedure ModalNone(var P: TestPage "PVR CR")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalClose(var P: TestPage "PVR CR")
    begin
        Log.Add('h');
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalCloseThenModalNone(var P: TestPage "PVR CR")
    begin
        RunNo += 1;
        if RunNo = 1 then
            ModalClose(P)
        else
            ModalNone(P);
    end;

    [PageHandler]
    procedure RunEdit(var P: TestPage "PVR CR")
    begin
        Log.Add('h');
        P.RowNote.SetValue('typed');
        Log.Add('edit=ok');
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunEditclose(var P: TestPage "PVR CR")
    begin
        Log.Add('h');
        P.RowNote.SetValue('typed');
        Log.Add('edit=ok');
        P.Close();
        Log.Add('close=ok');
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunEditok(var P: TestPage "PVR CR")
    begin
        Log.Add('h');
        P.RowNote.SetValue('typed');
        Log.Add('edit=ok');
        P.OK().Invoke();
        Log.Add('ok=ok');
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunEditcancel(var P: TestPage "PVR CR")
    begin
        Log.Add('h');
        P.RowNote.SetValue('typed');
        Log.Add('edit=ok');
        Log.Result('cancel', TryCancel(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    local procedure PrepareRows()
    var
        Row: Record "PVR Row";
    begin
        Row.DeleteAll();
        for Row.No := 1 to 3 do
            Row.Insert();
        Commit();
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVR CR")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryGetRec(var P: Page "PVR CR")
    var
        Row: Record "PVR Row";
    begin
        P.GetRecord(Row);
        Log.Add('gr' + Format(Row.No) + '{' + Row.GetFilters() + '}');
    end;

    [TryFunction]
    local procedure TryState(var P: Page "PVR CR")
    begin
        Log.Add(P.State());
    end;

    local procedure LogRows()
    var
        Row: Record "PVR Row";
    begin
        if Row.FindSet() then
            repeat
                Log.Add('row' + Format(Row.No) + '=' + Row.Note);
            until Row.Next() = 0;
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "PVR CR")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRunModal(var P: Page "PVR CR")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryCancel(var P: TestPage "PVR CR")
    begin
        P.Cancel().Invoke();
    end;
}

codeunit 76914 "PVR T LR"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PVR Log";
        Answer: Action;
        RunNo: Integer;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    [HandlerFunctions('ModalNone')]
    procedure R3_row_LR_vm_none_r_setrec_then_getrec()
    var
        P: Page "PVR LR";
        Row: Record "PVR Row";
    begin
        Log.Reset('page');
        PrepareRows();
        ClearLastError();
        P.SetDetails('hello');
        Row.Get(2);
        P.SetRecord(Row);
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('getrec', TryGetRec(P));
        Log.Result('state', TryState(P));
        LogRows();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0]r2{} h hend qc:OK run1=ok ans=None le=FormCloseNotAllowed gr2{} getrec=ok [hello|1] state=ok row1= row2= row3=');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    [HandlerFunctions('ModalNone')]
    procedure R3_view_LR_vm_none_a_setview_then_getrec_vm()
    var
        P: Page "PVR LR";
        Row: Record "PVR Row";
    begin
        Log.Reset('-');
        PrepareRows();
        ClearLastError();
        P.SetDetails('hello');
        Row.SetRange(No, 3);
        P.SetTableView(Row);
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('getrec', TryGetRec(P));
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        LogRows();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|0]r0{No: 3} h hend qc:OK close run1=ok ans=OK le= gr3{} getrec=ok [hello|0] state=ok open[hello|0]r3{No: 3} h hend qc:OK close run2=ok' +
            ' ans=OK le= [hello|0] state=ok row1= row2= row3=');
        Observer.Verify();
    end;

    [PageHandler]
    procedure RunNone(var P: TestPage "PVR LR")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunClose(var P: TestPage "PVR LR")
    begin
        Log.Add('h');
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunCloseThenRunNone(var P: TestPage "PVR LR")
    begin
        RunNo += 1;
        if RunNo = 1 then
            RunClose(P)
        else
            RunNone(P);
    end;

    [ModalPageHandler]
    procedure ModalNone(var P: TestPage "PVR LR")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalClose(var P: TestPage "PVR LR")
    begin
        Log.Add('h');
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalCloseThenModalNone(var P: TestPage "PVR LR")
    begin
        RunNo += 1;
        if RunNo = 1 then
            ModalClose(P)
        else
            ModalNone(P);
    end;

    [PageHandler]
    procedure RunEdit(var P: TestPage "PVR LR")
    begin
        Log.Add('h');
        P.RowNote.SetValue('typed');
        Log.Add('edit=ok');
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunEditclose(var P: TestPage "PVR LR")
    begin
        Log.Add('h');
        P.RowNote.SetValue('typed');
        Log.Add('edit=ok');
        P.Close();
        Log.Add('close=ok');
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunEditok(var P: TestPage "PVR LR")
    begin
        Log.Add('h');
        P.RowNote.SetValue('typed');
        Log.Add('edit=ok');
        P.OK().Invoke();
        Log.Add('ok=ok');
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunEditcancel(var P: TestPage "PVR LR")
    begin
        Log.Add('h');
        P.RowNote.SetValue('typed');
        Log.Add('edit=ok');
        Log.Result('cancel', TryCancel(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    local procedure PrepareRows()
    var
        Row: Record "PVR Row";
    begin
        Row.DeleteAll();
        for Row.No := 1 to 3 do
            Row.Insert();
        Commit();
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVR LR")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryGetRec(var P: Page "PVR LR")
    var
        Row: Record "PVR Row";
    begin
        P.GetRecord(Row);
        Log.Add('gr' + Format(Row.No) + '{' + Row.GetFilters() + '}');
    end;

    [TryFunction]
    local procedure TryState(var P: Page "PVR LR")
    begin
        Log.Add(P.State());
    end;

    local procedure LogRows()
    var
        Row: Record "PVR Row";
    begin
        if Row.FindSet() then
            repeat
                Log.Add('row' + Format(Row.No) + '=' + Row.Note);
            until Row.Next() = 0;
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "PVR LR")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRunModal(var P: Page "PVR LR")
    begin
        Answer := P.RunModal();
    end;

    [TryFunction]
    local procedure TryCancel(var P: TestPage "PVR LR")
    begin
        P.Cancel().Invoke();
    end;
}

codeunit 76915 "PVR T CG"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PVR Log";
        Answer: Action;
        RunNo: Integer;

    [Test]
    [HandlerFunctions('RunCloseThenRunNone')]
    procedure R3_held_CG_vr_close_r_vr()
    var
        P: Page "PVR CG";
    begin
        RunNo := 0;
        Log.Reset('page');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRun(P));
        Log.Add('le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Answer := Action::LookupOK;
        Log.Result('run2', TryRun(P));
        Log.Add('le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|Yes|Yes|Yes|No|Yes|4|6|8|Yes|Yes] h qc:OK close=ok hle=FormCloseNotAllowed hend run1=ok le=FormCloseNotAllowed init [|No|No|No|Yes|No|' +
            '0|0|0|No|No] state=ok open[|No|No|No|Yes|No|0|0|0|No|No] h hend qc:OK run2=ok le=FormCloseNotAllowed init [|No|No|No|Yes|No|0|0|0|No|No] state=ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalNone')]
    procedure R3_held_CG_vm_none_a()
    var
        P: Page "PVR CG";
    begin
        Log.Reset('-');
        ClearLastError();
        P.SetDetails('hello');
        Answer := Action::LookupOK;
        Log.Result('run1', TryRunModal(P));
        Log.Add('ans=' + Format(Answer) + ' le=' + GetLastErrorCode());
        Log.Result('state', TryState(P));
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'init open[hello|Yes|Yes|Yes|No|Yes|4|6|8|Yes|Yes] h hend qc:OK close run1=ok ans=OK le= [hello|Yes|Yes|Yes|No|Yes|4|6|8|Yes|Yes] state=ok');
        Observer.Verify();
    end;

    [PageHandler]
    procedure RunNone(var P: TestPage "PVR CG")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunClose(var P: TestPage "PVR CG")
    begin
        Log.Add('h');
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [PageHandler]
    procedure RunCloseThenRunNone(var P: TestPage "PVR CG")
    begin
        RunNo += 1;
        if RunNo = 1 then
            RunClose(P)
        else
            RunNone(P);
    end;

    [ModalPageHandler]
    procedure ModalNone(var P: TestPage "PVR CG")
    begin
        Log.Add('h');
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalClose(var P: TestPage "PVR CG")
    begin
        Log.Add('h');
        Log.Result('close', TryClose(P));
        Log.Add('hle=' + GetLastErrorCode());
        Log.Add('hend');
    end;

    [ModalPageHandler]
    procedure ModalCloseThenModalNone(var P: TestPage "PVR CG")
    begin
        RunNo += 1;
        if RunNo = 1 then
            ModalClose(P)
        else
            ModalNone(P);
    end;

    [TryFunction]
    local procedure TryRun(var P: Page "PVR CG")
    begin
        P.Run();
    end;

    [TryFunction]
    local procedure TryState(var P: Page "PVR CG")
    begin
        Log.Add(P.State());
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "PVR CG")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRunModal(var P: Page "PVR CG")
    begin
        Answer := P.RunModal();
    end;
}
