// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects declared in this file (PG EPT *)
// local object: the List hosts with page triggers, the ListParts and their action that reads Rec are under test; the SingleInstance
//   log is owned by test codeunit 76872 only.
// Probe (al-runner issue 6924, List hosts with page triggers): what Rec holds in the action of a ListPart that shows NO row, when
//   the host is a PageType = List page with the reporter's page triggers. EmptyPartRecLinkList.al measures List hosts without
//   triggers (and one with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord that only count). The reporter's host has exactly
//   two triggers: OnOpenPage sets CurrPage.Editable from a value computed at run time, then sends a notification when a setup flag
//   is off; OnAfterGetCurrRecord sends the same notification. Neither touches the part or the link fields.
// Area (one cell per test): two host forms (the first List host shape of EmptyPartRecLinkList.al and the reporter's form with a part
//   of page 1178's shape), each with both triggers, only OnOpenPage and only OnAfterGetCurrRecord; CurrPage.Editable true and false;
//   the notification sent (with a SendNotificationHandler, and once without one) and not sent; OpenEdit and OpenView; the host as
//   opened, after GoToRecord and after Next.
// Fact: (observed locally on BC 27.5 and 28.5; BC 29.0 by the pull request run): in every cell Rec in the action of the empty
//   part holds the link values of the row the host stands on, as on the hosts without triggers: "Table ID" 76860, Line No. 0 and
//   "No." = the host's "No." on the first form (A as opened, B after GoToRecord or Next), the host's "Ref Code" on the reporter's
//   form (RA as opened, RC after GoToRecord to the last row). Neither CurrPage.Editable (true or false), the notification (sent or
//   not, with or without a SendNotificationHandler) nor either trigger alone changes it. The part's OnAfterGetCurrRecord sees the
//   same Rec. Order (seq): OnOpenPage and its notification, then the host's OnAfterGetCurrRecord and its notification, then the
//   part's OnAfterGetCurrRecord; a GoToRecord or Next runs both OnAfterGetCurrRecord triggers again for every row it passes (B, or
//   RB and RC); invoking the part's action runs the part's OnAfterGetCurrRecord once more after it. A notification sent without a
//   SendNotificationHandler raises no error. TestPage.Editable() is No after OpenView and follows CurrPage.Editable after OpenEdit.
//   On BC 27.5 the first host open of the codeunit ran OnOpenPage twice: the first test takes that open and does not observe the
//   order.
// Area 2 (tests EmptyPart_Proc*, pages 87397 to 87399): the reporter's hosts assign CurrPage.Editable in a procedure of the page that
//   OnOpenPage calls, from the answer of a codeunit, not in OnOpenPage itself. Same matrix on the reporter's form: both triggers,
//   both triggers and an OnDrillDown with CurrPage.Update(true) on a repeater field (also invoked before the action), and only
//   OnOpenPage. Measured on 27.5, 28.5 and 29.0, the same on all three. ProcBoth and ProcOpenOnly give the values of the hosts with the direct
//   assignment (RepBoth, RepOpenOnly). No host with the direct assignment has an OnDrillDown; ProcDrill gives the values of ProcBoth.
// BC versions: 27-29

table 76860 "PG EPT Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; "Ref Code"; Code[20]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// The setup of the reporter's host: Licensed decides CurrPage.Editable in OnOpenPage, Enabled = false sends the notification.

table 76862 "PG EPT Setup"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Primary Key"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; Licensed; Boolean) { DataClassification = SystemMetadata; }
        field(3; Enabled; Boolean) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Primary Key") { Clustered = true; }
    }

    procedure IsLicensed(): Boolean
    begin
        if not Get() then
            exit(false);
        exit(Licensed);
    end;

    procedure ShowDisabledNotification()
    var
        Log: Codeunit "PG EPT Log";
        DisabledNotification: Notification;
    begin
        if Get() then
            if Enabled then
                exit;
        Log.AddSeq('ntf');
        DisabledNotification.Message := 'The EPT feature is disabled.';
        DisabledNotification.Scope := NotificationScope::LocalScope;
        DisabledNotification.Send();
    end;
}

// The shape of page 1178: a ListPart without the new-row line (as EmptyPartRecLinkList.al page 76842 "PG EPL Part").
page 76863 "PG EPT Part"
{
    PageType = ListPart;
    SourceTable = "PG EPL Line";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNoCtl; Rec."Line No.") { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPT Log";
                begin
                    Log.AddAction('act=' + Format(Rec."Table ID") + '/' + Rec."No." + '/' + Format(Rec."Line No.") + '/' + Rec.Kind);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG EPT Log";
    begin
        Log.AddSeq('pcur=' + Format(Rec."Table ID") + '/' + Rec."No." + '/' + Format(Rec."Line No."));
    end;
}

// The triggers and properties of page 1178 (as EmptyPartRecLinkList.al page 76851 "PG EPL Part Doc").
page 76864 "PG EPT Part Doc"
{
    PageType = ListPart;
    SourceTable = "PG EPL Line";
    DeleteAllowed = true;
    DelayedInsert = true;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNoCtl; Rec."Line No.")
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    begin
                        DrillDowns += 1;
                    end;
                }
                field(KindCtl; Rec.Kind)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "PG EPT Log";
                begin
                    Log.AddAction('act=' + Format(Rec."Table ID") + '/' + Rec."No." + '/' + Format(Rec."Line No.") + '/' + Rec.Kind);
                end;
            }
        }
    }

    trigger OnInit()
    begin
        DrillDowns := 0;
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PG EPT Log";
    begin
        Log.AddSeq('pcur=' + Format(Rec."Table ID") + '/' + Rec."No." + '/' + Format(Rec."Line No."));
    end;

    var
        DrillDowns: Integer;
}

// The issue's host form on the first List host shape (EmptyPartRecLinkList.al page 76843, FactBox only, as page 76853 "PG EPL List
// Triggers"): OnOpenPage sets CurrPage.Editable from the setup and sends the disabled notification; OnAfterGetCurrRecord sends it.
page 76865 "PG EPT List Both"
{
    PageType = List;
    SourceTable = "PG EPT Head";
    Caption = 'EPT List Both';
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(RefCtl; Rec."Ref Code") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Box; "PG EPT Part")
            {
                ApplicationArea = All;
                SubPageLink = "Table ID" = const(76860), "No." = field("No.");
            }
        }
    }

    trigger OnOpenPage()
    var
        Setup: Record "PG EPT Setup";
        Log: Codeunit "PG EPT Log";
    begin
        Log.AddSeq('open');
        CurrPage.Editable := Setup.IsLicensed();
        Setup.ShowDisabledNotification();
    end;

    trigger OnAfterGetCurrRecord()
    var
        Setup: Record "PG EPT Setup";
        Log: Codeunit "PG EPT Log";
    begin
        Log.AddSeq('hcur');
        Setup.ShowDisabledNotification();
    end;
}

// As "PG EPT List Both" with only OnOpenPage, which sets CurrPage.Editable and sends no notification.
page 76866 "PG EPT List OpenOnly"
{
    PageType = List;
    SourceTable = "PG EPT Head";
    Caption = 'EPT List OpenOnly';
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(RefCtl; Rec."Ref Code") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Box; "PG EPT Part")
            {
                ApplicationArea = All;
                SubPageLink = "Table ID" = const(76860), "No." = field("No.");
            }
        }
    }

    trigger OnOpenPage()
    var
        Setup: Record "PG EPT Setup";
        Log: Codeunit "PG EPT Log";
    begin
        Log.AddSeq('open');
        CurrPage.Editable := Setup.IsLicensed();
    end;
}

// As "PG EPT List Both" with only OnAfterGetCurrRecord, which sends the disabled notification.
page 76867 "PG EPT List CurrOnly"
{
    PageType = List;
    SourceTable = "PG EPT Head";
    Caption = 'EPT List CurrOnly';
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(RefCtl; Rec."Ref Code") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Box; "PG EPT Part")
            {
                ApplicationArea = All;
                SubPageLink = "Table ID" = const(76860), "No." = field("No.");
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Setup: Record "PG EPT Setup";
        Log: Codeunit "PG EPT Log";
    begin
        Log.AddSeq('hcur');
        Setup.ShowDisabledNotification();
    end;
}

// The issue's host triggers on the reporter's host form (EmptyPartRecLinkList.al page 76855 "PG EPL List Rep": a FactBox part of page
// 1178's shape with Caption and UpdatePropagation = Both, linked to the host's "Ref Code").
page 76868 "PG EPT Rep Both"
{
    PageType = List;
    SourceTable = "PG EPT Head";
    Caption = 'EPT Rep Both';
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(RefCtl; Rec."Ref Code") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Box; "PG EPT Part Doc")
            {
                ApplicationArea = All;
                Caption = 'Attachments';
                SubPageLink = "Table ID" = const(Database::"PG EPT Head"), "No." = field("Ref Code");
                UpdatePropagation = Both;
            }
        }
    }

    trigger OnOpenPage()
    var
        Setup: Record "PG EPT Setup";
        Log: Codeunit "PG EPT Log";
    begin
        Log.AddSeq('open');
        CurrPage.Editable := Setup.IsLicensed();
        Setup.ShowDisabledNotification();
    end;

    trigger OnAfterGetCurrRecord()
    var
        Setup: Record "PG EPT Setup";
        Log: Codeunit "PG EPT Log";
    begin
        Log.AddSeq('hcur');
        Setup.ShowDisabledNotification();
    end;
}

// As "PG EPT Rep Both" with only OnOpenPage.
page 76869 "PG EPT Rep OpenOnly"
{
    PageType = List;
    SourceTable = "PG EPT Head";
    Caption = 'EPT Rep OpenOnly';
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(RefCtl; Rec."Ref Code") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Box; "PG EPT Part Doc")
            {
                ApplicationArea = All;
                Caption = 'Attachments';
                SubPageLink = "Table ID" = const(Database::"PG EPT Head"), "No." = field("Ref Code");
                UpdatePropagation = Both;
            }
        }
    }

    trigger OnOpenPage()
    var
        Setup: Record "PG EPT Setup";
        Log: Codeunit "PG EPT Log";
    begin
        Log.AddSeq('open');
        CurrPage.Editable := Setup.IsLicensed();
    end;
}

// As "PG EPT Rep Both" with only OnAfterGetCurrRecord.
page 76870 "PG EPT Rep CurrOnly"
{
    PageType = List;
    SourceTable = "PG EPT Head";
    Caption = 'EPT Rep CurrOnly';
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(RefCtl; Rec."Ref Code") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Box; "PG EPT Part Doc")
            {
                ApplicationArea = All;
                Caption = 'Attachments';
                SubPageLink = "Table ID" = const(Database::"PG EPT Head"), "No." = field("Ref Code");
                UpdatePropagation = Both;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Setup: Record "PG EPT Setup";
        Log: Codeunit "PG EPT Log";
    begin
        Log.AddSeq('hcur');
        Setup.ShowDisabledNotification();
    end;
}

// The log of the actions and of the trigger order (open, hcur: the host's OnOpenPage and OnAfterGetCurrRecord; ntf: a notification
// sent; hnd: the SendNotificationHandler; pcur: the part's OnAfterGetCurrRecord with its Rec; act: the part's action with its Rec).
codeunit 76871 "PG EPT Log"
{
    SingleInstance = true;

    var
        ActionLines: Text;
        SeqLines: Text;

    procedure Reset()
    begin
        ActionLines := '';
        SeqLines := '';
    end;

    procedure AddAction(Line: Text)
    begin
        if ActionLines <> '' then
            ActionLines += ' | ';
        ActionLines += Line;
        AddSeq(Line);
    end;

    procedure AddSeq(Line: Text)
    begin
        if SeqLines <> '' then
            SeqLines += ' | ';
        SeqLines += Line;
    end;

    procedure ActionLog(): Text
    begin
        exit(ActionLines);
    end;

    procedure SeqLog(): Text
    begin
        exit(SeqLines);
    end;
}

codeunit 76872 "PG EPT Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "PG EPT Log";

    // Heads A and B (Ref Code RA and RB), no line; the setup with the given flags.
    local procedure Initialize(Licensed: Boolean; Enabled: Boolean)
    var
        Head: Record "PG EPT Head";
        Line: Record "PG EPL Line";
        Setup: Record "PG EPT Setup";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Setup.DeleteAll();
        Head."No." := 'A';
        Head."Ref Code" := 'RA';
        Head.Insert();
        Head."No." := 'B';
        Head."Ref Code" := 'RB';
        Head.Insert();
        Setup."Primary Key" := '';
        Setup.Licensed := Licensed;
        Setup.Enabled := Enabled;
        Setup.Insert();
        Log.Reset();
    end;

    // Heads A, B and C (Ref Code RA, RB and RC), no line: C is the last row of the host.
    local procedure InitializeThree(Licensed: Boolean; Enabled: Boolean)
    var
        Head: Record "PG EPT Head";
    begin
        Initialize(Licensed, Enabled);
        Head."No." := 'C';
        Head."Ref Code" := 'RC';
        Head.Insert();
    end;

    [SendNotificationHandler]
    procedure NotificationHandler(var TheNotification: Notification): Boolean
    begin
        Log.AddSeq('hnd');
        exit(true);
    end;

    [Test]
    procedure EmptyPart_ListBoth_FirstOpen_OpenEdit_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, true);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Host.Close();
        Observer.Expect('action', 'act=76860/A/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListBoth_EditableNoNotify_OpenEdit_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, true);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/A/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | hcur | pcur=76860/A/0 | act=76860/A/0/ | pcur=76860/A/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListBoth_EditableNoNotify_OpenView_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, true);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/A/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/A/0 | act=76860/A/0/ | pcur=76860/A/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListBoth_EditableNoNotify_OpenEdit_GoToRecord_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, true);
        Host.OpenEdit();
        Head.Get('B');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | hcur | pcur=76860/A/0 | hcur | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListBoth_EditableNoNotify_OpenView_GoToRecord_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, true);
        Host.OpenView();
        Head.Get('B');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/A/0 | hcur | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListBoth_EditableNoNotify_OpenEdit_Next_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, true);
        Host.OpenEdit();
        Host.Next();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | hcur | pcur=76860/A/0 | hcur | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListBoth_EditableNoNotify_OpenView_Next_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, true);
        Host.OpenView();
        Host.Next();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/A/0 | hcur | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ListBoth_EditableNotify_OpenEdit_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, false);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/A/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/A/0 | act=76860/A/0/ | pcur=76860/A/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ListBoth_EditableNotify_OpenView_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, false);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/A/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/A/0 | act=76860/A/0/ | pcur=76860/A/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ListBoth_EditableNotify_OpenEdit_GoToRecord_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, false);
        Host.OpenEdit();
        Head.Get('B');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/A/0 | hcur | ntf | hnd | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ListBoth_EditableNotify_OpenView_GoToRecord_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, false);
        Host.OpenView();
        Head.Get('B');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/A/0 | hcur | ntf | hnd | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ListBoth_EditableNotify_OpenEdit_Next_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, false);
        Host.OpenEdit();
        Host.Next();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/A/0 | hcur | ntf | hnd | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ListBoth_EditableNotify_OpenView_Next_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, false);
        Host.OpenView();
        Host.Next();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/A/0 | hcur | ntf | hnd | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListBoth_NotEditableNoNotify_OpenEdit_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(false, true);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/A/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/A/0 | act=76860/A/0/ | pcur=76860/A/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListBoth_NotEditableNoNotify_OpenView_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(false, true);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/A/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/A/0 | act=76860/A/0/ | pcur=76860/A/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListBoth_NotEditableNoNotify_OpenEdit_GoToRecord_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(false, true);
        Host.OpenEdit();
        Head.Get('B');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/A/0 | hcur | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListBoth_NotEditableNoNotify_OpenView_GoToRecord_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(false, true);
        Host.OpenView();
        Head.Get('B');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/A/0 | hcur | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListBoth_NotEditableNoNotify_OpenEdit_Next_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(false, true);
        Host.OpenEdit();
        Host.Next();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/A/0 | hcur | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListBoth_NotEditableNoNotify_OpenView_Next_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(false, true);
        Host.OpenView();
        Host.Next();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/A/0 | hcur | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ListBoth_NotEditableNotify_OpenEdit_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(false, false);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/A/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/A/0 | act=76860/A/0/ | pcur=76860/A/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ListBoth_NotEditableNotify_OpenView_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(false, false);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/A/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/A/0 | act=76860/A/0/ | pcur=76860/A/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ListBoth_NotEditableNotify_OpenEdit_GoToRecord_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(false, false);
        Host.OpenEdit();
        Head.Get('B');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/A/0 | hcur | ntf | hnd | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ListBoth_NotEditableNotify_OpenView_GoToRecord_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(false, false);
        Host.OpenView();
        Head.Get('B');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/A/0 | hcur | ntf | hnd | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ListBoth_NotEditableNotify_OpenEdit_Next_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(false, false);
        Host.OpenEdit();
        Host.Next();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/A/0 | hcur | ntf | hnd | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ListBoth_NotEditableNotify_OpenView_Next_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(false, false);
        Host.OpenView();
        Host.Next();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/A/0 | hcur | ntf | hnd | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListBoth_Notify_OpenEdit_NoHandler_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List Both";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, false);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/A/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | ntf | hcur | ntf | pcur=76860/A/0 | act=76860/A/0/ | pcur=76860/A/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListOpenOnly_Editable_OpenEdit_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List OpenOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, true);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/A/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | pcur=76860/A/0 | act=76860/A/0/ | pcur=76860/A/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListOpenOnly_Editable_OpenView_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List OpenOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, true);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/A/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | pcur=76860/A/0 | act=76860/A/0/ | pcur=76860/A/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListOpenOnly_Editable_OpenEdit_GoToRecord_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List OpenOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, true);
        Host.OpenEdit();
        Head.Get('B');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | pcur=76860/A/0 | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListOpenOnly_Editable_OpenView_GoToRecord_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List OpenOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, true);
        Host.OpenView();
        Head.Get('B');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | pcur=76860/A/0 | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListOpenOnly_Editable_OpenEdit_Next_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List OpenOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, true);
        Host.OpenEdit();
        Host.Next();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | pcur=76860/A/0 | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListOpenOnly_Editable_OpenView_Next_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List OpenOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, true);
        Host.OpenView();
        Host.Next();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | pcur=76860/A/0 | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListOpenOnly_NotEditable_OpenEdit_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List OpenOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(false, true);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/A/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | pcur=76860/A/0 | act=76860/A/0/ | pcur=76860/A/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListOpenOnly_NotEditable_OpenView_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List OpenOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(false, true);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/A/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | pcur=76860/A/0 | act=76860/A/0/ | pcur=76860/A/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListOpenOnly_NotEditable_OpenEdit_GoToRecord_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List OpenOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(false, true);
        Host.OpenEdit();
        Head.Get('B');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | pcur=76860/A/0 | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListOpenOnly_NotEditable_OpenView_GoToRecord_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List OpenOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(false, true);
        Host.OpenView();
        Head.Get('B');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | pcur=76860/A/0 | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListOpenOnly_NotEditable_OpenEdit_Next_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List OpenOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(false, true);
        Host.OpenEdit();
        Host.Next();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | pcur=76860/A/0 | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListOpenOnly_NotEditable_OpenView_Next_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List OpenOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(false, true);
        Host.OpenView();
        Host.Next();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | pcur=76860/A/0 | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListCurrOnly_NoNotify_OpenEdit_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List CurrOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, true);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/A/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'hcur | pcur=76860/A/0 | act=76860/A/0/ | pcur=76860/A/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListCurrOnly_NoNotify_OpenView_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List CurrOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, true);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/A/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'hcur | pcur=76860/A/0 | act=76860/A/0/ | pcur=76860/A/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListCurrOnly_NoNotify_OpenEdit_GoToRecord_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List CurrOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, true);
        Host.OpenEdit();
        Head.Get('B');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'hcur | pcur=76860/A/0 | hcur | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListCurrOnly_NoNotify_OpenView_GoToRecord_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List CurrOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, true);
        Host.OpenView();
        Head.Get('B');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'hcur | pcur=76860/A/0 | hcur | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListCurrOnly_NoNotify_OpenEdit_Next_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List CurrOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, true);
        Host.OpenEdit();
        Host.Next();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'hcur | pcur=76860/A/0 | hcur | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListCurrOnly_NoNotify_OpenView_Next_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List CurrOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, true);
        Host.OpenView();
        Host.Next();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'hcur | pcur=76860/A/0 | hcur | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ListCurrOnly_Notify_OpenEdit_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List CurrOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, false);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/A/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'hcur | ntf | hnd | pcur=76860/A/0 | act=76860/A/0/ | pcur=76860/A/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ListCurrOnly_Notify_OpenView_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List CurrOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, false);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/A/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'hcur | ntf | hnd | pcur=76860/A/0 | act=76860/A/0/ | pcur=76860/A/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ListCurrOnly_Notify_OpenEdit_GoToRecord_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List CurrOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, false);
        Host.OpenEdit();
        Head.Get('B');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'hcur | ntf | hnd | pcur=76860/A/0 | hcur | ntf | hnd | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ListCurrOnly_Notify_OpenView_GoToRecord_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List CurrOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, false);
        Host.OpenView();
        Head.Get('B');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'hcur | ntf | hnd | pcur=76860/A/0 | hcur | ntf | hnd | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ListCurrOnly_Notify_OpenEdit_Next_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List CurrOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, false);
        Host.OpenEdit();
        Host.Next();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'hcur | ntf | hnd | pcur=76860/A/0 | hcur | ntf | hnd | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ListCurrOnly_Notify_OpenView_Next_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List CurrOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, false);
        Host.OpenView();
        Host.Next();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/B/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'hcur | ntf | hnd | pcur=76860/A/0 | hcur | ntf | hnd | pcur=76860/B/0 | act=76860/B/0/ | pcur=76860/B/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ListCurrOnly_Notify_OpenEdit_NoHandler_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT List CurrOnly";
        Head: Record "PG EPT Head";
    begin
        Initialize(true, false);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/A/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'hcur | ntf | pcur=76860/A/0 | act=76860/A/0/ | pcur=76860/A/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepBoth_EditableNoNotify_OpenEdit_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, true);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepBoth_EditableNoNotify_OpenView_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, true);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepBoth_EditableNoNotify_OpenEdit_GoToLastRow_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, true);
        Host.OpenEdit();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | hcur | pcur=76860/RB/0 | hcur | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepBoth_EditableNoNotify_OpenView_GoToLastRow_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, true);
        Host.OpenView();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | hcur | pcur=76860/RB/0 | hcur | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_RepBoth_EditableNotify_OpenEdit_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, false);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_RepBoth_EditableNotify_OpenView_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, false);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_RepBoth_EditableNotify_OpenEdit_GoToLastRow_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, false);
        Host.OpenEdit();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | hcur | ntf | hnd | pcur=76860/RB/0 | hcur | ntf | hnd | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_RepBoth_EditableNotify_OpenView_GoToLastRow_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, false);
        Host.OpenView();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | hcur | ntf | hnd | pcur=76860/RB/0 | hcur | ntf | hnd | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepBoth_NotEditableNoNotify_OpenEdit_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, true);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepBoth_NotEditableNoNotify_OpenView_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, true);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepBoth_NotEditableNoNotify_OpenEdit_GoToLastRow_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, true);
        Host.OpenEdit();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | hcur | pcur=76860/RB/0 | hcur | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepBoth_NotEditableNoNotify_OpenView_GoToLastRow_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, true);
        Host.OpenView();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | hcur | pcur=76860/RB/0 | hcur | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_RepBoth_NotEditableNotify_OpenEdit_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, false);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_RepBoth_NotEditableNotify_OpenView_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, false);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_RepBoth_NotEditableNotify_OpenEdit_GoToLastRow_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, false);
        Host.OpenEdit();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | hcur | ntf | hnd | pcur=76860/RB/0 | hcur | ntf | hnd | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_RepBoth_NotEditableNotify_OpenView_GoToLastRow_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, false);
        Host.OpenView();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | hcur | ntf | hnd | pcur=76860/RB/0 | hcur | ntf | hnd | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepBoth_Notify_OpenEdit_NoHandler_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, false);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | ntf | hcur | ntf | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepOpenOnly_Editable_OpenEdit_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep OpenOnly";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, true);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepOpenOnly_Editable_OpenView_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep OpenOnly";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, true);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepOpenOnly_Editable_OpenEdit_GoToLastRow_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep OpenOnly";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, true);
        Host.OpenEdit();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | pcur=76860/RA/0 | pcur=76860/RB/0 | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepOpenOnly_Editable_OpenView_GoToLastRow_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep OpenOnly";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, true);
        Host.OpenView();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | pcur=76860/RA/0 | pcur=76860/RB/0 | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepOpenOnly_NotEditable_OpenEdit_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep OpenOnly";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, true);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepOpenOnly_NotEditable_OpenView_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep OpenOnly";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, true);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepOpenOnly_NotEditable_OpenEdit_GoToLastRow_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep OpenOnly";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, true);
        Host.OpenEdit();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | pcur=76860/RA/0 | pcur=76860/RB/0 | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepOpenOnly_NotEditable_OpenView_GoToLastRow_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep OpenOnly";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, true);
        Host.OpenView();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | pcur=76860/RA/0 | pcur=76860/RB/0 | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepCurrOnly_NoNotify_OpenEdit_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep CurrOnly";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, true);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'hcur | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepCurrOnly_NoNotify_OpenView_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep CurrOnly";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, true);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'hcur | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepCurrOnly_NoNotify_OpenEdit_GoToLastRow_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep CurrOnly";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, true);
        Host.OpenEdit();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'hcur | pcur=76860/RA/0 | hcur | pcur=76860/RB/0 | hcur | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepCurrOnly_NoNotify_OpenView_GoToLastRow_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep CurrOnly";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, true);
        Host.OpenView();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'hcur | pcur=76860/RA/0 | hcur | pcur=76860/RB/0 | hcur | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_RepCurrOnly_Notify_OpenEdit_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep CurrOnly";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, false);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'hcur | ntf | hnd | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_RepCurrOnly_Notify_OpenView_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep CurrOnly";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, false);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'hcur | ntf | hnd | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_RepCurrOnly_Notify_OpenEdit_GoToLastRow_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep CurrOnly";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, false);
        Host.OpenEdit();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'hcur | ntf | hnd | pcur=76860/RA/0 | hcur | ntf | hnd | pcur=76860/RB/0 | hcur | ntf | hnd | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_RepCurrOnly_Notify_OpenView_GoToLastRow_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep CurrOnly";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, false);
        Host.OpenView();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'hcur | ntf | hnd | pcur=76860/RA/0 | hcur | ntf | hnd | pcur=76860/RB/0 | hcur | ntf | hnd | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_RepCurrOnly_Notify_OpenEdit_NoHandler_ActionReadsRec()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Rep CurrOnly";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, false);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'hcur | ntf | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcBoth_EditableNoNotify_OpenEdit_ActionReadsRec()
    // CLAIM: host with both triggers, a page procedure sets CurrPage.Editable to true, no notification, OpenEdit: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is Yes. Order: OnOpenPage; OnAfterGetCurrRecord of the host; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Both";
    begin
        InitializeThree(true, true);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcBoth_EditableNoNotify_OpenEdit_GoToLastRow_ActionReadsRec()
    // CLAIM: host with both triggers, a page procedure sets CurrPage.Editable to true, no notification, OpenEdit, GoToRecord to the last row: Rec in the action of the empty part holds RC, the "Ref Code" of the host row; Editable() is Yes. Order: OnOpenPage; OnAfterGetCurrRecord of the host; OnAfterGetCurrRecord of the part; the same for each row GoToRecord passes; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, true);
        Host.OpenEdit();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | hcur | pcur=76860/RB/0 | hcur | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcBoth_EditableNoNotify_OpenView_ActionReadsRec()
    // CLAIM: host with both triggers, a page procedure sets CurrPage.Editable to true, no notification, OpenView: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage; OnAfterGetCurrRecord of the host; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Both";
    begin
        InitializeThree(true, true);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcBoth_EditableNoNotify_OpenView_GoToLastRow_ActionReadsRec()
    // CLAIM: host with both triggers, a page procedure sets CurrPage.Editable to true, no notification, OpenView, GoToRecord to the last row: Rec in the action of the empty part holds RC, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage; OnAfterGetCurrRecord of the host; OnAfterGetCurrRecord of the part; the same for each row GoToRecord passes; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, true);
        Host.OpenView();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | hcur | pcur=76860/RB/0 | hcur | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ProcBoth_EditableNotify_OpenEdit_ActionReadsRec()
    // CLAIM: host with both triggers, a page procedure sets CurrPage.Editable to true, notification sent with a handler, OpenEdit: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is Yes. Order: OnOpenPage and its notification; OnAfterGetCurrRecord of the host and its notification; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Both";
    begin
        InitializeThree(true, false);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ProcBoth_EditableNotify_OpenEdit_GoToLastRow_ActionReadsRec()
    // CLAIM: host with both triggers, a page procedure sets CurrPage.Editable to true, notification sent with a handler, OpenEdit, GoToRecord to the last row: Rec in the action of the empty part holds RC, the "Ref Code" of the host row; Editable() is Yes. Order: OnOpenPage and its notification; OnAfterGetCurrRecord of the host and its notification; OnAfterGetCurrRecord of the part; the same for each row GoToRecord passes; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, false);
        Host.OpenEdit();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | hcur | ntf | hnd | pcur=76860/RB/0 | hcur | ntf | hnd | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ProcBoth_EditableNotify_OpenView_ActionReadsRec()
    // CLAIM: host with both triggers, a page procedure sets CurrPage.Editable to true, notification sent with a handler, OpenView: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage and its notification; OnAfterGetCurrRecord of the host and its notification; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Both";
    begin
        InitializeThree(true, false);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ProcBoth_EditableNotify_OpenView_GoToLastRow_ActionReadsRec()
    // CLAIM: host with both triggers, a page procedure sets CurrPage.Editable to true, notification sent with a handler, OpenView, GoToRecord to the last row: Rec in the action of the empty part holds RC, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage and its notification; OnAfterGetCurrRecord of the host and its notification; OnAfterGetCurrRecord of the part; the same for each row GoToRecord passes; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, false);
        Host.OpenView();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | hcur | ntf | hnd | pcur=76860/RB/0 | hcur | ntf | hnd | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcBoth_NotEditableNoNotify_OpenEdit_ActionReadsRec()
    // CLAIM: host with both triggers, a page procedure sets CurrPage.Editable to false, no notification, OpenEdit: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage; OnAfterGetCurrRecord of the host; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Both";
    begin
        InitializeThree(false, true);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcBoth_NotEditableNoNotify_OpenEdit_GoToLastRow_ActionReadsRec()
    // CLAIM: host with both triggers, a page procedure sets CurrPage.Editable to false, no notification, OpenEdit, GoToRecord to the last row: Rec in the action of the empty part holds RC, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage; OnAfterGetCurrRecord of the host; OnAfterGetCurrRecord of the part; the same for each row GoToRecord passes; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, true);
        Host.OpenEdit();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | hcur | pcur=76860/RB/0 | hcur | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcBoth_NotEditableNoNotify_OpenView_ActionReadsRec()
    // CLAIM: host with both triggers, a page procedure sets CurrPage.Editable to false, no notification, OpenView: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage; OnAfterGetCurrRecord of the host; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Both";
    begin
        InitializeThree(false, true);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcBoth_NotEditableNoNotify_OpenView_GoToLastRow_ActionReadsRec()
    // CLAIM: host with both triggers, a page procedure sets CurrPage.Editable to false, no notification, OpenView, GoToRecord to the last row: Rec in the action of the empty part holds RC, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage; OnAfterGetCurrRecord of the host; OnAfterGetCurrRecord of the part; the same for each row GoToRecord passes; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, true);
        Host.OpenView();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | hcur | pcur=76860/RB/0 | hcur | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ProcBoth_NotEditableNotify_OpenEdit_ActionReadsRec()
    // CLAIM: host with both triggers, a page procedure sets CurrPage.Editable to false, notification sent with a handler, OpenEdit: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage and its notification; OnAfterGetCurrRecord of the host and its notification; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Both";
    begin
        InitializeThree(false, false);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ProcBoth_NotEditableNotify_OpenEdit_GoToLastRow_ActionReadsRec()
    // CLAIM: host with both triggers, a page procedure sets CurrPage.Editable to false, notification sent with a handler, OpenEdit, GoToRecord to the last row: Rec in the action of the empty part holds RC, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage and its notification; OnAfterGetCurrRecord of the host and its notification; OnAfterGetCurrRecord of the part; the same for each row GoToRecord passes; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, false);
        Host.OpenEdit();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | hcur | ntf | hnd | pcur=76860/RB/0 | hcur | ntf | hnd | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ProcBoth_NotEditableNotify_OpenView_ActionReadsRec()
    // CLAIM: host with both triggers, a page procedure sets CurrPage.Editable to false, notification sent with a handler, OpenView: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage and its notification; OnAfterGetCurrRecord of the host and its notification; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Both";
    begin
        InitializeThree(false, false);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ProcBoth_NotEditableNotify_OpenView_GoToLastRow_ActionReadsRec()
    // CLAIM: host with both triggers, a page procedure sets CurrPage.Editable to false, notification sent with a handler, OpenView, GoToRecord to the last row: Rec in the action of the empty part holds RC, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage and its notification; OnAfterGetCurrRecord of the host and its notification; OnAfterGetCurrRecord of the part; the same for each row GoToRecord passes; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Both";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, false);
        Host.OpenView();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | hcur | ntf | hnd | pcur=76860/RB/0 | hcur | ntf | hnd | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcBoth_EditableNotify_OpenEdit_NoHandler_ActionReadsRec()
    // CLAIM: host with both triggers, a page procedure sets CurrPage.Editable to true, notification sent without a handler, OpenEdit: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is Yes. Order: OnOpenPage and its notification; OnAfterGetCurrRecord of the host and its notification; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Both";
    begin
        InitializeThree(true, false);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | ntf | hcur | ntf | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcDrill_EditableNoNotify_OpenEdit_ActionReadsRec()
    // CLAIM: host with both triggers and an OnDrillDown, a page procedure sets CurrPage.Editable to true, no notification, OpenEdit: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is Yes. Order: OnOpenPage; OnAfterGetCurrRecord of the host; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Drill";
    begin
        InitializeThree(true, true);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcDrill_EditableNoNotify_OpenEdit_GoToLastRow_ActionReadsRec()
    // CLAIM: host with both triggers and an OnDrillDown, a page procedure sets CurrPage.Editable to true, no notification, OpenEdit, GoToRecord to the last row: Rec in the action of the empty part holds RC, the "Ref Code" of the host row; Editable() is Yes. Order: OnOpenPage; OnAfterGetCurrRecord of the host; OnAfterGetCurrRecord of the part; the same for each row GoToRecord passes; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Drill";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, true);
        Host.OpenEdit();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | hcur | pcur=76860/RB/0 | hcur | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcDrill_EditableNoNotify_OpenView_ActionReadsRec()
    // CLAIM: host with both triggers and an OnDrillDown, a page procedure sets CurrPage.Editable to true, no notification, OpenView: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage; OnAfterGetCurrRecord of the host; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Drill";
    begin
        InitializeThree(true, true);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcDrill_EditableNoNotify_OpenView_GoToLastRow_ActionReadsRec()
    // CLAIM: host with both triggers and an OnDrillDown, a page procedure sets CurrPage.Editable to true, no notification, OpenView, GoToRecord to the last row: Rec in the action of the empty part holds RC, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage; OnAfterGetCurrRecord of the host; OnAfterGetCurrRecord of the part; the same for each row GoToRecord passes; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Drill";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, true);
        Host.OpenView();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | hcur | pcur=76860/RB/0 | hcur | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ProcDrill_EditableNotify_OpenEdit_ActionReadsRec()
    // CLAIM: host with both triggers and an OnDrillDown, a page procedure sets CurrPage.Editable to true, notification sent with a handler, OpenEdit: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is Yes. Order: OnOpenPage and its notification; OnAfterGetCurrRecord of the host and its notification; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Drill";
    begin
        InitializeThree(true, false);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ProcDrill_EditableNotify_OpenEdit_GoToLastRow_ActionReadsRec()
    // CLAIM: host with both triggers and an OnDrillDown, a page procedure sets CurrPage.Editable to true, notification sent with a handler, OpenEdit, GoToRecord to the last row: Rec in the action of the empty part holds RC, the "Ref Code" of the host row; Editable() is Yes. Order: OnOpenPage and its notification; OnAfterGetCurrRecord of the host and its notification; OnAfterGetCurrRecord of the part; the same for each row GoToRecord passes; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Drill";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, false);
        Host.OpenEdit();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | hcur | ntf | hnd | pcur=76860/RB/0 | hcur | ntf | hnd | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ProcDrill_EditableNotify_OpenView_ActionReadsRec()
    // CLAIM: host with both triggers and an OnDrillDown, a page procedure sets CurrPage.Editable to true, notification sent with a handler, OpenView: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage and its notification; OnAfterGetCurrRecord of the host and its notification; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Drill";
    begin
        InitializeThree(true, false);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ProcDrill_EditableNotify_OpenView_GoToLastRow_ActionReadsRec()
    // CLAIM: host with both triggers and an OnDrillDown, a page procedure sets CurrPage.Editable to true, notification sent with a handler, OpenView, GoToRecord to the last row: Rec in the action of the empty part holds RC, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage and its notification; OnAfterGetCurrRecord of the host and its notification; OnAfterGetCurrRecord of the part; the same for each row GoToRecord passes; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Drill";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, false);
        Host.OpenView();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | hcur | ntf | hnd | pcur=76860/RB/0 | hcur | ntf | hnd | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcDrill_NotEditableNoNotify_OpenEdit_ActionReadsRec()
    // CLAIM: host with both triggers and an OnDrillDown, a page procedure sets CurrPage.Editable to false, no notification, OpenEdit: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage; OnAfterGetCurrRecord of the host; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Drill";
    begin
        InitializeThree(false, true);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcDrill_NotEditableNoNotify_OpenEdit_GoToLastRow_ActionReadsRec()
    // CLAIM: host with both triggers and an OnDrillDown, a page procedure sets CurrPage.Editable to false, no notification, OpenEdit, GoToRecord to the last row: Rec in the action of the empty part holds RC, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage; OnAfterGetCurrRecord of the host; OnAfterGetCurrRecord of the part; the same for each row GoToRecord passes; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Drill";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, true);
        Host.OpenEdit();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | hcur | pcur=76860/RB/0 | hcur | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcDrill_NotEditableNoNotify_OpenView_ActionReadsRec()
    // CLAIM: host with both triggers and an OnDrillDown, a page procedure sets CurrPage.Editable to false, no notification, OpenView: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage; OnAfterGetCurrRecord of the host; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Drill";
    begin
        InitializeThree(false, true);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcDrill_NotEditableNoNotify_OpenView_GoToLastRow_ActionReadsRec()
    // CLAIM: host with both triggers and an OnDrillDown, a page procedure sets CurrPage.Editable to false, no notification, OpenView, GoToRecord to the last row: Rec in the action of the empty part holds RC, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage; OnAfterGetCurrRecord of the host; OnAfterGetCurrRecord of the part; the same for each row GoToRecord passes; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Drill";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, true);
        Host.OpenView();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | hcur | pcur=76860/RB/0 | hcur | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ProcDrill_NotEditableNotify_OpenEdit_ActionReadsRec()
    // CLAIM: host with both triggers and an OnDrillDown, a page procedure sets CurrPage.Editable to false, notification sent with a handler, OpenEdit: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage and its notification; OnAfterGetCurrRecord of the host and its notification; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Drill";
    begin
        InitializeThree(false, false);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ProcDrill_NotEditableNotify_OpenEdit_GoToLastRow_ActionReadsRec()
    // CLAIM: host with both triggers and an OnDrillDown, a page procedure sets CurrPage.Editable to false, notification sent with a handler, OpenEdit, GoToRecord to the last row: Rec in the action of the empty part holds RC, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage and its notification; OnAfterGetCurrRecord of the host and its notification; OnAfterGetCurrRecord of the part; the same for each row GoToRecord passes; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Drill";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, false);
        Host.OpenEdit();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | hcur | ntf | hnd | pcur=76860/RB/0 | hcur | ntf | hnd | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ProcDrill_NotEditableNotify_OpenView_ActionReadsRec()
    // CLAIM: host with both triggers and an OnDrillDown, a page procedure sets CurrPage.Editable to false, notification sent with a handler, OpenView: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage and its notification; OnAfterGetCurrRecord of the host and its notification; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Drill";
    begin
        InitializeThree(false, false);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NotificationHandler')]
    procedure EmptyPart_ProcDrill_NotEditableNotify_OpenView_GoToLastRow_ActionReadsRec()
    // CLAIM: host with both triggers and an OnDrillDown, a page procedure sets CurrPage.Editable to false, notification sent with a handler, OpenView, GoToRecord to the last row: Rec in the action of the empty part holds RC, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage and its notification; OnAfterGetCurrRecord of the host and its notification; OnAfterGetCurrRecord of the part; the same for each row GoToRecord passes; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Drill";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, false);
        Host.OpenView();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | ntf | hnd | hcur | ntf | hnd | pcur=76860/RA/0 | hcur | ntf | hnd | pcur=76860/RB/0 | hcur | ntf | hnd | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcDrill_EditableNotify_OpenEdit_NoHandler_ActionReadsRec()
    // CLAIM: host with both triggers and an OnDrillDown, a page procedure sets CurrPage.Editable to true, notification sent without a handler, OpenEdit: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is Yes. Order: OnOpenPage and its notification; OnAfterGetCurrRecord of the host and its notification; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Drill";
    begin
        InitializeThree(true, false);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | ntf | hcur | ntf | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcDrill_EditableNoNotify_OpenEdit_DrillDownUpdate_ActionReadsRec()
    // CLAIM: host with both triggers and an OnDrillDown, a page procedure sets CurrPage.Editable to true, no notification, OpenEdit, OnDrillDown with CurrPage.Update(true) before the action: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is Yes. Order: OnOpenPage; OnAfterGetCurrRecord of the host; OnAfterGetCurrRecord of the part; OnDrillDown; OnAfterGetCurrRecord of the host and the part again; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Drill";
    begin
        InitializeThree(true, true);
        Host.OpenEdit();
        Host.RefCtl.DrillDown();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | dd | hcur | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcDrill_NotEditableNoNotify_OpenEdit_DrillDownUpdate_ActionReadsRec()
    // CLAIM: host with both triggers and an OnDrillDown, a page procedure sets CurrPage.Editable to false, no notification, OpenEdit, OnDrillDown with CurrPage.Update(true) before the action: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage; OnAfterGetCurrRecord of the host; OnAfterGetCurrRecord of the part; OnDrillDown; OnAfterGetCurrRecord of the host and the part again; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc Drill";
    begin
        InitializeThree(false, true);
        Host.OpenEdit();
        Host.RefCtl.DrillDown();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | hcur | pcur=76860/RA/0 | dd | hcur | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcOpenOnly_Editable_OpenEdit_ActionReadsRec()
    // CLAIM: host with only OnOpenPage, a page procedure sets CurrPage.Editable to true, OpenEdit: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is Yes. Order: OnOpenPage; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc OpenOnly";
    begin
        InitializeThree(true, true);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcOpenOnly_Editable_OpenEdit_GoToLastRow_ActionReadsRec()
    // CLAIM: host with only OnOpenPage, a page procedure sets CurrPage.Editable to true, OpenEdit, GoToRecord to the last row: Rec in the action of the empty part holds RC, the "Ref Code" of the host row; Editable() is Yes. Order: OnOpenPage; OnAfterGetCurrRecord of the part; the same for each row GoToRecord passes; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc OpenOnly";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, true);
        Host.OpenEdit();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('seq', 'open | pcur=76860/RA/0 | pcur=76860/RB/0 | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcOpenOnly_Editable_OpenView_ActionReadsRec()
    // CLAIM: host with only OnOpenPage, a page procedure sets CurrPage.Editable to true, OpenView: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc OpenOnly";
    begin
        InitializeThree(true, true);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcOpenOnly_Editable_OpenView_GoToLastRow_ActionReadsRec()
    // CLAIM: host with only OnOpenPage, a page procedure sets CurrPage.Editable to true, OpenView, GoToRecord to the last row: Rec in the action of the empty part holds RC, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage; OnAfterGetCurrRecord of the part; the same for each row GoToRecord passes; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc OpenOnly";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(true, true);
        Host.OpenView();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | pcur=76860/RA/0 | pcur=76860/RB/0 | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcOpenOnly_NotEditable_OpenEdit_ActionReadsRec()
    // CLAIM: host with only OnOpenPage, a page procedure sets CurrPage.Editable to false, OpenEdit: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc OpenOnly";
    begin
        InitializeThree(false, true);
        Host.OpenEdit();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcOpenOnly_NotEditable_OpenEdit_GoToLastRow_ActionReadsRec()
    // CLAIM: host with only OnOpenPage, a page procedure sets CurrPage.Editable to false, OpenEdit, GoToRecord to the last row: Rec in the action of the empty part holds RC, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage; OnAfterGetCurrRecord of the part; the same for each row GoToRecord passes; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc OpenOnly";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, true);
        Host.OpenEdit();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | pcur=76860/RA/0 | pcur=76860/RB/0 | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcOpenOnly_NotEditable_OpenView_ActionReadsRec()
    // CLAIM: host with only OnOpenPage, a page procedure sets CurrPage.Editable to false, OpenView: Rec in the action of the empty part holds RA, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage; OnAfterGetCurrRecord of the part; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc OpenOnly";
    begin
        InitializeThree(false, true);
        Host.OpenView();
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RA/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | pcur=76860/RA/0 | act=76860/RA/0/ | pcur=76860/RA/0');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyPart_ProcOpenOnly_NotEditable_OpenView_GoToLastRow_ActionReadsRec()
    // CLAIM: host with only OnOpenPage, a page procedure sets CurrPage.Editable to false, OpenView, GoToRecord to the last row: Rec in the action of the empty part holds RC, the "Ref Code" of the host row; Editable() is No. Order: OnOpenPage; OnAfterGetCurrRecord of the part; the same for each row GoToRecord passes; the action; OnAfterGetCurrRecord of the part.
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "PG EPT Proc OpenOnly";
        Head: Record "PG EPT Head";
    begin
        InitializeThree(false, true);
        Host.OpenView();
        Head.Get('C');
        Host.GoToRecord(Head);
        Host.Box.ReadRec.Invoke();
        Observer.Observe('action', Log.ActionLog());
        Observer.Observe('editable', Format(Host.Editable()));
        Observer.Observe('seq', Log.SeqLog());
        Host.Close();
        Observer.Expect('action', 'act=76860/RC/0/');
        Observer.Expect('editable', 'No');
        Observer.Expect('seq', 'open | pcur=76860/RA/0 | pcur=76860/RB/0 | pcur=76860/RC/0 | act=76860/RC/0/ | pcur=76860/RC/0');
        Observer.Verify();
    end;
}

// The answer the page procedure of the "PG EPT Proc *" hosts asks for: the Licensed flag of the setup, read in a codeunit.
codeunit 87396 "PG EPT Answer"
{
    procedure IsAllowed(Topic: Integer): Boolean
    var
        Setup: Record "PG EPT Setup";
    begin
        if Topic = 0 then
            exit(false);
        exit(Setup.IsLicensed());
    end;
}

// As "PG EPT Rep Both", but OnOpenPage calls a procedure of the page, which keeps the answer of a codeunit in a page variable and
// assigns it to CurrPage.Editable. The part has no Caption and no UpdatePropagation.
page 87397 "PG EPT Proc Both"
{
    PageType = List;
    SourceTable = "PG EPT Head";
    Caption = 'EPT Proc Both';
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(RefCtl; Rec."Ref Code") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Box; "PG EPT Part Doc")
            {
                ApplicationArea = All;
                SubPageLink = "Table ID" = const(Database::"PG EPT Head"), "No." = field("Ref Code");
            }
        }
    }

    trigger OnOpenPage()
    var
        Setup: Record "PG EPT Setup";
        Log: Codeunit "PG EPT Log";
    begin
        Log.AddSeq('open');
        SetEditable(1);
        Setup.ShowDisabledNotification();
    end;

    trigger OnAfterGetCurrRecord()
    var
        Setup: Record "PG EPT Setup";
        Log: Codeunit "PG EPT Log";
    begin
        Log.AddSeq('hcur');
        Setup.ShowDisabledNotification();
    end;

    var
        Answer: Codeunit "PG EPT Answer";
        IsAllowed: Boolean;

    internal procedure SetEditable(Topic: Integer)
    begin
        IsAllowed := Answer.IsAllowed(Topic);
        CurrPage.Editable := IsAllowed;
    end;
}

// As "PG EPT Proc Both" with an OnDrillDown on a field of the repeater that calls CurrPage.Update(true).
page 87398 "PG EPT Proc Drill"
{
    PageType = List;
    SourceTable = "PG EPT Head";
    Caption = 'EPT Proc Drill';
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(RefCtl; Rec."Ref Code")
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    var
                        Log: Codeunit "PG EPT Log";
                    begin
                        Log.AddSeq('dd');
                        CurrPage.Update(true);
                    end;
                }
            }
        }
        area(FactBoxes)
        {
            part(Box; "PG EPT Part Doc")
            {
                ApplicationArea = All;
                SubPageLink = "Table ID" = const(Database::"PG EPT Head"), "No." = field("Ref Code");
            }
        }
    }

    trigger OnOpenPage()
    var
        Setup: Record "PG EPT Setup";
        Log: Codeunit "PG EPT Log";
    begin
        Log.AddSeq('open');
        SetEditable(1);
        Setup.ShowDisabledNotification();
    end;

    trigger OnAfterGetCurrRecord()
    var
        Setup: Record "PG EPT Setup";
        Log: Codeunit "PG EPT Log";
    begin
        Log.AddSeq('hcur');
        Setup.ShowDisabledNotification();
    end;

    var
        Answer: Codeunit "PG EPT Answer";
        IsAllowed: Boolean;

    internal procedure SetEditable(Topic: Integer)
    begin
        IsAllowed := Answer.IsAllowed(Topic);
        CurrPage.Editable := IsAllowed;
    end;
}

// As "PG EPT Proc Both" with only OnOpenPage and no notification.
page 87399 "PG EPT Proc OpenOnly"
{
    PageType = List;
    SourceTable = "PG EPT Head";
    Caption = 'EPT Proc OpenOnly';
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Heads)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(RefCtl; Rec."Ref Code") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Box; "PG EPT Part Doc")
            {
                ApplicationArea = All;
                SubPageLink = "Table ID" = const(Database::"PG EPT Head"), "No." = field("Ref Code");
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PG EPT Log";
    begin
        Log.AddSeq('open');
        SetEditable(1);
    end;

    var
        Answer: Codeunit "PG EPT Answer";
        IsAllowed: Boolean;

    internal procedure SetEditable(Topic: Integer)
    begin
        IsAllowed := Answer.IsAllowed(Topic);
        CurrPage.Editable := IsAllowed;
    end;
}
