// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); tables 79804 and 79805 (PartEditableMatrix.al), 68004 (PartLockFixtures.al); own
//   pages 68029, 68049 to 68060 and codeunits 68013 (a SingleInstance switch) and 68014 (the tests)
// local object: the host page types, groups and part controls, the triggers and actions that lock a page and the calls
//   between two reads are what the tests measure.
// Probe (al-runner pull request 11844): the same answers under a group around the parts, after the variable turned twice
//   with no read between (actions, a validate of a host field, host moves, GoToRecord and GoToKey of the host), after New on a part, after a part cursor
//   walked past its rows, after a lock from a row trigger, on CardPart and no-source hosts; and on Card, Document, List,
//   ListPlus and Worksheet pages opened by DrillDown or Lookup: what the page, its fields, its Edit and View actions and a
//   hidden FlowField read.
// BC versions: 27, 28, 29

page 68029 "LT PLN Lines"
{
    PageType = ListPart;
    SourceTable = "LT PEM Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Quantity; Rec.Quantity) { ApplicationArea = All; }
                field(Free; FreeValue) { ApplicationArea = All; Caption = 'Free'; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LockPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Editable(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Mode.Locks('Part', 'Open') then
            CurrPage.Editable(false);
    end;

    trigger OnAfterGetRecord()
    begin
        FreeValue := Rec.Quantity;
        if Mode.Locks('Part', 'Row') then
            CurrPage.Editable(false);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Mode.Locks('Part', 'CurrRow') then
            CurrPage.Editable(false);
    end;

    var
        Mode: Codeunit "LT PLN Mode";
        FreeValue: Decimal;
}

page 68049 "LT PLN Card Part"
{
    PageType = CardPart;
    SourceTable = "LT PEM Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Quantity; Rec.Quantity) { ApplicationArea = All; }
                field(Free; FreeValue) { ApplicationArea = All; Caption = 'Free'; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LockPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Editable(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Mode.Locks('Part', 'Open') then
            CurrPage.Editable(false);
    end;

    trigger OnAfterGetRecord()
    begin
        FreeValue := Rec.Quantity;
        if Mode.Locks('Part', 'Row') then
            CurrPage.Editable(false);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Mode.Locks('Part', 'CurrRow') then
            CurrPage.Editable(false);
    end;

    var
        Mode: Codeunit "LT PLN Mode";
        FreeValue: Decimal;
}

page 68050 "LT PLN Card"
{
    PageType = Card;
    SourceTable = "LT PEM Head";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Turner; TurnerValue)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Flag := not Flag;
                end;
            }
            part(Plain; "LT PLN Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(EdFlag; "LT PLN Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnFlag; "LT PLN Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(Both; "LT PLN Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            group(GEd)
            {
                Editable = GroupFlag;
                part(GEdPlain; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
                part(GEdEdFlag; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(GEdEnFlag; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(GEdEdOff; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Editable = false;
                    SubPageLink = Head = field("No.");
                }
                part(GEdEnOff; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Enabled = false;
                    SubPageLink = Head = field("No.");
                }
                part(GEdEdOn; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Editable = true;
                    SubPageLink = Head = field("No.");
                }
            }
            group(GEn)
            {
                Enabled = GroupFlag;
                part(GEnPlain; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
                part(GEnEdFlag; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(GEnEnFlag; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(GEnEdOff; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Editable = false;
                    SubPageLink = Head = field("No.");
                }
                part(GEnEnOff; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Enabled = false;
                    SubPageLink = Head = field("No.");
                }
                part(GEnEnOn; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Enabled = true;
                    SubPageLink = Head = field("No.");
                }
            }
            group(LEd)
            {
                Editable = false;
                part(LEdPlain; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
                part(LEdEdFlag; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(LEdEnFlag; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(LEdEdOn; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Editable = true;
                    SubPageLink = Head = field("No.");
                }
            }
            group(LEn)
            {
                Enabled = false;
                part(LEnPlain; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
                part(LEnEdFlag; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(LEnEnOn; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Enabled = true;
                    SubPageLink = Head = field("No.");
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(TurnFlag)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Flag := not Flag;
                end;
            }
            action(TurnGroup)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    GroupFlag := not GroupFlag;
                end;
            }
            action(LockHost)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Editable(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Flag := Mode.GetFlag();
        GroupFlag := Mode.GetGroupFlag();
        if Mode.Locks('Host', 'Open') then
            CurrPage.Editable(false);
    end;

    trigger OnAfterGetRecord()
    begin
        if Mode.Locks('Host', 'Row') then
            CurrPage.Editable(false);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Mode.MoveTurns() then
            Flag := Mode.GetFlag() <> (Rec."No." = 'H2');
        if Mode.Locks('Host', 'CurrRow') then
            CurrPage.Editable(false);
    end;

    var
        Mode: Codeunit "LT PLN Mode";
        Flag: Boolean;
        GroupFlag: Boolean;
        TurnerValue: Integer;
}

page 68051 "LT PLN Document"
{
    PageType = Document;
    SourceTable = "LT PEM Head";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Turner; TurnerValue)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Flag := not Flag;
                end;
            }
            part(Plain; "LT PLN Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(EdFlag; "LT PLN Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnFlag; "LT PLN Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(Both; "LT PLN Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            group(GEd)
            {
                Editable = GroupFlag;
                part(GEdPlain; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
                part(GEdEdFlag; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(GEdEnFlag; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(GEdEdOff; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Editable = false;
                    SubPageLink = Head = field("No.");
                }
                part(GEdEnOff; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Enabled = false;
                    SubPageLink = Head = field("No.");
                }
                part(GEdEdOn; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Editable = true;
                    SubPageLink = Head = field("No.");
                }
            }
            group(GEn)
            {
                Enabled = GroupFlag;
                part(GEnPlain; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
                part(GEnEdFlag; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(GEnEnFlag; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(GEnEdOff; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Editable = false;
                    SubPageLink = Head = field("No.");
                }
                part(GEnEnOff; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Enabled = false;
                    SubPageLink = Head = field("No.");
                }
                part(GEnEnOn; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Enabled = true;
                    SubPageLink = Head = field("No.");
                }
            }
            group(LEd)
            {
                Editable = false;
                part(LEdPlain; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
                part(LEdEdFlag; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(LEdEnFlag; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(LEdEdOn; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Editable = true;
                    SubPageLink = Head = field("No.");
                }
            }
            group(LEn)
            {
                Enabled = false;
                part(LEnPlain; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
                part(LEnEdFlag; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(LEnEnOn; "LT PLN Lines")
                {
                    ApplicationArea = All;
                    Enabled = true;
                    SubPageLink = Head = field("No.");
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(TurnFlag)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Flag := not Flag;
                end;
            }
            action(TurnGroup)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    GroupFlag := not GroupFlag;
                end;
            }
            action(LockHost)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Editable(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Flag := Mode.GetFlag();
        GroupFlag := Mode.GetGroupFlag();
        if Mode.Locks('Host', 'Open') then
            CurrPage.Editable(false);
    end;

    trigger OnAfterGetRecord()
    begin
        if Mode.Locks('Host', 'Row') then
            CurrPage.Editable(false);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Mode.MoveTurns() then
            Flag := Mode.GetFlag() <> (Rec."No." = 'H2');
        if Mode.Locks('Host', 'CurrRow') then
            CurrPage.Editable(false);
    end;

    var
        Mode: Codeunit "LT PLN Mode";
        Flag: Boolean;
        GroupFlag: Boolean;
        TurnerValue: Integer;
}

page 68052 "LT PLN CardPartCard"
{
    PageType = Card;
    SourceTable = "LT PEM Head";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Turner; TurnerValue)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Flag := not Flag;
                end;
            }
            part(Plain; "LT PLN Card Part")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(EdOn; "LT PLN Card Part")
            {
                ApplicationArea = All;
                Editable = true;
                SubPageLink = Head = field("No.");
            }
            part(EdFlag; "LT PLN Card Part")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnFlag; "LT PLN Card Part")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdOff; "LT PLN Card Part")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
            part(EnOff; "LT PLN Card Part")
            {
                ApplicationArea = All;
                Enabled = false;
                SubPageLink = Head = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(TurnFlag)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Flag := not Flag;
                end;
            }
            action(TurnGroup)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    GroupFlag := not GroupFlag;
                end;
            }
            action(LockHost)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Editable(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Flag := Mode.GetFlag();
        GroupFlag := Mode.GetGroupFlag();
        if Mode.Locks('Host', 'Open') then
            CurrPage.Editable(false);
    end;

    trigger OnAfterGetRecord()
    begin
        if Mode.Locks('Host', 'Row') then
            CurrPage.Editable(false);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Mode.MoveTurns() then
            Flag := Mode.GetFlag() <> (Rec."No." = 'H2');
        if Mode.Locks('Host', 'CurrRow') then
            CurrPage.Editable(false);
    end;

    var
        Mode: Codeunit "LT PLN Mode";
        Flag: Boolean;
        GroupFlag: Boolean;
        TurnerValue: Integer;
}

page 68053 "LT PLN NoSource"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Turner; TurnerValue)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Flag := not Flag;
                end;
            }
            part(Plain; "LT PLN Lines")
            {
                ApplicationArea = All;
            }
            part(EdOn; "LT PLN Lines")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(EdFlag; "LT PLN Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
            }
            part(EnFlag; "LT PLN Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
            }
            part(EdOff; "LT PLN Lines")
            {
                ApplicationArea = All;
                Editable = false;
            }
            part(EnOff; "LT PLN Lines")
            {
                ApplicationArea = All;
                Enabled = false;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(TurnFlag)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Flag := not Flag;
                end;
            }
            action(TurnGroup)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    GroupFlag := not GroupFlag;
                end;
            }
            action(LockHost)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Editable(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Flag := Mode.GetFlag();
        GroupFlag := Mode.GetGroupFlag();
        if Mode.Locks('Host', 'Open') then
            CurrPage.Editable(false);
    end;

    var
        Mode: Codeunit "LT PLN Mode";
        Flag: Boolean;
        GroupFlag: Boolean;
        TurnerValue: Integer;
}

page 68054 "LT PLN NoSourceOff"
{
    PageType = Card;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Turner; TurnerValue)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Flag := not Flag;
                end;
            }
            part(Plain; "LT PLN Lines")
            {
                ApplicationArea = All;
            }
            part(EdOn; "LT PLN Lines")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(EdFlag; "LT PLN Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
            }
            part(EnFlag; "LT PLN Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
            }
            part(EdOff; "LT PLN Lines")
            {
                ApplicationArea = All;
                Editable = false;
            }
            part(EnOff; "LT PLN Lines")
            {
                ApplicationArea = All;
                Enabled = false;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(TurnFlag)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Flag := not Flag;
                end;
            }
            action(TurnGroup)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    GroupFlag := not GroupFlag;
                end;
            }
            action(LockHost)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Editable(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Flag := Mode.GetFlag();
        GroupFlag := Mode.GetGroupFlag();
        if Mode.Locks('Host', 'Open') then
            CurrPage.Editable(false);
    end;

    var
        Mode: Codeunit "LT PLN Mode";
        Flag: Boolean;
        GroupFlag: Boolean;
        TurnerValue: Integer;
}

page 68055 "LT PLN Mode Card"
{
    PageType = Card;
    SourceTable = "LT PLN Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(OpenF; Rec.Open) { ApplicationArea = All; }
                field(Free; FreeValue) { ApplicationArea = All; }
                field(Hidden; Rec."Line Count") { ApplicationArea = All; Visible = false; }
                field(CountSeen; CountSeenValue) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Mode.Put(Mode.YN(CurrPage.Editable()));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CountSeenValue := Rec."Line Count";
    end;

    var
        Mode: Codeunit "LT PLN Mode";
        FreeValue: Integer;
        CountSeenValue: Integer;
}

page 68056 "LT PLN Mode Document"
{
    PageType = Document;
    SourceTable = "LT PLN Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(OpenF; Rec.Open) { ApplicationArea = All; }
                field(Free; FreeValue) { ApplicationArea = All; }
                field(Hidden; Rec."Line Count") { ApplicationArea = All; Visible = false; }
                field(CountSeen; CountSeenValue) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Mode.Put(Mode.YN(CurrPage.Editable()));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CountSeenValue := Rec."Line Count";
    end;

    var
        Mode: Codeunit "LT PLN Mode";
        FreeValue: Integer;
        CountSeenValue: Integer;
}

page 68057 "LT PLN Mode List"
{
    PageType = List;
    SourceTable = "LT PLN Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(OpenF; Rec.Open) { ApplicationArea = All; }
                field(Free; FreeValue) { ApplicationArea = All; }
                field(Hidden; Rec."Line Count") { ApplicationArea = All; Visible = false; }
                field(CountSeen; CountSeenValue) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Mode.Put(Mode.YN(CurrPage.Editable()));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CountSeenValue := Rec."Line Count";
    end;

    var
        Mode: Codeunit "LT PLN Mode";
        FreeValue: Integer;
        CountSeenValue: Integer;
}

page 68058 "LT PLN Mode ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT PLN Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(OpenF; Rec.Open) { ApplicationArea = All; }
                field(Free; FreeValue) { ApplicationArea = All; }
                field(Hidden; Rec."Line Count") { ApplicationArea = All; Visible = false; }
                field(CountSeen; CountSeenValue) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Mode.Put(Mode.YN(CurrPage.Editable()));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CountSeenValue := Rec."Line Count";
    end;

    var
        Mode: Codeunit "LT PLN Mode";
        FreeValue: Integer;
        CountSeenValue: Integer;
}

page 68059 "LT PLN Mode Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT PLN Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(OpenF; Rec.Open) { ApplicationArea = All; }
                field(Free; FreeValue) { ApplicationArea = All; }
                field(Hidden; Rec."Line Count") { ApplicationArea = All; Visible = false; }
                field(CountSeen; CountSeenValue) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Mode.Put(Mode.YN(CurrPage.Editable()));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CountSeenValue := Rec."Line Count";
    end;

    var
        Mode: Codeunit "LT PLN Mode";
        FreeValue: Integer;
        CountSeenValue: Integer;
}

page 68060 "LT PLN Caller"
{
    PageType = Card;
    SourceTable = "LT PEM Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(DrillCard; Rec.Quantity) { ApplicationArea = All; DrillDownPageId = "LT PLN Mode Card"; }
            field(LookupCard; Rec.Head) { ApplicationArea = All; TableRelation = "LT PLN Head"; LookupPageId = "LT PLN Mode Card"; }
            field(DrillDocument; Rec.Quantity) { ApplicationArea = All; DrillDownPageId = "LT PLN Mode Document"; }
            field(LookupDocument; Rec.Head) { ApplicationArea = All; TableRelation = "LT PLN Head"; LookupPageId = "LT PLN Mode Document"; }
            field(DrillList; Rec.Quantity) { ApplicationArea = All; DrillDownPageId = "LT PLN Mode List"; }
            field(LookupList; Rec.Head) { ApplicationArea = All; TableRelation = "LT PLN Head"; LookupPageId = "LT PLN Mode List"; }
            field(DrillListPlus; Rec.Quantity) { ApplicationArea = All; DrillDownPageId = "LT PLN Mode ListPlus"; }
            field(LookupListPlus; Rec.Head) { ApplicationArea = All; TableRelation = "LT PLN Head"; LookupPageId = "LT PLN Mode ListPlus"; }
            field(DrillWorksheet; Rec.Quantity) { ApplicationArea = All; DrillDownPageId = "LT PLN Mode Worksheet"; }
            field(LookupWorksheet; Rec.Head) { ApplicationArea = All; TableRelation = "LT PLN Head"; LookupPageId = "LT PLN Mode Worksheet"; }
        }
    }
}

codeunit 68013 "LT PLN Mode"
{
    SingleInstance = true;

    var
        FlagValue: Boolean;
        GroupFlagValue: Boolean;
        HostLock: Text;
        PartLock: Text;
        PartName: Text;
        Steps: Text;
        Result: Text;

    procedure Start(NewHostLock: Text; NewPartLock: Text; NewSteps: Text; NewPartName: Text)
    begin
        HostLock := NewHostLock;
        PartLock := NewPartLock;
        Steps := NewSteps;
        PartName := NewPartName;
        Result := '';
    end;

    procedure SetFlags(NewFlag: Boolean; NewGroupFlag: Boolean)
    begin
        FlagValue := NewFlag;
        GroupFlagValue := NewGroupFlag;
        Result := '';
    end;

    procedure GetFlag(): Boolean
    begin
        exit(FlagValue);
    end;

    procedure GetGroupFlag(): Boolean
    begin
        exit(GroupFlagValue);
    end;

    procedure GetSteps(): Text
    begin
        exit(Steps);
    end;

    procedure MoveTurns(): Boolean
    begin
        exit((StrPos(Steps, 'Move') > 0) or (StrPos(Steps, 'GoTo') > 0));
    end;

    procedure Locks(Page: Text; When: Text): Boolean
    begin
        if Page = 'Host' then
            exit(HostLock = When);
        exit(PartLock = When);
    end;

    procedure Asks(Part: Text): Boolean
    begin
        exit((PartName = '') or (PartName = Part));
    end;

    procedure Put(Value: Text)
    begin
        Result += Value;
    end;

    procedure YN(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;

    procedure Take(): Text
    begin
        exit(Result);
    end;
}

codeunit 68014 "LT PLN Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mode: Codeunit "LT PLN Mode";

    local procedure Initialize(var Head: Record "LT PEM Head"; var CallerLine: Record "LT PEM Line"; WithRow: Boolean)
    begin
        CallerLine.DeleteAll(false);
        Head.DeleteAll(false);
        Head.Init();
        Head."No." := 'H1';
        Head.Insert(false);
        CallerLine.Init();
        CallerLine."No." := 'L1';
        CallerLine.Quantity := 1;
        if WithRow then
            CallerLine.Head := 'H1';
        CallerLine.Insert(false);
        if not Mode.MoveTurns() then
            exit;
        Head."No." := 'H2';
        Head.Insert(false);
        Head."No." := 'H1';
        CallerLine."No." := 'L2';
        if WithRow then
            CallerLine.Head := 'H2';
        CallerLine.Insert(false);
    end;

    local procedure ReadCard(var Host: TestPage "LT PLN Card")
    begin
        if Mode.Asks('Plain') then
            Mode.Put(' ' + Mode.YN(Host.Plain.Quantity.Editable()) + Mode.YN(Host.Plain.Quantity.Enabled()) + Mode.YN(Host.Plain.Free.Editable()));
        if Mode.Asks('EdFlag') then
            Mode.Put(' ' + Mode.YN(Host.EdFlag.Quantity.Editable()) + Mode.YN(Host.EdFlag.Quantity.Enabled()) + Mode.YN(Host.EdFlag.Free.Editable()));
        if Mode.Asks('EnFlag') then
            Mode.Put(' ' + Mode.YN(Host.EnFlag.Quantity.Editable()) + Mode.YN(Host.EnFlag.Quantity.Enabled()) + Mode.YN(Host.EnFlag.Free.Editable()));
        if Mode.Asks('Both') then
            Mode.Put(' ' + Mode.YN(Host.Both.Quantity.Editable()) + Mode.YN(Host.Both.Quantity.Enabled()) + Mode.YN(Host.Both.Free.Editable()));
        if Mode.Asks('GEdPlain') then
            Mode.Put(' ' + Mode.YN(Host.GEdPlain.Quantity.Editable()) + Mode.YN(Host.GEdPlain.Quantity.Enabled()) + Mode.YN(Host.GEdPlain.Free.Editable()));
        if Mode.Asks('GEdEdFlag') then
            Mode.Put(' ' + Mode.YN(Host.GEdEdFlag.Quantity.Editable()) + Mode.YN(Host.GEdEdFlag.Quantity.Enabled()) + Mode.YN(Host.GEdEdFlag.Free.Editable()));
        if Mode.Asks('GEdEnFlag') then
            Mode.Put(' ' + Mode.YN(Host.GEdEnFlag.Quantity.Editable()) + Mode.YN(Host.GEdEnFlag.Quantity.Enabled()) + Mode.YN(Host.GEdEnFlag.Free.Editable()));
        if Mode.Asks('GEdEdOff') then
            Mode.Put(' ' + Mode.YN(Host.GEdEdOff.Quantity.Editable()) + Mode.YN(Host.GEdEdOff.Quantity.Enabled()) + Mode.YN(Host.GEdEdOff.Free.Editable()));
        if Mode.Asks('GEdEnOff') then
            Mode.Put(' ' + Mode.YN(Host.GEdEnOff.Quantity.Editable()) + Mode.YN(Host.GEdEnOff.Quantity.Enabled()) + Mode.YN(Host.GEdEnOff.Free.Editable()));
        if Mode.Asks('GEdEdOn') then
            Mode.Put(' ' + Mode.YN(Host.GEdEdOn.Quantity.Editable()) + Mode.YN(Host.GEdEdOn.Quantity.Enabled()) + Mode.YN(Host.GEdEdOn.Free.Editable()));
        if Mode.Asks('GEnPlain') then
            Mode.Put(' ' + Mode.YN(Host.GEnPlain.Quantity.Editable()) + Mode.YN(Host.GEnPlain.Quantity.Enabled()) + Mode.YN(Host.GEnPlain.Free.Editable()));
        if Mode.Asks('GEnEdFlag') then
            Mode.Put(' ' + Mode.YN(Host.GEnEdFlag.Quantity.Editable()) + Mode.YN(Host.GEnEdFlag.Quantity.Enabled()) + Mode.YN(Host.GEnEdFlag.Free.Editable()));
        if Mode.Asks('GEnEnFlag') then
            Mode.Put(' ' + Mode.YN(Host.GEnEnFlag.Quantity.Editable()) + Mode.YN(Host.GEnEnFlag.Quantity.Enabled()) + Mode.YN(Host.GEnEnFlag.Free.Editable()));
        if Mode.Asks('GEnEdOff') then
            Mode.Put(' ' + Mode.YN(Host.GEnEdOff.Quantity.Editable()) + Mode.YN(Host.GEnEdOff.Quantity.Enabled()) + Mode.YN(Host.GEnEdOff.Free.Editable()));
        if Mode.Asks('GEnEnOff') then
            Mode.Put(' ' + Mode.YN(Host.GEnEnOff.Quantity.Editable()) + Mode.YN(Host.GEnEnOff.Quantity.Enabled()) + Mode.YN(Host.GEnEnOff.Free.Editable()));
        if Mode.Asks('GEnEnOn') then
            Mode.Put(' ' + Mode.YN(Host.GEnEnOn.Quantity.Editable()) + Mode.YN(Host.GEnEnOn.Quantity.Enabled()) + Mode.YN(Host.GEnEnOn.Free.Editable()));
        if Mode.Asks('LEdPlain') then
            Mode.Put(' ' + Mode.YN(Host.LEdPlain.Quantity.Editable()) + Mode.YN(Host.LEdPlain.Quantity.Enabled()) + Mode.YN(Host.LEdPlain.Free.Editable()));
        if Mode.Asks('LEdEdFlag') then
            Mode.Put(' ' + Mode.YN(Host.LEdEdFlag.Quantity.Editable()) + Mode.YN(Host.LEdEdFlag.Quantity.Enabled()) + Mode.YN(Host.LEdEdFlag.Free.Editable()));
        if Mode.Asks('LEdEnFlag') then
            Mode.Put(' ' + Mode.YN(Host.LEdEnFlag.Quantity.Editable()) + Mode.YN(Host.LEdEnFlag.Quantity.Enabled()) + Mode.YN(Host.LEdEnFlag.Free.Editable()));
        if Mode.Asks('LEdEdOn') then
            Mode.Put(' ' + Mode.YN(Host.LEdEdOn.Quantity.Editable()) + Mode.YN(Host.LEdEdOn.Quantity.Enabled()) + Mode.YN(Host.LEdEdOn.Free.Editable()));
        if Mode.Asks('LEnPlain') then
            Mode.Put(' ' + Mode.YN(Host.LEnPlain.Quantity.Editable()) + Mode.YN(Host.LEnPlain.Quantity.Enabled()) + Mode.YN(Host.LEnPlain.Free.Editable()));
        if Mode.Asks('LEnEdFlag') then
            Mode.Put(' ' + Mode.YN(Host.LEnEdFlag.Quantity.Editable()) + Mode.YN(Host.LEnEdFlag.Quantity.Enabled()) + Mode.YN(Host.LEnEdFlag.Free.Editable()));
        if Mode.Asks('LEnEnOn') then
            Mode.Put(' ' + Mode.YN(Host.LEnEnOn.Quantity.Editable()) + Mode.YN(Host.LEnEnOn.Quantity.Enabled()) + Mode.YN(Host.LEnEnOn.Free.Editable()));
        Mode.Put('|');
    end;

    local procedure LockCard(var Host: TestPage "LT PLN Card")
    begin
        if Mode.Asks('Plain') then
            Host.Plain.LockPart.Invoke();
        if Mode.Asks('EdFlag') then
            Host.EdFlag.LockPart.Invoke();
        if Mode.Asks('EnFlag') then
            Host.EnFlag.LockPart.Invoke();
        if Mode.Asks('Both') then
            Host.Both.LockPart.Invoke();
        if Mode.Asks('GEdPlain') then
            Host.GEdPlain.LockPart.Invoke();
        if Mode.Asks('GEdEdFlag') then
            Host.GEdEdFlag.LockPart.Invoke();
        if Mode.Asks('GEdEnFlag') then
            Host.GEdEnFlag.LockPart.Invoke();
        if Mode.Asks('GEdEdOff') then
            Host.GEdEdOff.LockPart.Invoke();
        if Mode.Asks('GEdEnOff') then
            Host.GEdEnOff.LockPart.Invoke();
        if Mode.Asks('GEdEdOn') then
            Host.GEdEdOn.LockPart.Invoke();
        if Mode.Asks('GEnPlain') then
            Host.GEnPlain.LockPart.Invoke();
        if Mode.Asks('GEnEdFlag') then
            Host.GEnEdFlag.LockPart.Invoke();
        if Mode.Asks('GEnEnFlag') then
            Host.GEnEnFlag.LockPart.Invoke();
        if Mode.Asks('GEnEdOff') then
            Host.GEnEdOff.LockPart.Invoke();
        if Mode.Asks('GEnEnOff') then
            Host.GEnEnOff.LockPart.Invoke();
        if Mode.Asks('GEnEnOn') then
            Host.GEnEnOn.LockPart.Invoke();
        if Mode.Asks('LEdPlain') then
            Host.LEdPlain.LockPart.Invoke();
        if Mode.Asks('LEdEdFlag') then
            Host.LEdEdFlag.LockPart.Invoke();
        if Mode.Asks('LEdEnFlag') then
            Host.LEdEnFlag.LockPart.Invoke();
        if Mode.Asks('LEdEdOn') then
            Host.LEdEdOn.LockPart.Invoke();
        if Mode.Asks('LEnPlain') then
            Host.LEnPlain.LockPart.Invoke();
        if Mode.Asks('LEnEdFlag') then
            Host.LEnEdFlag.LockPart.Invoke();
        if Mode.Asks('LEnEnOn') then
            Host.LEnEnOn.LockPart.Invoke();
    end;

    local procedure PastCard(var Host: TestPage "LT PLN Card")
    begin
        if Mode.Asks('Plain') then
            Mode.Put(Mode.YN(Host.Plain.Next()));
        if Mode.Asks('EdFlag') then
            Mode.Put(Mode.YN(Host.EdFlag.Next()));
        if Mode.Asks('EnFlag') then
            Mode.Put(Mode.YN(Host.EnFlag.Next()));
        if Mode.Asks('Both') then
            Mode.Put(Mode.YN(Host.Both.Next()));
        if Mode.Asks('GEdPlain') then
            Mode.Put(Mode.YN(Host.GEdPlain.Next()));
        if Mode.Asks('GEdEdFlag') then
            Mode.Put(Mode.YN(Host.GEdEdFlag.Next()));
        if Mode.Asks('GEdEnFlag') then
            Mode.Put(Mode.YN(Host.GEdEnFlag.Next()));
        if Mode.Asks('GEdEdOff') then
            Mode.Put(Mode.YN(Host.GEdEdOff.Next()));
        if Mode.Asks('GEdEnOff') then
            Mode.Put(Mode.YN(Host.GEdEnOff.Next()));
        if Mode.Asks('GEdEdOn') then
            Mode.Put(Mode.YN(Host.GEdEdOn.Next()));
        if Mode.Asks('GEnPlain') then
            Mode.Put(Mode.YN(Host.GEnPlain.Next()));
        if Mode.Asks('GEnEdFlag') then
            Mode.Put(Mode.YN(Host.GEnEdFlag.Next()));
        if Mode.Asks('GEnEnFlag') then
            Mode.Put(Mode.YN(Host.GEnEnFlag.Next()));
        if Mode.Asks('GEnEdOff') then
            Mode.Put(Mode.YN(Host.GEnEdOff.Next()));
        if Mode.Asks('GEnEnOff') then
            Mode.Put(Mode.YN(Host.GEnEnOff.Next()));
        if Mode.Asks('GEnEnOn') then
            Mode.Put(Mode.YN(Host.GEnEnOn.Next()));
        if Mode.Asks('LEdPlain') then
            Mode.Put(Mode.YN(Host.LEdPlain.Next()));
        if Mode.Asks('LEdEdFlag') then
            Mode.Put(Mode.YN(Host.LEdEdFlag.Next()));
        if Mode.Asks('LEdEnFlag') then
            Mode.Put(Mode.YN(Host.LEdEnFlag.Next()));
        if Mode.Asks('LEdEdOn') then
            Mode.Put(Mode.YN(Host.LEdEdOn.Next()));
        if Mode.Asks('LEnPlain') then
            Mode.Put(Mode.YN(Host.LEnPlain.Next()));
        if Mode.Asks('LEnEdFlag') then
            Mode.Put(Mode.YN(Host.LEnEdFlag.Next()));
        if Mode.Asks('LEnEnOn') then
            Mode.Put(Mode.YN(Host.LEnEnOn.Next()));
        Mode.Put('|');
    end;

    local procedure NewCard(var Host: TestPage "LT PLN Card")
    begin
        if Mode.Asks('Plain') then
            Host.Plain.New();
        if Mode.Asks('EdFlag') then
            Host.EdFlag.New();
        if Mode.Asks('EnFlag') then
            Host.EnFlag.New();
        if Mode.Asks('Both') then
            Host.Both.New();
        if Mode.Asks('GEdPlain') then
            Host.GEdPlain.New();
        if Mode.Asks('GEdEdFlag') then
            Host.GEdEdFlag.New();
        if Mode.Asks('GEdEnFlag') then
            Host.GEdEnFlag.New();
        if Mode.Asks('GEdEdOff') then
            Host.GEdEdOff.New();
        if Mode.Asks('GEdEnOff') then
            Host.GEdEnOff.New();
        if Mode.Asks('GEdEdOn') then
            Host.GEdEdOn.New();
        if Mode.Asks('GEnPlain') then
            Host.GEnPlain.New();
        if Mode.Asks('GEnEdFlag') then
            Host.GEnEdFlag.New();
        if Mode.Asks('GEnEnFlag') then
            Host.GEnEnFlag.New();
        if Mode.Asks('GEnEdOff') then
            Host.GEnEdOff.New();
        if Mode.Asks('GEnEnOff') then
            Host.GEnEnOff.New();
        if Mode.Asks('GEnEnOn') then
            Host.GEnEnOn.New();
        if Mode.Asks('LEdPlain') then
            Host.LEdPlain.New();
        if Mode.Asks('LEdEdFlag') then
            Host.LEdEdFlag.New();
        if Mode.Asks('LEdEnFlag') then
            Host.LEdEnFlag.New();
        if Mode.Asks('LEdEdOn') then
            Host.LEdEdOn.New();
        if Mode.Asks('LEnPlain') then
            Host.LEnPlain.New();
        if Mode.Asks('LEnEdFlag') then
            Host.LEnEdFlag.New();
        if Mode.Asks('LEnEnOn') then
            Host.LEnEnOn.New();
    end;

    local procedure UseCard(var Host: TestPage "LT PLN Card")
    var
        Head: Record "LT PEM Head";
        Step: Text;
    begin
        foreach Step in Mode.GetSteps().Split(' ') do
            case Step of
                'GoTo':
                    begin
                        Head.Get('H2');
                        Host.GoToRecord(Head);
                    end;
                'GoBack':
                    begin
                        Head.Get('H1');
                        Host.GoToRecord(Head);
                    end;
                'Read':
                    ReadCard(Host);
                'Flag':
                    Host.TurnFlag.Invoke();
                'Validate':
                    Host.Turner.SetValue(Host.Turner.AsInteger() + 1);
                'Move':
                    Host.Next();
                'Back':
                    Host.Previous();
                'MoveTo':
                    Host.GoToKey('H2');
                'MoveBackTo':
                    Host.GoToKey('H1');
                'Group':
                    Host.TurnGroup.Invoke();
                'LockHost':
                    Host.LockHost.Invoke();
                'LockParts':
                    LockCard(Host);
                'PastRows':
                    PastCard(Host);
                'PartsNew':
                    NewCard(Host);
            end;
    end;

    [ModalPageHandler]
    procedure ModalCard(var Host: TestPage "LT PLN Card")
    begin
        UseCard(Host);
    end;

    local procedure OpenEditCard(Flag: Boolean; GroupFlag: Boolean; WithRow: Boolean): Text
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        Host: TestPage "LT PLN Card";
    begin
        Initialize(Head, CallerLine, WithRow);
        Mode.SetFlags(Flag, GroupFlag);
        Host.OpenEdit();
        Host.GoToRecord(Head);
        UseCard(Host);
        Host.Close();
        exit(Mode.Take());
    end;

    local procedure OpenViewCard(Flag: Boolean; GroupFlag: Boolean; WithRow: Boolean): Text
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        Host: TestPage "LT PLN Card";
    begin
        Initialize(Head, CallerLine, WithRow);
        Mode.SetFlags(Flag, GroupFlag);
        Host.OpenView();
        Host.GoToRecord(Head);
        UseCard(Host);
        Host.Close();
        exit(Mode.Take());
    end;

    local procedure RunModalCard(Flag: Boolean; GroupFlag: Boolean; WithRow: Boolean): Text
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
    begin
        Initialize(Head, CallerLine, WithRow);
        Mode.SetFlags(Flag, GroupFlag);
        Page.RunModal(Page::"LT PLN Card", Head);
        exit(Mode.Take());
    end;

    local procedure ReadDocument(var Host: TestPage "LT PLN Document")
    begin
        if Mode.Asks('Plain') then
            Mode.Put(' ' + Mode.YN(Host.Plain.Quantity.Editable()) + Mode.YN(Host.Plain.Quantity.Enabled()) + Mode.YN(Host.Plain.Free.Editable()));
        if Mode.Asks('EdFlag') then
            Mode.Put(' ' + Mode.YN(Host.EdFlag.Quantity.Editable()) + Mode.YN(Host.EdFlag.Quantity.Enabled()) + Mode.YN(Host.EdFlag.Free.Editable()));
        if Mode.Asks('EnFlag') then
            Mode.Put(' ' + Mode.YN(Host.EnFlag.Quantity.Editable()) + Mode.YN(Host.EnFlag.Quantity.Enabled()) + Mode.YN(Host.EnFlag.Free.Editable()));
        if Mode.Asks('Both') then
            Mode.Put(' ' + Mode.YN(Host.Both.Quantity.Editable()) + Mode.YN(Host.Both.Quantity.Enabled()) + Mode.YN(Host.Both.Free.Editable()));
        if Mode.Asks('GEdPlain') then
            Mode.Put(' ' + Mode.YN(Host.GEdPlain.Quantity.Editable()) + Mode.YN(Host.GEdPlain.Quantity.Enabled()) + Mode.YN(Host.GEdPlain.Free.Editable()));
        if Mode.Asks('GEdEdFlag') then
            Mode.Put(' ' + Mode.YN(Host.GEdEdFlag.Quantity.Editable()) + Mode.YN(Host.GEdEdFlag.Quantity.Enabled()) + Mode.YN(Host.GEdEdFlag.Free.Editable()));
        if Mode.Asks('GEdEnFlag') then
            Mode.Put(' ' + Mode.YN(Host.GEdEnFlag.Quantity.Editable()) + Mode.YN(Host.GEdEnFlag.Quantity.Enabled()) + Mode.YN(Host.GEdEnFlag.Free.Editable()));
        if Mode.Asks('GEdEdOff') then
            Mode.Put(' ' + Mode.YN(Host.GEdEdOff.Quantity.Editable()) + Mode.YN(Host.GEdEdOff.Quantity.Enabled()) + Mode.YN(Host.GEdEdOff.Free.Editable()));
        if Mode.Asks('GEdEnOff') then
            Mode.Put(' ' + Mode.YN(Host.GEdEnOff.Quantity.Editable()) + Mode.YN(Host.GEdEnOff.Quantity.Enabled()) + Mode.YN(Host.GEdEnOff.Free.Editable()));
        if Mode.Asks('GEdEdOn') then
            Mode.Put(' ' + Mode.YN(Host.GEdEdOn.Quantity.Editable()) + Mode.YN(Host.GEdEdOn.Quantity.Enabled()) + Mode.YN(Host.GEdEdOn.Free.Editable()));
        if Mode.Asks('GEnPlain') then
            Mode.Put(' ' + Mode.YN(Host.GEnPlain.Quantity.Editable()) + Mode.YN(Host.GEnPlain.Quantity.Enabled()) + Mode.YN(Host.GEnPlain.Free.Editable()));
        if Mode.Asks('GEnEdFlag') then
            Mode.Put(' ' + Mode.YN(Host.GEnEdFlag.Quantity.Editable()) + Mode.YN(Host.GEnEdFlag.Quantity.Enabled()) + Mode.YN(Host.GEnEdFlag.Free.Editable()));
        if Mode.Asks('GEnEnFlag') then
            Mode.Put(' ' + Mode.YN(Host.GEnEnFlag.Quantity.Editable()) + Mode.YN(Host.GEnEnFlag.Quantity.Enabled()) + Mode.YN(Host.GEnEnFlag.Free.Editable()));
        if Mode.Asks('GEnEdOff') then
            Mode.Put(' ' + Mode.YN(Host.GEnEdOff.Quantity.Editable()) + Mode.YN(Host.GEnEdOff.Quantity.Enabled()) + Mode.YN(Host.GEnEdOff.Free.Editable()));
        if Mode.Asks('GEnEnOff') then
            Mode.Put(' ' + Mode.YN(Host.GEnEnOff.Quantity.Editable()) + Mode.YN(Host.GEnEnOff.Quantity.Enabled()) + Mode.YN(Host.GEnEnOff.Free.Editable()));
        if Mode.Asks('GEnEnOn') then
            Mode.Put(' ' + Mode.YN(Host.GEnEnOn.Quantity.Editable()) + Mode.YN(Host.GEnEnOn.Quantity.Enabled()) + Mode.YN(Host.GEnEnOn.Free.Editable()));
        if Mode.Asks('LEdPlain') then
            Mode.Put(' ' + Mode.YN(Host.LEdPlain.Quantity.Editable()) + Mode.YN(Host.LEdPlain.Quantity.Enabled()) + Mode.YN(Host.LEdPlain.Free.Editable()));
        if Mode.Asks('LEdEdFlag') then
            Mode.Put(' ' + Mode.YN(Host.LEdEdFlag.Quantity.Editable()) + Mode.YN(Host.LEdEdFlag.Quantity.Enabled()) + Mode.YN(Host.LEdEdFlag.Free.Editable()));
        if Mode.Asks('LEdEnFlag') then
            Mode.Put(' ' + Mode.YN(Host.LEdEnFlag.Quantity.Editable()) + Mode.YN(Host.LEdEnFlag.Quantity.Enabled()) + Mode.YN(Host.LEdEnFlag.Free.Editable()));
        if Mode.Asks('LEdEdOn') then
            Mode.Put(' ' + Mode.YN(Host.LEdEdOn.Quantity.Editable()) + Mode.YN(Host.LEdEdOn.Quantity.Enabled()) + Mode.YN(Host.LEdEdOn.Free.Editable()));
        if Mode.Asks('LEnPlain') then
            Mode.Put(' ' + Mode.YN(Host.LEnPlain.Quantity.Editable()) + Mode.YN(Host.LEnPlain.Quantity.Enabled()) + Mode.YN(Host.LEnPlain.Free.Editable()));
        if Mode.Asks('LEnEdFlag') then
            Mode.Put(' ' + Mode.YN(Host.LEnEdFlag.Quantity.Editable()) + Mode.YN(Host.LEnEdFlag.Quantity.Enabled()) + Mode.YN(Host.LEnEdFlag.Free.Editable()));
        if Mode.Asks('LEnEnOn') then
            Mode.Put(' ' + Mode.YN(Host.LEnEnOn.Quantity.Editable()) + Mode.YN(Host.LEnEnOn.Quantity.Enabled()) + Mode.YN(Host.LEnEnOn.Free.Editable()));
        Mode.Put('|');
    end;

    local procedure LockDocument(var Host: TestPage "LT PLN Document")
    begin
        if Mode.Asks('Plain') then
            Host.Plain.LockPart.Invoke();
        if Mode.Asks('EdFlag') then
            Host.EdFlag.LockPart.Invoke();
        if Mode.Asks('EnFlag') then
            Host.EnFlag.LockPart.Invoke();
        if Mode.Asks('Both') then
            Host.Both.LockPart.Invoke();
        if Mode.Asks('GEdPlain') then
            Host.GEdPlain.LockPart.Invoke();
        if Mode.Asks('GEdEdFlag') then
            Host.GEdEdFlag.LockPart.Invoke();
        if Mode.Asks('GEdEnFlag') then
            Host.GEdEnFlag.LockPart.Invoke();
        if Mode.Asks('GEdEdOff') then
            Host.GEdEdOff.LockPart.Invoke();
        if Mode.Asks('GEdEnOff') then
            Host.GEdEnOff.LockPart.Invoke();
        if Mode.Asks('GEdEdOn') then
            Host.GEdEdOn.LockPart.Invoke();
        if Mode.Asks('GEnPlain') then
            Host.GEnPlain.LockPart.Invoke();
        if Mode.Asks('GEnEdFlag') then
            Host.GEnEdFlag.LockPart.Invoke();
        if Mode.Asks('GEnEnFlag') then
            Host.GEnEnFlag.LockPart.Invoke();
        if Mode.Asks('GEnEdOff') then
            Host.GEnEdOff.LockPart.Invoke();
        if Mode.Asks('GEnEnOff') then
            Host.GEnEnOff.LockPart.Invoke();
        if Mode.Asks('GEnEnOn') then
            Host.GEnEnOn.LockPart.Invoke();
        if Mode.Asks('LEdPlain') then
            Host.LEdPlain.LockPart.Invoke();
        if Mode.Asks('LEdEdFlag') then
            Host.LEdEdFlag.LockPart.Invoke();
        if Mode.Asks('LEdEnFlag') then
            Host.LEdEnFlag.LockPart.Invoke();
        if Mode.Asks('LEdEdOn') then
            Host.LEdEdOn.LockPart.Invoke();
        if Mode.Asks('LEnPlain') then
            Host.LEnPlain.LockPart.Invoke();
        if Mode.Asks('LEnEdFlag') then
            Host.LEnEdFlag.LockPart.Invoke();
        if Mode.Asks('LEnEnOn') then
            Host.LEnEnOn.LockPart.Invoke();
    end;

    local procedure PastDocument(var Host: TestPage "LT PLN Document")
    begin
        if Mode.Asks('Plain') then
            Mode.Put(Mode.YN(Host.Plain.Next()));
        if Mode.Asks('EdFlag') then
            Mode.Put(Mode.YN(Host.EdFlag.Next()));
        if Mode.Asks('EnFlag') then
            Mode.Put(Mode.YN(Host.EnFlag.Next()));
        if Mode.Asks('Both') then
            Mode.Put(Mode.YN(Host.Both.Next()));
        if Mode.Asks('GEdPlain') then
            Mode.Put(Mode.YN(Host.GEdPlain.Next()));
        if Mode.Asks('GEdEdFlag') then
            Mode.Put(Mode.YN(Host.GEdEdFlag.Next()));
        if Mode.Asks('GEdEnFlag') then
            Mode.Put(Mode.YN(Host.GEdEnFlag.Next()));
        if Mode.Asks('GEdEdOff') then
            Mode.Put(Mode.YN(Host.GEdEdOff.Next()));
        if Mode.Asks('GEdEnOff') then
            Mode.Put(Mode.YN(Host.GEdEnOff.Next()));
        if Mode.Asks('GEdEdOn') then
            Mode.Put(Mode.YN(Host.GEdEdOn.Next()));
        if Mode.Asks('GEnPlain') then
            Mode.Put(Mode.YN(Host.GEnPlain.Next()));
        if Mode.Asks('GEnEdFlag') then
            Mode.Put(Mode.YN(Host.GEnEdFlag.Next()));
        if Mode.Asks('GEnEnFlag') then
            Mode.Put(Mode.YN(Host.GEnEnFlag.Next()));
        if Mode.Asks('GEnEdOff') then
            Mode.Put(Mode.YN(Host.GEnEdOff.Next()));
        if Mode.Asks('GEnEnOff') then
            Mode.Put(Mode.YN(Host.GEnEnOff.Next()));
        if Mode.Asks('GEnEnOn') then
            Mode.Put(Mode.YN(Host.GEnEnOn.Next()));
        if Mode.Asks('LEdPlain') then
            Mode.Put(Mode.YN(Host.LEdPlain.Next()));
        if Mode.Asks('LEdEdFlag') then
            Mode.Put(Mode.YN(Host.LEdEdFlag.Next()));
        if Mode.Asks('LEdEnFlag') then
            Mode.Put(Mode.YN(Host.LEdEnFlag.Next()));
        if Mode.Asks('LEdEdOn') then
            Mode.Put(Mode.YN(Host.LEdEdOn.Next()));
        if Mode.Asks('LEnPlain') then
            Mode.Put(Mode.YN(Host.LEnPlain.Next()));
        if Mode.Asks('LEnEdFlag') then
            Mode.Put(Mode.YN(Host.LEnEdFlag.Next()));
        if Mode.Asks('LEnEnOn') then
            Mode.Put(Mode.YN(Host.LEnEnOn.Next()));
        Mode.Put('|');
    end;

    local procedure NewDocument(var Host: TestPage "LT PLN Document")
    begin
        if Mode.Asks('Plain') then
            Host.Plain.New();
        if Mode.Asks('EdFlag') then
            Host.EdFlag.New();
        if Mode.Asks('EnFlag') then
            Host.EnFlag.New();
        if Mode.Asks('Both') then
            Host.Both.New();
        if Mode.Asks('GEdPlain') then
            Host.GEdPlain.New();
        if Mode.Asks('GEdEdFlag') then
            Host.GEdEdFlag.New();
        if Mode.Asks('GEdEnFlag') then
            Host.GEdEnFlag.New();
        if Mode.Asks('GEdEdOff') then
            Host.GEdEdOff.New();
        if Mode.Asks('GEdEnOff') then
            Host.GEdEnOff.New();
        if Mode.Asks('GEdEdOn') then
            Host.GEdEdOn.New();
        if Mode.Asks('GEnPlain') then
            Host.GEnPlain.New();
        if Mode.Asks('GEnEdFlag') then
            Host.GEnEdFlag.New();
        if Mode.Asks('GEnEnFlag') then
            Host.GEnEnFlag.New();
        if Mode.Asks('GEnEdOff') then
            Host.GEnEdOff.New();
        if Mode.Asks('GEnEnOff') then
            Host.GEnEnOff.New();
        if Mode.Asks('GEnEnOn') then
            Host.GEnEnOn.New();
        if Mode.Asks('LEdPlain') then
            Host.LEdPlain.New();
        if Mode.Asks('LEdEdFlag') then
            Host.LEdEdFlag.New();
        if Mode.Asks('LEdEnFlag') then
            Host.LEdEnFlag.New();
        if Mode.Asks('LEdEdOn') then
            Host.LEdEdOn.New();
        if Mode.Asks('LEnPlain') then
            Host.LEnPlain.New();
        if Mode.Asks('LEnEdFlag') then
            Host.LEnEdFlag.New();
        if Mode.Asks('LEnEnOn') then
            Host.LEnEnOn.New();
    end;

    local procedure UseDocument(var Host: TestPage "LT PLN Document")
    var
        Head: Record "LT PEM Head";
        Step: Text;
    begin
        foreach Step in Mode.GetSteps().Split(' ') do
            case Step of
                'GoTo':
                    begin
                        Head.Get('H2');
                        Host.GoToRecord(Head);
                    end;
                'GoBack':
                    begin
                        Head.Get('H1');
                        Host.GoToRecord(Head);
                    end;
                'Read':
                    ReadDocument(Host);
                'Flag':
                    Host.TurnFlag.Invoke();
                'Validate':
                    Host.Turner.SetValue(Host.Turner.AsInteger() + 1);
                'Move':
                    Host.Next();
                'Back':
                    Host.Previous();
                'MoveTo':
                    Host.GoToKey('H2');
                'MoveBackTo':
                    Host.GoToKey('H1');
                'Group':
                    Host.TurnGroup.Invoke();
                'LockHost':
                    Host.LockHost.Invoke();
                'LockParts':
                    LockDocument(Host);
                'PastRows':
                    PastDocument(Host);
                'PartsNew':
                    NewDocument(Host);
            end;
    end;

    [ModalPageHandler]
    procedure ModalDocument(var Host: TestPage "LT PLN Document")
    begin
        UseDocument(Host);
    end;

    local procedure OpenEditDocument(Flag: Boolean; GroupFlag: Boolean; WithRow: Boolean): Text
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        Host: TestPage "LT PLN Document";
    begin
        Initialize(Head, CallerLine, WithRow);
        Mode.SetFlags(Flag, GroupFlag);
        Host.OpenEdit();
        Host.GoToRecord(Head);
        UseDocument(Host);
        Host.Close();
        exit(Mode.Take());
    end;

    local procedure OpenViewDocument(Flag: Boolean; GroupFlag: Boolean; WithRow: Boolean): Text
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        Host: TestPage "LT PLN Document";
    begin
        Initialize(Head, CallerLine, WithRow);
        Mode.SetFlags(Flag, GroupFlag);
        Host.OpenView();
        Host.GoToRecord(Head);
        UseDocument(Host);
        Host.Close();
        exit(Mode.Take());
    end;

    local procedure RunModalDocument(Flag: Boolean; GroupFlag: Boolean; WithRow: Boolean): Text
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
    begin
        Initialize(Head, CallerLine, WithRow);
        Mode.SetFlags(Flag, GroupFlag);
        Page.RunModal(Page::"LT PLN Document", Head);
        exit(Mode.Take());
    end;

    local procedure ReadCardPartCard(var Host: TestPage "LT PLN CardPartCard")
    begin
        if Mode.Asks('Plain') then
            Mode.Put(' ' + Mode.YN(Host.Plain.Quantity.Editable()) + Mode.YN(Host.Plain.Quantity.Enabled()) + Mode.YN(Host.Plain.Free.Editable()));
        if Mode.Asks('EdOn') then
            Mode.Put(' ' + Mode.YN(Host.EdOn.Quantity.Editable()) + Mode.YN(Host.EdOn.Quantity.Enabled()) + Mode.YN(Host.EdOn.Free.Editable()));
        if Mode.Asks('EdFlag') then
            Mode.Put(' ' + Mode.YN(Host.EdFlag.Quantity.Editable()) + Mode.YN(Host.EdFlag.Quantity.Enabled()) + Mode.YN(Host.EdFlag.Free.Editable()));
        if Mode.Asks('EnFlag') then
            Mode.Put(' ' + Mode.YN(Host.EnFlag.Quantity.Editable()) + Mode.YN(Host.EnFlag.Quantity.Enabled()) + Mode.YN(Host.EnFlag.Free.Editable()));
        if Mode.Asks('EdOff') then
            Mode.Put(' ' + Mode.YN(Host.EdOff.Quantity.Editable()) + Mode.YN(Host.EdOff.Quantity.Enabled()) + Mode.YN(Host.EdOff.Free.Editable()));
        if Mode.Asks('EnOff') then
            Mode.Put(' ' + Mode.YN(Host.EnOff.Quantity.Editable()) + Mode.YN(Host.EnOff.Quantity.Enabled()) + Mode.YN(Host.EnOff.Free.Editable()));
        Mode.Put('|');
    end;

    local procedure LockCardPartCard(var Host: TestPage "LT PLN CardPartCard")
    begin
        if Mode.Asks('Plain') then
            Host.Plain.LockPart.Invoke();
        if Mode.Asks('EdOn') then
            Host.EdOn.LockPart.Invoke();
        if Mode.Asks('EdFlag') then
            Host.EdFlag.LockPart.Invoke();
        if Mode.Asks('EnFlag') then
            Host.EnFlag.LockPart.Invoke();
        if Mode.Asks('EdOff') then
            Host.EdOff.LockPart.Invoke();
        if Mode.Asks('EnOff') then
            Host.EnOff.LockPart.Invoke();
    end;

    local procedure UseCardPartCard(var Host: TestPage "LT PLN CardPartCard")
    var
        Step: Text;
    begin
        foreach Step in Mode.GetSteps().Split(' ') do
            case Step of
                'Read':
                    ReadCardPartCard(Host);
                'Flag':
                    Host.TurnFlag.Invoke();
                'Validate':
                    Host.Turner.SetValue(Host.Turner.AsInteger() + 1);
                'Move':
                    Host.Next();
                'Back':
                    Host.Previous();
                'MoveTo':
                    Host.GoToKey('H2');
                'MoveBackTo':
                    Host.GoToKey('H1');
                'Group':
                    Host.TurnGroup.Invoke();
                'LockHost':
                    Host.LockHost.Invoke();
                'LockParts':
                    LockCardPartCard(Host);
            end;
    end;

    [ModalPageHandler]
    procedure ModalCardPartCard(var Host: TestPage "LT PLN CardPartCard")
    begin
        UseCardPartCard(Host);
    end;

    local procedure OpenEditCardPartCard(Flag: Boolean; GroupFlag: Boolean; WithRow: Boolean): Text
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        Host: TestPage "LT PLN CardPartCard";
    begin
        Initialize(Head, CallerLine, WithRow);
        Mode.SetFlags(Flag, GroupFlag);
        Host.OpenEdit();
        Host.GoToRecord(Head);
        UseCardPartCard(Host);
        Host.Close();
        exit(Mode.Take());
    end;

    local procedure OpenViewCardPartCard(Flag: Boolean; GroupFlag: Boolean; WithRow: Boolean): Text
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        Host: TestPage "LT PLN CardPartCard";
    begin
        Initialize(Head, CallerLine, WithRow);
        Mode.SetFlags(Flag, GroupFlag);
        Host.OpenView();
        Host.GoToRecord(Head);
        UseCardPartCard(Host);
        Host.Close();
        exit(Mode.Take());
    end;

    local procedure RunModalCardPartCard(Flag: Boolean; GroupFlag: Boolean; WithRow: Boolean): Text
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
    begin
        Initialize(Head, CallerLine, WithRow);
        Mode.SetFlags(Flag, GroupFlag);
        Page.RunModal(Page::"LT PLN CardPartCard", Head);
        exit(Mode.Take());
    end;

    local procedure ReadNoSource(var Host: TestPage "LT PLN NoSource")
    begin
        if Mode.Asks('Plain') then
            Mode.Put(' ' + Mode.YN(Host.Plain.Quantity.Editable()) + Mode.YN(Host.Plain.Quantity.Enabled()) + Mode.YN(Host.Plain.Free.Editable()));
        if Mode.Asks('EdOn') then
            Mode.Put(' ' + Mode.YN(Host.EdOn.Quantity.Editable()) + Mode.YN(Host.EdOn.Quantity.Enabled()) + Mode.YN(Host.EdOn.Free.Editable()));
        if Mode.Asks('EdFlag') then
            Mode.Put(' ' + Mode.YN(Host.EdFlag.Quantity.Editable()) + Mode.YN(Host.EdFlag.Quantity.Enabled()) + Mode.YN(Host.EdFlag.Free.Editable()));
        if Mode.Asks('EnFlag') then
            Mode.Put(' ' + Mode.YN(Host.EnFlag.Quantity.Editable()) + Mode.YN(Host.EnFlag.Quantity.Enabled()) + Mode.YN(Host.EnFlag.Free.Editable()));
        if Mode.Asks('EdOff') then
            Mode.Put(' ' + Mode.YN(Host.EdOff.Quantity.Editable()) + Mode.YN(Host.EdOff.Quantity.Enabled()) + Mode.YN(Host.EdOff.Free.Editable()));
        if Mode.Asks('EnOff') then
            Mode.Put(' ' + Mode.YN(Host.EnOff.Quantity.Editable()) + Mode.YN(Host.EnOff.Quantity.Enabled()) + Mode.YN(Host.EnOff.Free.Editable()));
        Mode.Put('|');
    end;

    local procedure LockNoSource(var Host: TestPage "LT PLN NoSource")
    begin
        if Mode.Asks('Plain') then
            Host.Plain.LockPart.Invoke();
        if Mode.Asks('EdOn') then
            Host.EdOn.LockPart.Invoke();
        if Mode.Asks('EdFlag') then
            Host.EdFlag.LockPart.Invoke();
        if Mode.Asks('EnFlag') then
            Host.EnFlag.LockPart.Invoke();
        if Mode.Asks('EdOff') then
            Host.EdOff.LockPart.Invoke();
        if Mode.Asks('EnOff') then
            Host.EnOff.LockPart.Invoke();
    end;

    local procedure UseNoSource(var Host: TestPage "LT PLN NoSource")
    var
        Step: Text;
    begin
        foreach Step in Mode.GetSteps().Split(' ') do
            case Step of
                'Read':
                    ReadNoSource(Host);
                'Flag':
                    Host.TurnFlag.Invoke();
                'Validate':
                    Host.Turner.SetValue(Host.Turner.AsInteger() + 1);
                'Move':
                    Host.Next();
                'Back':
                    Host.Previous();
                'Group':
                    Host.TurnGroup.Invoke();
                'LockHost':
                    Host.LockHost.Invoke();
                'LockParts':
                    LockNoSource(Host);
            end;
    end;

    [ModalPageHandler]
    procedure ModalNoSource(var Host: TestPage "LT PLN NoSource")
    begin
        UseNoSource(Host);
    end;

    local procedure OpenEditNoSource(Flag: Boolean; GroupFlag: Boolean; WithRow: Boolean): Text
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        Host: TestPage "LT PLN NoSource";
    begin
        Initialize(Head, CallerLine, WithRow);
        Mode.SetFlags(Flag, GroupFlag);
        Host.OpenEdit();
        UseNoSource(Host);
        Host.Close();
        exit(Mode.Take());
    end;

    local procedure OpenViewNoSource(Flag: Boolean; GroupFlag: Boolean; WithRow: Boolean): Text
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        Host: TestPage "LT PLN NoSource";
    begin
        Initialize(Head, CallerLine, WithRow);
        Mode.SetFlags(Flag, GroupFlag);
        Host.OpenView();
        UseNoSource(Host);
        Host.Close();
        exit(Mode.Take());
    end;

    local procedure ReadNoSourceOff(var Host: TestPage "LT PLN NoSourceOff")
    begin
        if Mode.Asks('Plain') then
            Mode.Put(' ' + Mode.YN(Host.Plain.Quantity.Editable()) + Mode.YN(Host.Plain.Quantity.Enabled()) + Mode.YN(Host.Plain.Free.Editable()));
        if Mode.Asks('EdOn') then
            Mode.Put(' ' + Mode.YN(Host.EdOn.Quantity.Editable()) + Mode.YN(Host.EdOn.Quantity.Enabled()) + Mode.YN(Host.EdOn.Free.Editable()));
        if Mode.Asks('EdFlag') then
            Mode.Put(' ' + Mode.YN(Host.EdFlag.Quantity.Editable()) + Mode.YN(Host.EdFlag.Quantity.Enabled()) + Mode.YN(Host.EdFlag.Free.Editable()));
        if Mode.Asks('EnFlag') then
            Mode.Put(' ' + Mode.YN(Host.EnFlag.Quantity.Editable()) + Mode.YN(Host.EnFlag.Quantity.Enabled()) + Mode.YN(Host.EnFlag.Free.Editable()));
        if Mode.Asks('EdOff') then
            Mode.Put(' ' + Mode.YN(Host.EdOff.Quantity.Editable()) + Mode.YN(Host.EdOff.Quantity.Enabled()) + Mode.YN(Host.EdOff.Free.Editable()));
        if Mode.Asks('EnOff') then
            Mode.Put(' ' + Mode.YN(Host.EnOff.Quantity.Editable()) + Mode.YN(Host.EnOff.Quantity.Enabled()) + Mode.YN(Host.EnOff.Free.Editable()));
        Mode.Put('|');
    end;

    local procedure LockNoSourceOff(var Host: TestPage "LT PLN NoSourceOff")
    begin
        if Mode.Asks('Plain') then
            Host.Plain.LockPart.Invoke();
        if Mode.Asks('EdOn') then
            Host.EdOn.LockPart.Invoke();
        if Mode.Asks('EdFlag') then
            Host.EdFlag.LockPart.Invoke();
        if Mode.Asks('EnFlag') then
            Host.EnFlag.LockPart.Invoke();
        if Mode.Asks('EdOff') then
            Host.EdOff.LockPart.Invoke();
        if Mode.Asks('EnOff') then
            Host.EnOff.LockPart.Invoke();
    end;

    local procedure UseNoSourceOff(var Host: TestPage "LT PLN NoSourceOff")
    var
        Step: Text;
    begin
        foreach Step in Mode.GetSteps().Split(' ') do
            case Step of
                'Read':
                    ReadNoSourceOff(Host);
                'Flag':
                    Host.TurnFlag.Invoke();
                'Validate':
                    Host.Turner.SetValue(Host.Turner.AsInteger() + 1);
                'Move':
                    Host.Next();
                'Back':
                    Host.Previous();
                'Group':
                    Host.TurnGroup.Invoke();
                'LockHost':
                    Host.LockHost.Invoke();
                'LockParts':
                    LockNoSourceOff(Host);
            end;
    end;

    [ModalPageHandler]
    procedure ModalNoSourceOff(var Host: TestPage "LT PLN NoSourceOff")
    begin
        UseNoSourceOff(Host);
    end;

    local procedure OpenEditNoSourceOff(Flag: Boolean; GroupFlag: Boolean; WithRow: Boolean): Text
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        Host: TestPage "LT PLN NoSourceOff";
    begin
        Initialize(Head, CallerLine, WithRow);
        Mode.SetFlags(Flag, GroupFlag);
        Host.OpenEdit();
        UseNoSourceOff(Host);
        Host.Close();
        exit(Mode.Take());
    end;

    local procedure OpenViewNoSourceOff(Flag: Boolean; GroupFlag: Boolean; WithRow: Boolean): Text
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        Host: TestPage "LT PLN NoSourceOff";
    begin
        Initialize(Head, CallerLine, WithRow);
        Mode.SetFlags(Flag, GroupFlag);
        Host.OpenView();
        UseNoSourceOff(Host);
        Host.Close();
        exit(Mode.Take());
    end;

    [PageHandler]
    procedure DrillCardHandler(var Host: TestPage "LT PLN Mode Card")
    var
        Step: Text;
    begin
        foreach Step in Mode.GetSteps().Split(' ') do
            case Step of
                'Read':
                    Mode.Put(' ' + Mode.YN(Host.Editable()) + Mode.YN(Host.OpenF.Editable()) + Mode.YN(Host.Free.Editable()) + Mode.YN(Host.OpenF.Enabled()));
                'Count':
                    Mode.Put(' ' + Host.CountSeen.Value());
                'SetRec':
                    begin
                    Host.OpenF.SetValue(true);
                    Mode.Put(' ' + Host.OpenF.Value());
                end;
                'SetFree':
                    begin
                    Host.Free.SetValue(3);
                    Mode.Put(' ' + Host.Free.Value());
                end;
                'Actions':
                    Mode.Put(' ' + Mode.YN(Host.Edit().Enabled()) + Mode.YN(Host.View().Enabled()));
                'Edit':
                    Host.Edit().Invoke();
                'New':
                    Host.New();
                'Next':
                    Mode.Put(' ' + Mode.YN(Host.Next()));
            end;
    end;

    [ModalPageHandler]
    procedure LookupCardHandler(var Host: TestPage "LT PLN Mode Card")
    var
        Step: Text;
    begin
        foreach Step in Mode.GetSteps().Split(' ') do
            case Step of
                'Read':
                    Mode.Put(' ' + Mode.YN(Host.Editable()) + Mode.YN(Host.OpenF.Editable()) + Mode.YN(Host.Free.Editable()) + Mode.YN(Host.OpenF.Enabled()));
                'Count':
                    Mode.Put(' ' + Host.CountSeen.Value());
                'SetRec':
                    begin
                    Host.OpenF.SetValue(true);
                    Mode.Put(' ' + Host.OpenF.Value());
                end;
                'SetFree':
                    begin
                    Host.Free.SetValue(3);
                    Mode.Put(' ' + Host.Free.Value());
                end;
                'Actions':
                    Mode.Put(' ' + Mode.YN(Host.Edit().Enabled()) + Mode.YN(Host.View().Enabled()));
                'Edit':
                    Host.Edit().Invoke();
                'New':
                    Host.New();
                'Next':
                    Mode.Put(' ' + Mode.YN(Host.Next()));
            end;
    end;

    [PageHandler]
    procedure DrillDocumentHandler(var Host: TestPage "LT PLN Mode Document")
    var
        Step: Text;
    begin
        foreach Step in Mode.GetSteps().Split(' ') do
            case Step of
                'Read':
                    Mode.Put(' ' + Mode.YN(Host.Editable()) + Mode.YN(Host.OpenF.Editable()) + Mode.YN(Host.Free.Editable()) + Mode.YN(Host.OpenF.Enabled()));
                'Count':
                    Mode.Put(' ' + Host.CountSeen.Value());
                'SetRec':
                    begin
                    Host.OpenF.SetValue(true);
                    Mode.Put(' ' + Host.OpenF.Value());
                end;
                'SetFree':
                    begin
                    Host.Free.SetValue(3);
                    Mode.Put(' ' + Host.Free.Value());
                end;
                'Actions':
                    Mode.Put(' ' + Mode.YN(Host.Edit().Enabled()) + Mode.YN(Host.View().Enabled()));
                'Edit':
                    Host.Edit().Invoke();
                'New':
                    Host.New();
                'Next':
                    Mode.Put(' ' + Mode.YN(Host.Next()));
            end;
    end;

    [ModalPageHandler]
    procedure LookupDocumentHandler(var Host: TestPage "LT PLN Mode Document")
    var
        Step: Text;
    begin
        foreach Step in Mode.GetSteps().Split(' ') do
            case Step of
                'Read':
                    Mode.Put(' ' + Mode.YN(Host.Editable()) + Mode.YN(Host.OpenF.Editable()) + Mode.YN(Host.Free.Editable()) + Mode.YN(Host.OpenF.Enabled()));
                'Count':
                    Mode.Put(' ' + Host.CountSeen.Value());
                'SetRec':
                    begin
                    Host.OpenF.SetValue(true);
                    Mode.Put(' ' + Host.OpenF.Value());
                end;
                'SetFree':
                    begin
                    Host.Free.SetValue(3);
                    Mode.Put(' ' + Host.Free.Value());
                end;
                'Actions':
                    Mode.Put(' ' + Mode.YN(Host.Edit().Enabled()) + Mode.YN(Host.View().Enabled()));
                'Edit':
                    Host.Edit().Invoke();
                'New':
                    Host.New();
                'Next':
                    Mode.Put(' ' + Mode.YN(Host.Next()));
            end;
    end;

    [PageHandler]
    procedure DrillListHandler(var Host: TestPage "LT PLN Mode List")
    var
        Step: Text;
    begin
        foreach Step in Mode.GetSteps().Split(' ') do
            case Step of
                'Read':
                    Mode.Put(' ' + Mode.YN(Host.Editable()) + Mode.YN(Host.OpenF.Editable()) + Mode.YN(Host.Free.Editable()) + Mode.YN(Host.OpenF.Enabled()));
                'Count':
                    Mode.Put(' ' + Host.CountSeen.Value());
                'SetRec':
                    begin
                    Host.OpenF.SetValue(true);
                    Mode.Put(' ' + Host.OpenF.Value());
                end;
                'SetFree':
                    begin
                    Host.Free.SetValue(3);
                    Mode.Put(' ' + Host.Free.Value());
                end;
                'Actions':
                    Mode.Put(' ' + Mode.YN(Host.Edit().Enabled()) + Mode.YN(Host.View().Enabled()));
                'Edit':
                    Host.Edit().Invoke();
                'New':
                    Host.New();
                'Next':
                    Mode.Put(' ' + Mode.YN(Host.Next()));
            end;
    end;

    [ModalPageHandler]
    procedure LookupListHandler(var Host: TestPage "LT PLN Mode List")
    var
        Step: Text;
    begin
        foreach Step in Mode.GetSteps().Split(' ') do
            case Step of
                'Read':
                    Mode.Put(' ' + Mode.YN(Host.Editable()) + Mode.YN(Host.OpenF.Editable()) + Mode.YN(Host.Free.Editable()) + Mode.YN(Host.OpenF.Enabled()));
                'Count':
                    Mode.Put(' ' + Host.CountSeen.Value());
                'SetRec':
                    begin
                    Host.OpenF.SetValue(true);
                    Mode.Put(' ' + Host.OpenF.Value());
                end;
                'SetFree':
                    begin
                    Host.Free.SetValue(3);
                    Mode.Put(' ' + Host.Free.Value());
                end;
                'Actions':
                    Mode.Put(' ' + Mode.YN(Host.Edit().Enabled()) + Mode.YN(Host.View().Enabled()));
                'Edit':
                    Host.Edit().Invoke();
                'New':
                    Host.New();
                'Next':
                    Mode.Put(' ' + Mode.YN(Host.Next()));
            end;
    end;

    [PageHandler]
    procedure DrillListPlusHandler(var Host: TestPage "LT PLN Mode ListPlus")
    var
        Step: Text;
    begin
        foreach Step in Mode.GetSteps().Split(' ') do
            case Step of
                'Read':
                    Mode.Put(' ' + Mode.YN(Host.Editable()) + Mode.YN(Host.OpenF.Editable()) + Mode.YN(Host.Free.Editable()) + Mode.YN(Host.OpenF.Enabled()));
                'Count':
                    Mode.Put(' ' + Host.CountSeen.Value());
                'SetRec':
                    begin
                    Host.OpenF.SetValue(true);
                    Mode.Put(' ' + Host.OpenF.Value());
                end;
                'SetFree':
                    begin
                    Host.Free.SetValue(3);
                    Mode.Put(' ' + Host.Free.Value());
                end;
                'Actions':
                    Mode.Put(' ' + Mode.YN(Host.Edit().Enabled()) + Mode.YN(Host.View().Enabled()));
                'Edit':
                    Host.Edit().Invoke();
                'New':
                    Host.New();
                'Next':
                    Mode.Put(' ' + Mode.YN(Host.Next()));
            end;
    end;

    [ModalPageHandler]
    procedure LookupListPlusHandler(var Host: TestPage "LT PLN Mode ListPlus")
    var
        Step: Text;
    begin
        foreach Step in Mode.GetSteps().Split(' ') do
            case Step of
                'Read':
                    Mode.Put(' ' + Mode.YN(Host.Editable()) + Mode.YN(Host.OpenF.Editable()) + Mode.YN(Host.Free.Editable()) + Mode.YN(Host.OpenF.Enabled()));
                'Count':
                    Mode.Put(' ' + Host.CountSeen.Value());
                'SetRec':
                    begin
                    Host.OpenF.SetValue(true);
                    Mode.Put(' ' + Host.OpenF.Value());
                end;
                'SetFree':
                    begin
                    Host.Free.SetValue(3);
                    Mode.Put(' ' + Host.Free.Value());
                end;
                'Actions':
                    Mode.Put(' ' + Mode.YN(Host.Edit().Enabled()) + Mode.YN(Host.View().Enabled()));
                'Edit':
                    Host.Edit().Invoke();
                'New':
                    Host.New();
                'Next':
                    Mode.Put(' ' + Mode.YN(Host.Next()));
            end;
    end;

    [PageHandler]
    procedure DrillWorksheetHandler(var Host: TestPage "LT PLN Mode Worksheet")
    var
        Step: Text;
    begin
        foreach Step in Mode.GetSteps().Split(' ') do
            case Step of
                'Read':
                    Mode.Put(' ' + Mode.YN(Host.Editable()) + Mode.YN(Host.OpenF.Editable()) + Mode.YN(Host.Free.Editable()) + Mode.YN(Host.OpenF.Enabled()));
                'Count':
                    Mode.Put(' ' + Host.CountSeen.Value());
                'SetRec':
                    begin
                    Host.OpenF.SetValue(true);
                    Mode.Put(' ' + Host.OpenF.Value());
                end;
                'SetFree':
                    begin
                    Host.Free.SetValue(3);
                    Mode.Put(' ' + Host.Free.Value());
                end;
                'Actions':
                    Mode.Put(' ' + Mode.YN(Host.Edit().Enabled()) + Mode.YN(Host.View().Enabled()));
                'Edit':
                    Host.Edit().Invoke();
                'New':
                    Host.New();
                'Next':
                    Mode.Put(' ' + Mode.YN(Host.Next()));
            end;
    end;

    [ModalPageHandler]
    procedure LookupWorksheetHandler(var Host: TestPage "LT PLN Mode Worksheet")
    var
        Step: Text;
    begin
        foreach Step in Mode.GetSteps().Split(' ') do
            case Step of
                'Read':
                    Mode.Put(' ' + Mode.YN(Host.Editable()) + Mode.YN(Host.OpenF.Editable()) + Mode.YN(Host.Free.Editable()) + Mode.YN(Host.OpenF.Enabled()));
                'Count':
                    Mode.Put(' ' + Host.CountSeen.Value());
                'SetRec':
                    begin
                    Host.OpenF.SetValue(true);
                    Mode.Put(' ' + Host.OpenF.Value());
                end;
                'SetFree':
                    begin
                    Host.Free.SetValue(3);
                    Mode.Put(' ' + Host.Free.Value());
                end;
                'Actions':
                    Mode.Put(' ' + Mode.YN(Host.Edit().Enabled()) + Mode.YN(Host.View().Enabled()));
                'Edit':
                    Host.Edit().Invoke();
                'New':
                    Host.New();
                'Next':
                    Mode.Put(' ' + Mode.YN(Host.Next()));
            end;
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartOpen_ReadFlagReadFlagReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'Read Flag Read Flag Read Flag Read', '');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FTrow', ' NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN| NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN| NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN| NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN|');
        Observer.Expect('TTrow', ' NYN NYN NYN NYN NYN NYN NYN NYN NNN NYN NYN NYN NYN NYN NNN NYN NYN NYN NYN NYN NNN NNN NNN| NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN| NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN| NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartState_Card_RunModal_HostNone_PartOpen_ReadFlagReadFlagReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'Read Flag Read Flag Read Flag Read', '');
        Observer.Observe('FTrow', RunModalCard(false, true, true));
        Observer.Observe('TTrow', RunModalCard(true, true, true));
        Observer.Expect('FTrow', ' NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN| NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN| NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN| NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN|');
        Observer.Expect('TTrow', ' NYN NYN NYN NYN NYN NYN NYN NYN NNN NYN NYN NYN NYN NYN NNN NYN NYN NYN NYN NYN NNN NNN NNN| NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN| NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN| NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Document_OpenEdit_HostNone_PartOpen_ReadFlagReadFlagReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'Read Flag Read Flag Read Flag Read', '');
        Observer.Observe('FTrow', OpenEditDocument(false, true, true));
        Observer.Observe('TTrow', OpenEditDocument(true, true, true));
        Observer.Expect('FTrow', ' NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN| NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN| NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN| NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN|');
        Observer.Expect('TTrow', ' NYN NYN NYN NYN NYN NYN NYN NYN NNN NYN NYN NYN NYN NYN NNN NYN NYN NYN NYN NYN NNN NNN NNN| NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN| NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN| NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartState_Document_RunModal_HostNone_PartOpen_ReadFlagReadFlagReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'Read Flag Read Flag Read Flag Read', '');
        Observer.Observe('FTrow', RunModalDocument(false, true, true));
        Observer.Observe('TTrow', RunModalDocument(true, true, true));
        Observer.Expect('FTrow', ' NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN| NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN| NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN| NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN|');
        Observer.Expect('TTrow', ' NYN NYN NYN NYN NYN NYN NYN NYN NNN NYN NYN NYN NYN NYN NNN NYN NYN NYN NYN NYN NNN NNN NNN| NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN| NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN| NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartNone_ReadFlagReadFlagReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read Flag Read Flag Read Flag Read', '');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FTrow', ' YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY| YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY| YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY|');
        Observer.Expect('TTrow', ' YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY| YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartNone_ReadGroupReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read Group Read Flag Read', '');
        Observer.Observe('FFrow', OpenEditCard(false, false, true));
        Observer.Observe('TFrow', OpenEditCard(true, false, true));
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FFrow', ' YYY NYN YNY NNN NYN NYN NNN NYN NNN NYN YNY NNN YNY NNN YNY YNY NYN NYN NNN NYN YNY NNN YNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY| YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY|');
        Observer.Expect('TFrow', ' YYY YYY YYY YYY NYN NYN NYN NYN NNN NYN YNY YNY YNY NNN YNY YNY NYN NYN NYN NYN YNY YNY YNY| YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY|');
        Observer.Expect('FTrow', ' YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY| YYY NYN YNY NNN NYN NYN NNN NYN NNN NYN YNY NNN YNY NNN YNY YNY NYN NYN NNN NYN YNY NNN YNY| YYY YYY YYY YYY NYN NYN NYN NYN NNN NYN YNY YNY YNY NNN YNY YNY NYN NYN NYN NYN YNY YNY YNY|');
        Observer.Expect('TTrow', ' YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY| YYY YYY YYY YYY NYN NYN NYN NYN NNN NYN YNY YNY YNY NNN YNY YNY NYN NYN NYN NYN YNY YNY YNY| YYY NYN YNY NNN NYN NYN NNN NYN NNN NYN YNY NNN YNY NNN YNY YNY NYN NYN NNN NYN YNY NNN YNY|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartState_Card_RunModal_HostNone_PartNone_ReadGroupReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read Group Read Flag Read', '');
        Observer.Observe('FFrow', RunModalCard(false, false, true));
        Observer.Observe('TFrow', RunModalCard(true, false, true));
        Observer.Observe('FTrow', RunModalCard(false, true, true));
        Observer.Observe('TTrow', RunModalCard(true, true, true));
        Observer.Expect('FFrow', ' YYY NYN YNY NNN NYN NYN NNN NYN NNN NYN YNY NNN YNY NNN YNY YNY NYN NYN NNN NYN YNY NNN YNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY| YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY|');
        Observer.Expect('TFrow', ' YYY YYY YYY YYY NYN NYN NYN NYN NNN NYN YNY YNY YNY NNN YNY YNY NYN NYN NYN NYN YNY YNY YNY| YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY|');
        Observer.Expect('FTrow', ' YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY| YYY NYN YNY NNN NYN NYN NNN NYN NNN NYN YNY NNN YNY NNN YNY YNY NYN NYN NNN NYN YNY NNN YNY| YYY YYY YYY YYY NYN NYN NYN NYN NNN NYN YNY YNY YNY NNN YNY YNY NYN NYN NYN NYN YNY YNY YNY|');
        Observer.Expect('TTrow', ' YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY| YYY YYY YYY YYY NYN NYN NYN NYN NNN NYN YNY YNY YNY NNN YNY YNY NYN NYN NYN NYN YNY YNY YNY| YYY NYN YNY NNN NYN NYN NNN NYN NNN NYN YNY NNN YNY NNN YNY YNY NYN NYN NNN NYN YNY NNN YNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenView_HostNone_PartNone_ReadGroupReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read Group Read Flag Read', '');
        Observer.Observe('FFrow', OpenViewCard(false, false, true));
        Observer.Observe('TFrow', OpenViewCard(true, false, true));
        Observer.Observe('FTrow', OpenViewCard(false, true, true));
        Observer.Observe('TTrow', OpenViewCard(true, true, true));
        Observer.Expect('FFrow', ' NYY NYN NNY NNN NYN NYN NNN NYN NNN NYN NNY NNN NNY NNN NNY NNY NYN NYN NNN NYN NNY NNN NNY| NYY NYN NNY NNN NYY NYN NNY NYN NNY NYY NYY NYN NNY NYN NNY NYY NYN NYN NNN NYN NNY NNN NNY| NYY NYY NYY NYY NYY NYY NYY NYN NNY NYY NYY NYY NYY NYN NNY NYY NYN NYN NYN NYN NNY NNY NNY|');
        Observer.Expect('TFrow', ' NYY NYY NYY NYY NYN NYN NYN NYN NNN NYN NNY NNY NNY NNN NNY NNY NYN NYN NYN NYN NNY NNY NNY| NYY NYY NYY NYY NYY NYY NYY NYN NNY NYY NYY NYY NYY NYN NNY NYY NYN NYN NYN NYN NNY NNY NNY| NYY NYN NNY NNN NYY NYN NNY NYN NNY NYY NYY NYN NNY NYN NNY NYY NYN NYN NNN NYN NNY NNN NNY|');
        Observer.Expect('FTrow', ' NYY NYN NNY NNN NYY NYN NNY NYN NNY NYY NYY NYN NNY NYN NNY NYY NYN NYN NNN NYN NNY NNN NNY| NYY NYN NNY NNN NYN NYN NNN NYN NNN NYN NNY NNN NNY NNN NNY NNY NYN NYN NNN NYN NNY NNN NNY| NYY NYY NYY NYY NYN NYN NYN NYN NNN NYN NNY NNY NNY NNN NNY NNY NYN NYN NYN NYN NNY NNY NNY|');
        Observer.Expect('TTrow', ' NYY NYY NYY NYY NYY NYY NYY NYN NNY NYY NYY NYY NYY NYN NNY NYY NYN NYN NYN NYN NNY NNY NNY| NYY NYY NYY NYY NYN NYN NYN NYN NNN NYN NNY NNY NNY NNN NNY NNY NYN NYN NYN NYN NNY NNY NNY| NYY NYN NNY NNN NYN NYN NNN NYN NNN NYN NNY NNN NNY NNN NNY NNY NYN NYN NNN NYN NNY NNN NNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Document_OpenEdit_HostNone_PartNone_ReadGroupReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read Group Read Flag Read', '');
        Observer.Observe('FFrow', OpenEditDocument(false, false, true));
        Observer.Observe('TFrow', OpenEditDocument(true, false, true));
        Observer.Observe('FTrow', OpenEditDocument(false, true, true));
        Observer.Observe('TTrow', OpenEditDocument(true, true, true));
        Observer.Expect('FFrow', ' YYY NYN YNY NNN NYN NYN NNN NYN NNN NYN YNY NNN YNY NNN YNY YNY NYN NYN NNN NYN YNY NNN YNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY| YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY|');
        Observer.Expect('TFrow', ' YYY YYY YYY YYY NYN NYN NYN NYN NNN NYN YNY YNY YNY NNN YNY YNY NYN NYN NYN NYN YNY YNY YNY| YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY|');
        Observer.Expect('FTrow', ' YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY| YYY NYN YNY NNN NYN NYN NNN NYN NNN NYN YNY NNN YNY NNN YNY YNY NYN NYN NNN NYN YNY NNN YNY| YYY YYY YYY YYY NYN NYN NYN NYN NNN NYN YNY YNY YNY NNN YNY YNY NYN NYN NYN NYN YNY YNY YNY|');
        Observer.Expect('TTrow', ' YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY| YYY YYY YYY YYY NYN NYN NYN NYN NNN NYN YNY YNY YNY NNN YNY YNY NYN NYN NYN NYN YNY YNY YNY| YYY NYN YNY NNN NYN NYN NNN NYN NNN NYN YNY NNN YNY NNN YNY YNY NYN NYN NNN NYN YNY NNN YNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartOpen_ReadGroupReadGroupRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'Read Group Read Group Read', '');
        Observer.Observe('TFrow', OpenEditCard(true, false, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('TFrow', ' NYN NYN NYN NYN NYN NYN NYN NYN NNN NYN NNN NNN NNN NNN NNN NNN NYN NYN NYN NYN NNN NNN NNN| NYN NYN NYN NYN YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN NNN NYN NYN NYN NYN NYN NNN NNN NNN| NYN NYN NYN NYN NYN NYN NYN NYN NNN NYN NNN NNN NNN NNN NNN NNN NYN NYN NYN NYN NNN NNN NNN|');
        Observer.Expect('TTrow', ' NYN NYN NYN NYN NYN NYN NYN NYN NNN NYN NYN NYN NYN NYN NNN NYN NYN NYN NYN NYN NNN NNN NNN| NYN NYN NYN NYN NYN NYN NYN NYN NNN NYN NNN NNN NNN NNN NNN NNN NYN NYN NYN NYN NNN NNN NNN| NYN NYN NYN NYN YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN NNN NYN NYN NYN NYN NYN NNN NNN NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartNone_PastRowsReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'PastRows Read Flag Read', '');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FTrow', 'YNYNYNYNYYYNYNYYNNNNYNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY| YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY|');
        Observer.Expect('TTrow', 'YYYYYYYNYYYYYNYYNNNNYYY| YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartState_Card_RunModal_HostNone_PartNone_PastRowsReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'PastRows Read Flag Read', '');
        Observer.Observe('FTrow', RunModalCard(false, true, true));
        Observer.Observe('TTrow', RunModalCard(true, true, true));
        Observer.Expect('FTrow', 'YNYNYNYNYYYNYNYYNNNNYNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY| YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY|');
        Observer.Expect('TTrow', 'YYYYYYYNYYYYYNYYNNNNYYY| YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartNone_LockHostReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'LockHost Read Flag Read', '');
        Observer.Observe('FFrow', OpenEditCard(false, false, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FFrow', ' YYY NYN YNY NNN NYN NYN NNN NYN NNN NYN YNY NNN YNY NNN YNY YNY NYN NYN NNN NYN YNY NNN YNY| YYY YYY YYY YYY NYN NYN NYN NYN NNN NYN YNY YNY YNY NNN YNY YNY NYN NYN NYN NYN YNY YNY YNY|');
        Observer.Expect('TTrow', ' YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartNone_LockPartsReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'LockParts Read Flag Read', '');
        Observer.Observe('FFrow', OpenEditCard(false, false, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FFrow', ' YYY NYN YNY NNN NYN NYN NNN NYN NNN NYN YNY NNN YNY NNN YNY YNY NYN NYN NNN NYN YNY NNN YNY| YYY YYY YYY YYY NYN NYN NYN NYN NNN NYN YNY YNY YNY NNN YNY YNY NYN NYN NYN NYN YNY YNY YNY|');
        Observer.Expect('TTrow', ' YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostRow_PartNone_ReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('Row', 'None', 'Read Flag Read', '');
        Observer.Observe('FFrow', OpenEditCard(false, false, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FFrow', ' YYY NYN YNY NNN NYN NYN NNN NYN NNN NYN YNY NNN YNY NNN YNY YNY NYN NYN NNN NYN YNY NNN YNY| YYY YYY YYY YYY NYN NYN NYN NYN NNN NYN YNY YNY YNY NNN YNY YNY NYN NYN NYN NYN YNY YNY YNY|');
        Observer.Expect('TTrow', ' YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostCurrRow_PartNone_ReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('CurrRow', 'None', 'Read Flag Read', '');
        Observer.Observe('FFrow', OpenEditCard(false, false, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FFrow', ' YYY NYN YNY NNN NYN NYN NNN NYN NNN NYN YNY NNN YNY NNN YNY YNY NYN NYN NNN NYN YNY NNN YNY| YYY YYY YYY YYY NYN NYN NYN NYN NNN NYN YNY YNY YNY NNN YNY YNY NYN NYN NYN NYN YNY YNY YNY|');
        Observer.Expect('TTrow', ' YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartRow_ReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Row', 'Read Flag Read', '');
        Observer.Observe('FFrow', OpenEditCard(false, false, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FFrow', ' YYY NYN YNY NNN NYN NYN NNN NYN NNN NYN YNY NNN YNY NNN YNY YNY NYN NYN NNN NYN YNY NNN YNY| YYY YYY YYY YYY NYN NYN NYN NYN NNN NYN YNY YNY YNY NNN YNY YNY NYN NYN NYN NYN YNY YNY YNY|');
        Observer.Expect('TTrow', ' YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartCurrRow_ReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'CurrRow', 'Read Flag Read', '');
        Observer.Observe('FFrow', OpenEditCard(false, false, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FFrow', ' YYY NYN YNY NNN NYN NYN NNN NYN NNN NYN YNY NNN YNY NNN YNY YNY NYN NYN NNN NYN YNY NNN YNY| YYY YYY YYY YYY NYN NYN NYN NYN NNN NYN YNY YNY YNY NNN YNY YNY NYN NYN NYN NYN YNY YNY YNY|');
        Observer.Expect('TTrow', ' YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_CardPartCard_OpenEdit_HostNone_PartNone_ReadLockHostRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read LockHost Read', '');
        Observer.Observe('FTrow', OpenEditCardPartCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCardPartCard(true, true, true));
        Observer.Observe('FTempty', OpenEditCardPartCard(false, true, false));
        Observer.Observe('TTempty', OpenEditCardPartCard(true, true, false));
        Observer.Expect('FTrow', ' YYY YYY NYN YNY NYN YNY| YYY YYY NYN YNY NYN YNY|');
        Observer.Expect('TTrow', ' YYY YYY YYY YYY NYN YNY| YYY YYY YYY YYY NYN YNY|');
        Observer.Expect('FTempty', ' NYY NYY NYN NNY NYN NNY| NYY NYY NYN NNY NYN NNY|');
        Observer.Expect('TTempty', ' NYY NYY NYY NYY NYN NNY| NYY NYY NYY NYY NYN NNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_CardPartCard_OpenEdit_HostNone_PartNone_LockPartsRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'LockParts Read', '');
        Observer.Observe('FTrow', OpenEditCardPartCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCardPartCard(true, true, true));
        Observer.Observe('FTempty', OpenEditCardPartCard(false, true, false));
        Observer.Observe('TTempty', OpenEditCardPartCard(true, true, false));
        Observer.Expect('FTrow', ' YYY YYY NYN YNY NYN YNY|');
        Observer.Expect('TTrow', ' YYY YYY YYY YYY NYN YNY|');
        Observer.Expect('FTempty', ' NYY NYY NYN NNY NYN NNY|');
        Observer.Expect('TTempty', ' NYY NYY NYY NYY NYN NNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_CardPartCard_OpenEdit_HostNone_PartOpen_ReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'Read Flag Read', '');
        Observer.Observe('FTrow', OpenEditCardPartCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCardPartCard(true, true, true));
        Observer.Observe('FTempty', OpenEditCardPartCard(false, true, false));
        Observer.Observe('TTempty', OpenEditCardPartCard(true, true, false));
        Observer.Expect('FTrow', ' NYN NYN NYN NNN NYN NNN| NYN NYN YYY NYN NYN NNN|');
        Observer.Expect('TTrow', ' NYN NYN NYN NYN NYN NNN| NYN NYN NYN NNN NYN NNN|');
        Observer.Expect('FTempty', ' NYN NYN NYN NNN NYN NNN| NYN NYN NYY NYN NYN NNN|');
        Observer.Expect('TTempty', ' NYN NYN NYN NYN NYN NNN| NYN NYN NYN NNN NYN NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_CardPartCard_OpenEdit_HostRow_PartNone_Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('Row', 'None', 'Read', '');
        Observer.Observe('FTrow', OpenEditCardPartCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCardPartCard(true, true, true));
        Observer.Observe('FTempty', OpenEditCardPartCard(false, true, false));
        Observer.Observe('TTempty', OpenEditCardPartCard(true, true, false));
        Observer.Expect('FTrow', ' YYY YYY NYN YNY NYN YNY|');
        Observer.Expect('TTrow', ' YYY YYY YYY YYY NYN YNY|');
        Observer.Expect('FTempty', ' NYY NYY NYN NNY NYN NNY|');
        Observer.Expect('TTempty', ' NYY NYY NYY NYY NYN NNY|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCardPartCard')]
    procedure PartState_CardPartCard_RunModal_HostNone_PartNone_ReadLockHostRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read LockHost Read', '');
        Observer.Observe('FTrow', RunModalCardPartCard(false, true, true));
        Observer.Observe('TTrow', RunModalCardPartCard(true, true, true));
        Observer.Observe('FTempty', RunModalCardPartCard(false, true, false));
        Observer.Observe('TTempty', RunModalCardPartCard(true, true, false));
        Observer.Expect('FTrow', ' YYY YYY NYN YNY NYN YNY| YYY YYY NYN YNY NYN YNY|');
        Observer.Expect('TTrow', ' YYY YYY YYY YYY NYN YNY| YYY YYY YYY YYY NYN YNY|');
        Observer.Expect('FTempty', ' NYY NYY NYN NNY NYN NNY| NYY NYY NYN NNY NYN NNY|');
        Observer.Expect('TTempty', ' NYY NYY NYY NYY NYN NNY| NYY NYY NYY NYY NYN NNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_NoSource_OpenEdit_HostNone_PartNone_ReadLockHostRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read LockHost Read', '');
        Observer.Observe('FTrow', OpenEditNoSource(false, true, true));
        Observer.Observe('TTrow', OpenEditNoSource(true, true, true));
        Observer.Expect('FTrow', ' YYY YYY NYN YNY NYN YNY| YYY YYY NYN YNY NYN YNY|');
        Observer.Expect('TTrow', ' YYY YYY YYY YYY NYN YNY| YYY YYY YYY YYY NYN YNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_NoSource_OpenEdit_HostNone_PartNone_LockPartsRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'LockParts Read', '');
        Observer.Observe('FTrow', OpenEditNoSource(false, true, true));
        Observer.Observe('TTrow', OpenEditNoSource(true, true, true));
        Observer.Expect('FTrow', ' YYY YYY NYN YNY NYN YNY|');
        Observer.Expect('TTrow', ' YYY YYY YYY YYY NYN YNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_NoSourceOff_OpenEdit_HostNone_PartNone_ReadLockHostRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read LockHost Read', '');
        Observer.Observe('FTrow', OpenEditNoSourceOff(false, true, true));
        Observer.Observe('TTrow', OpenEditNoSourceOff(true, true, true));
        Observer.Expect('FTrow', ' NYN NYN NYN NNN NYN NNN| NYN NYN NYN NNN NYN NNN|');
        Observer.Expect('TTrow', ' NYN NYN NYN NYN NYN NNN| NYN NYN NYN NYN NYN NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_NoSourceOff_OpenEdit_HostNone_PartNone_LockPartsRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'LockParts Read', '');
        Observer.Observe('FTrow', OpenEditNoSourceOff(false, true, true));
        Observer.Observe('TTrow', OpenEditNoSourceOff(true, true, true));
        Observer.Expect('FTrow', ' NYN NYN NYN NNN NYN NNN|');
        Observer.Expect('TTrow', ' NYN NYN NYN NYN NYN NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_NoSource_OpenView_HostNone_PartNone_ReadLockHostRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read LockHost Read', '');
        Observer.Observe('FTrow', OpenViewNoSource(false, true, true));
        Observer.Observe('TTrow', OpenViewNoSource(true, true, true));
        Observer.Expect('FTrow', ' YYY YYY NYN YNY NYN YNY| YYY YYY NYN YNY NYN YNY|');
        Observer.Expect('TTrow', ' YYY YYY YYY YYY NYN YNY| YYY YYY YYY YYY NYN YNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_NoSource_OpenView_HostNone_PartNone_LockPartsRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'LockParts Read', '');
        Observer.Observe('FTrow', OpenViewNoSource(false, true, true));
        Observer.Observe('TTrow', OpenViewNoSource(true, true, true));
        Observer.Expect('FTrow', ' YYY YYY NYN YNY NYN YNY|');
        Observer.Expect('TTrow', ' YYY YYY YYY YYY NYN YNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_NoSourceOff_OpenView_HostNone_PartNone_ReadLockHostRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read LockHost Read', '');
        Observer.Observe('FTrow', OpenViewNoSourceOff(false, true, true));
        Observer.Observe('TTrow', OpenViewNoSourceOff(true, true, true));
        Observer.Expect('FTrow', ' NYN NYN NYN NNN NYN NNN| NYN NYN NYN NNN NYN NNN|');
        Observer.Expect('TTrow', ' NYN NYN NYN NYN NYN NNN| NYN NYN NYN NYN NYN NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_NoSourceOff_OpenView_HostNone_PartNone_LockPartsRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'LockParts Read', '');
        Observer.Observe('FTrow', OpenViewNoSourceOff(false, true, true));
        Observer.Observe('TTrow', OpenViewNoSourceOff(true, true, true));
        Observer.Expect('FTrow', ' NYN NYN NYN NNN NYN NNN|');
        Observer.Expect('TTrow', ' NYN NYN NYN NYN NYN NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_NoSource_OpenView_HostNone_PartOpen_ReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'Read Flag Read', '');
        Observer.Observe('FTrow', OpenViewNoSource(false, true, true));
        Observer.Observe('TTrow', OpenViewNoSource(true, true, true));
        Observer.Expect('FTrow', ' YYY YYY NYN YNY NYN YNY| YYY YYY YYY YYY NYN YNY|');
        Observer.Expect('TTrow', ' YYY YYY YYY YYY NYN YNY| YYY YYY NYN YNY NYN YNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartOpen_FlagFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'Flag Flag Read', '');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FTrow', ' NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN|');
        Observer.Expect('TTrow', ' NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartOpen_ValidateRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'Validate Read', '');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FTrow', ' NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN|');
        Observer.Expect('TTrow', ' NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartOpen_ValidateValidateRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'Validate Validate Read', '');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FTrow', ' NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN|');
        Observer.Expect('TTrow', ' NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartOpen_MoveRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'Move Read', '');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FTrow', ' NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN|');
        Observer.Expect('TTrow', ' NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartOpen_MoveBackRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'Move Back Read', '');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FTrow', ' NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN|');
        Observer.Expect('TTrow', ' NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartState_Card_RunModal_HostNone_PartOpen_FlagFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'Flag Flag Read', '');
        Observer.Observe('FTrow', RunModalCard(false, true, true));
        Observer.Observe('TTrow', RunModalCard(true, true, true));
        Observer.Expect('FTrow', ' NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN|');
        Observer.Expect('TTrow', ' NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartState_Card_RunModal_HostNone_PartOpen_ValidateValidateRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'Validate Validate Read', '');
        Observer.Observe('FTrow', RunModalCard(false, true, true));
        Observer.Observe('TTrow', RunModalCard(true, true, true));
        Observer.Expect('FTrow', ' NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN|');
        Observer.Expect('TTrow', ' NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Document_OpenEdit_HostNone_PartOpen_FlagFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'Flag Flag Read', '');
        Observer.Observe('FTrow', OpenEditDocument(false, true, true));
        Observer.Observe('TTrow', OpenEditDocument(true, true, true));
        Observer.Expect('FTrow', ' NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN|');
        Observer.Expect('TTrow', ' NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Document_OpenEdit_HostNone_PartOpen_ValidateValidateRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'Validate Validate Read', '');
        Observer.Observe('FTrow', OpenEditDocument(false, true, true));
        Observer.Observe('TTrow', OpenEditDocument(true, true, true));
        Observer.Expect('FTrow', ' NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN|');
        Observer.Expect('TTrow', ' NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartNone_FlagPastRowsRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Flag PastRows Read', '');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FTrow', 'YYYYYYYNYYYYYNYYNNNNYYY| YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY|');
        Observer.Expect('TTrow', 'YNYNYNYNYYYNYNYYNNNNYNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartState_Card_RunModal_HostNone_PartNone_FlagPastRowsRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Flag PastRows Read', '');
        Observer.Observe('FTrow', RunModalCard(false, true, true));
        Observer.Observe('TTrow', RunModalCard(true, true, true));
        Observer.Expect('FTrow', 'YYYYYYYNYYYYYNYYNNNNYYY| YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY|');
        Observer.Expect('TTrow', 'YNYNYNYNYYYNYNYYNNNNYNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Document_OpenEdit_HostNone_PartNone_PastRowsRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'PastRows Read', '');
        Observer.Observe('FTrow', OpenEditDocument(false, true, true));
        Observer.Observe('TTrow', OpenEditDocument(true, true, true));
        Observer.Expect('FTrow', 'YNYNYNYNYYYNYNYYNNNNYNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY|');
        Observer.Expect('TTrow', 'YYYYYYYNYYYYYNYYNNNNYYY| YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartState_Document_RunModal_HostNone_PartNone_PastRowsRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'PastRows Read', '');
        Observer.Observe('FTrow', RunModalDocument(false, true, true));
        Observer.Observe('TTrow', RunModalDocument(true, true, true));
        Observer.Expect('FTrow', 'YNYNYNYNYYYNYNYYNNNNYNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY|');
        Observer.Expect('TTrow', 'YYYYYYYNYYYYYNYYNNNNYYY| YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartOpen_PastRowsRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'PastRows Read', '');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FTrow', 'NNNNNNNNNNNNNNNNNNNNNNN| NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN|');
        Observer.Expect('TTrow', 'NNNNNNNNNNNNNNNNNNNNNNN| NYN NYN NYN NYN NYN NYN NYN NYN NNN NYN NYN NYN NYN NYN NNN NYN NYN NYN NYN NYN NNN NNN NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostOpen_PartNone_PastRowsRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('Open', 'None', 'PastRows Read', '');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FTrow', 'NNNNNNNNNNNNNNNNNNNNNNN| NYY NYN NNY NNN NYY NYN NNY NYN NNY NYY NYY NYN NNY NYN NNY NYY NYN NYN NNN NYN NNY NNN NNY|');
        Observer.Expect('TTrow', 'NNNNNNNNNNNNNNNNNNNNNNN| NYY NYY NYY NYY NYY NYY NYY NYN NNY NYY NYY NYY NYY NYN NNY NYY NYN NYN NYN NYN NNY NNY NNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartOpen_GoToRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'GoTo Read', '');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FTrow', ' NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN|');
        Observer.Expect('TTrow', ' NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartOpen_GoToGoBackRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'GoTo GoBack Read', '');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FTrow', ' NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN|');
        Observer.Expect('TTrow', ' NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartOpen_ReadGoToReadGoBackRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'Read GoTo Read GoBack Read', '');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FTrow', ' NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN| NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN| NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN|');
        Observer.Expect('TTrow', ' NYN NYN NYN NYN NYN NYN NYN NYN NNN NYN NYN NYN NYN NYN NNN NYN NYN NYN NYN NYN NNN NNN NNN| NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN| NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartState_Card_RunModal_HostNone_PartOpen_GoToRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'GoTo Read', '');
        Observer.Observe('FTrow', RunModalCard(false, true, true));
        Observer.Observe('TTrow', RunModalCard(true, true, true));
        Observer.Expect('FTrow', ' NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN|');
        Observer.Expect('TTrow', ' NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Document_OpenEdit_HostNone_PartOpen_GoToGoBackRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'GoTo GoBack Read', '');
        Observer.Observe('FTrow', OpenEditDocument(false, true, true));
        Observer.Observe('TTrow', OpenEditDocument(true, true, true));
        Observer.Expect('FTrow', ' NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN|');
        Observer.Expect('TTrow', ' NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartNone_ReadGoToRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read GoTo Read', '');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FTrow', ' YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY| YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY|');
        Observer.Expect('TTrow', ' YYY YYY YYY YYY YYY YYY YYY NYN YNY YYY YYY YYY YYY NYN YNY YYY NYN NYN NYN NYN YNY YNY YNY| YYY NYN YNY NNN YYY NYN YNY NYN YNY YYY YYY NYN YNY NYN YNY YYY NYN NYN NNN NYN YNY NNN YNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostOpen_PartNone_GoToRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('Open', 'None', 'GoTo Read', '');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FTrow', ' NYY NYY NYY NYY NYY NYY NYY NYN NNY NYY NYY NYY NYY NYN NNY NYY NYN NYN NYN NYN NNY NNY NNY|');
        Observer.Expect('TTrow', ' NYY NYN NNY NNN NYY NYN NNY NYN NNY NYY NYY NYN NNY NYN NNY NYY NYN NYN NNN NYN NNY NNN NNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartOpen_MoveToRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'MoveTo Read', '');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FTrow', ' NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN|');
        Observer.Expect('TTrow', ' NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartOpen_MoveToMoveBackToRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'MoveTo MoveBackTo Read', '');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FTrow', ' NYN NYN NNN NNN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NYN NYN NYN NNN NYN NNN NNN NNN|');
        Observer.Expect('TTrow', ' NYN YYY NYN YYY NYN YYY NYN NYN NNN NYN NYN YYY NYN NYN NNN NYN NYN NYN NYN NYN NNN YNY NNN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostOpen_PartNone_ReadGroupReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('Open', 'None', 'Read Group Read Flag Read', '');
        Observer.Observe('FFrow', OpenEditCard(false, false, true));
        Observer.Observe('TFrow', OpenEditCard(true, false, true));
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('FFrow', ' NYY NYN NNY NNN NYN NYN NNN NYN NNN NYN NNY NNN NNY NNN NNY NNY NYN NYN NNN NYN NNY NNN NNY| NYY NYN NNY NNN NYY NYN NNY NYN NNY NYY NYY NYN NNY NYN NNY NYY NYN NYN NNN NYN NNY NNN NNY| NYY NYY NYY NYY NYY NYY NYY NYN NNY NYY NYY NYY NYY NYN NNY NYY NYN NYN NYN NYN NNY NNY NNY|');
        Observer.Expect('TFrow', ' NYY NYY NYY NYY NYN NYN NYN NYN NNN NYN NNY NNY NNY NNN NNY NNY NYN NYN NYN NYN NNY NNY NNY| NYY NYY NYY NYY NYY NYY NYY NYN NNY NYY NYY NYY NYY NYN NNY NYY NYN NYN NYN NYN NNY NNY NNY| NYY NYN NNY NNN NYY NYN NNY NYN NNY NYY NYY NYN NNY NYN NNY NYY NYN NYN NNN NYN NNY NNN NNY|');
        Observer.Expect('FTrow', ' NYY NYN NNY NNN NYY NYN NNY NYN NNY NYY NYY NYN NNY NYN NNY NYY NYN NYN NNN NYN NNY NNN NNY| NYY NYN NNY NNN NYN NYN NNN NYN NNN NYN NNY NNN NNY NNN NNY NNY NYN NYN NNN NYN NNY NNN NNY| NYY NYY NYY NYY NYN NYN NYN NYN NNN NYN NNY NNY NNY NNN NNY NNY NYN NYN NYN NYN NNY NNY NNY|');
        Observer.Expect('TTrow', ' NYY NYY NYY NYY NYY NYY NYY NYN NNY NYY NYY NYY NYY NYN NNY NYY NYN NYN NYN NYN NNY NNY NNY| NYY NYY NYY NYY NYN NYN NYN NYN NNN NYN NNY NNY NNY NNN NNY NNY NYN NYN NYN NYN NNY NNY NNY| NYY NYN NNY NNN NYN NYN NNN NYN NNN NYN NNY NNN NNY NNN NNY NNY NYN NYN NNN NYN NNY NNN NNY|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartState_Card_RunModal_HostOpen_PartNone_ReadGroupReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('Open', 'None', 'Read Group Read Flag Read', '');
        Observer.Observe('FFrow', RunModalCard(false, false, true));
        Observer.Observe('TFrow', RunModalCard(true, false, true));
        Observer.Observe('FTrow', RunModalCard(false, true, true));
        Observer.Observe('TTrow', RunModalCard(true, true, true));
        Observer.Expect('FFrow', ' NYY NYN NNY NNN NYN NYN NNN NYN NNN NYN NNY NNN NNY NNN NNY NNY NYN NYN NNN NYN NNY NNN NNY| NYY NYN NNY NNN NYY NYN NNY NYN NNY NYY NYY NYN NNY NYN NNY NYY NYN NYN NNN NYN NNY NNN NNY| NYY NYY NYY NYY NYY NYY NYY NYN NNY NYY NYY NYY NYY NYN NNY NYY NYN NYN NYN NYN NNY NNY NNY|');
        Observer.Expect('TFrow', ' NYY NYY NYY NYY NYN NYN NYN NYN NNN NYN NNY NNY NNY NNN NNY NNY NYN NYN NYN NYN NNY NNY NNY| NYY NYY NYY NYY NYY NYY NYY NYN NNY NYY NYY NYY NYY NYN NNY NYY NYN NYN NYN NYN NNY NNY NNY| NYY NYN NNY NNN NYY NYN NNY NYN NNY NYY NYY NYN NNY NYN NNY NYY NYN NYN NNN NYN NNY NNN NNY|');
        Observer.Expect('FTrow', ' NYY NYN NNY NNN NYY NYN NNY NYN NNY NYY NYY NYN NNY NYN NNY NYY NYN NYN NNN NYN NNY NNN NNY| NYY NYN NNY NNN NYN NYN NNN NYN NNN NYN NNY NNN NNY NNN NNY NNY NYN NYN NNN NYN NNY NNN NNY| NYY NYY NYY NYY NYN NYN NYN NYN NNN NYN NNY NNY NNY NNN NNY NNY NYN NYN NYN NYN NNY NNY NNY|');
        Observer.Expect('TTrow', ' NYY NYY NYY NYY NYY NYY NYY NYN NNY NYY NYY NYY NYY NYN NNY NYY NYN NYN NYN NYN NNY NNY NNY| NYY NYY NYY NYY NYN NYN NYN NYN NNN NYN NNY NNY NNY NNN NNY NNY NYN NYN NYN NYN NNY NNY NNY| NYY NYN NNY NNN NYN NYN NNN NYN NNN NYN NNY NNN NNY NNN NNY NNY NYN NYN NNN NYN NNY NNN NNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenView_HostOpen_PartNone_ReadGroupReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('Open', 'None', 'Read Group Read Flag Read', '');
        Observer.Observe('FFrow', OpenViewCard(false, false, true));
        Observer.Observe('TFrow', OpenViewCard(true, false, true));
        Observer.Observe('FTrow', OpenViewCard(false, true, true));
        Observer.Observe('TTrow', OpenViewCard(true, true, true));
        Observer.Expect('FFrow', ' NYY NYN NNY NNN NYN NYN NNN NYN NNN NYN NNY NNN NNY NNN NNY NNY NYN NYN NNN NYN NNY NNN NNY| NYY NYN NNY NNN NYY NYN NNY NYN NNY NYY NYY NYN NNY NYN NNY NYY NYN NYN NNN NYN NNY NNN NNY| NYY NYY NYY NYY NYY NYY NYY NYN NNY NYY NYY NYY NYY NYN NNY NYY NYN NYN NYN NYN NNY NNY NNY|');
        Observer.Expect('TFrow', ' NYY NYY NYY NYY NYN NYN NYN NYN NNN NYN NNY NNY NNY NNN NNY NNY NYN NYN NYN NYN NNY NNY NNY| NYY NYY NYY NYY NYY NYY NYY NYN NNY NYY NYY NYY NYY NYN NNY NYY NYN NYN NYN NYN NNY NNY NNY| NYY NYN NNY NNN NYY NYN NNY NYN NNY NYY NYY NYN NNY NYN NNY NYY NYN NYN NNN NYN NNY NNN NNY|');
        Observer.Expect('FTrow', ' NYY NYN NNY NNN NYY NYN NNY NYN NNY NYY NYY NYN NNY NYN NNY NYY NYN NYN NNN NYN NNY NNN NNY| NYY NYN NNY NNN NYN NYN NNN NYN NNN NYN NNY NNN NNY NNN NNY NNY NYN NYN NNN NYN NNY NNN NNY| NYY NYY NYY NYY NYN NYN NYN NYN NNN NYN NNY NNY NNY NNN NNY NNY NYN NYN NYN NYN NNY NNY NNY|');
        Observer.Expect('TTrow', ' NYY NYY NYY NYY NYY NYY NYY NYN NNY NYY NYY NYY NYY NYN NNY NYY NYN NYN NYN NYN NNY NNY NNY| NYY NYY NYY NYY NYN NYN NYN NYN NNN NYN NNY NNY NNY NNN NNY NNY NYN NYN NYN NYN NNY NNY NNY| NYY NYN NNY NNN NYN NYN NNN NYN NNN NYN NNY NNN NNY NNN NNY NNY NYN NYN NNN NYN NNY NNN NNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Document_OpenEdit_HostOpen_PartNone_ReadGroupReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('Open', 'None', 'Read Group Read Flag Read', '');
        Observer.Observe('FFrow', OpenEditDocument(false, false, true));
        Observer.Observe('TFrow', OpenEditDocument(true, false, true));
        Observer.Observe('FTrow', OpenEditDocument(false, true, true));
        Observer.Observe('TTrow', OpenEditDocument(true, true, true));
        Observer.Expect('FFrow', ' NYY NYN NNY NNN NYN NYN NNN NYN NNN NYN NNY NNN NNY NNN NNY NNY NYN NYN NNN NYN NNY NNN NNY| NYY NYN NNY NNN NYY NYN NNY NYN NNY NYY NYY NYN NNY NYN NNY NYY NYN NYN NNN NYN NNY NNN NNY| NYY NYY NYY NYY NYY NYY NYY NYN NNY NYY NYY NYY NYY NYN NNY NYY NYN NYN NYN NYN NNY NNY NNY|');
        Observer.Expect('TFrow', ' NYY NYY NYY NYY NYN NYN NYN NYN NNN NYN NNY NNY NNY NNN NNY NNY NYN NYN NYN NYN NNY NNY NNY| NYY NYY NYY NYY NYY NYY NYY NYN NNY NYY NYY NYY NYY NYN NNY NYY NYN NYN NYN NYN NNY NNY NNY| NYY NYN NNY NNN NYY NYN NNY NYN NNY NYY NYY NYN NNY NYN NNY NYY NYN NYN NNN NYN NNY NNN NNY|');
        Observer.Expect('FTrow', ' NYY NYN NNY NNN NYY NYN NNY NYN NNY NYY NYY NYN NNY NYN NNY NYY NYN NYN NNN NYN NNY NNN NNY| NYY NYN NNY NNN NYN NYN NNN NYN NNN NYN NNY NNN NNY NNN NNY NNY NYN NYN NNN NYN NNY NNN NNY| NYY NYY NYY NYY NYN NYN NYN NYN NNN NYN NNY NNY NNY NNN NNY NNY NYN NYN NYN NYN NNY NNY NNY|');
        Observer.Expect('TTrow', ' NYY NYY NYY NYY NYY NYY NYY NYN NNY NYY NYY NYY NYY NYN NNY NYY NYN NYN NYN NYN NNY NNY NNY| NYY NYY NYY NYY NYN NYN NYN NYN NNN NYN NNY NNY NNY NNN NNY NNY NYN NYN NYN NYN NNY NNY NNY| NYY NYN NNY NNN NYN NYN NNN NYN NNN NYN NNY NNN NNY NNN NNY NNY NYN NYN NNN NYN NNY NNN NNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Document_OpenView_HostOpen_PartNone_ReadGroupReadFlagRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('Open', 'None', 'Read Group Read Flag Read', '');
        Observer.Observe('FFrow', OpenViewDocument(false, false, true));
        Observer.Observe('TFrow', OpenViewDocument(true, false, true));
        Observer.Observe('FTrow', OpenViewDocument(false, true, true));
        Observer.Observe('TTrow', OpenViewDocument(true, true, true));
        Observer.Expect('FFrow', ' NYY NYN NNY NNN NYN NYN NNN NYN NNN NYN NNY NNN NNY NNN NNY NNY NYN NYN NNN NYN NNY NNN NNY| NYY NYN NNY NNN NYY NYN NNY NYN NNY NYY NYY NYN NNY NYN NNY NYY NYN NYN NNN NYN NNY NNN NNY| NYY NYY NYY NYY NYY NYY NYY NYN NNY NYY NYY NYY NYY NYN NNY NYY NYN NYN NYN NYN NNY NNY NNY|');
        Observer.Expect('TFrow', ' NYY NYY NYY NYY NYN NYN NYN NYN NNN NYN NNY NNY NNY NNN NNY NNY NYN NYN NYN NYN NNY NNY NNY| NYY NYY NYY NYY NYY NYY NYY NYN NNY NYY NYY NYY NYY NYN NNY NYY NYN NYN NYN NYN NNY NNY NNY| NYY NYN NNY NNN NYY NYN NNY NYN NNY NYY NYY NYN NNY NYN NNY NYY NYN NYN NNN NYN NNY NNN NNY|');
        Observer.Expect('FTrow', ' NYY NYN NNY NNN NYY NYN NNY NYN NNY NYY NYY NYN NNY NYN NNY NYY NYN NYN NNN NYN NNY NNN NNY| NYY NYN NNY NNN NYN NYN NNN NYN NNN NYN NNY NNN NNY NNN NNY NNY NYN NYN NNN NYN NNY NNN NNY| NYY NYY NYY NYY NYN NYN NYN NYN NNN NYN NNY NNY NNY NNN NNY NNY NYN NYN NYN NYN NNY NNY NNY|');
        Observer.Expect('TTrow', ' NYY NYY NYY NYY NYY NYY NYY NYN NNY NYY NYY NYY NYY NYN NNY NYY NYN NYN NYN NYN NNY NNY NNY| NYY NYY NYY NYY NYN NYN NYN NYN NNN NYN NNY NNY NNY NNN NNY NNY NYN NYN NYN NYN NNY NNY NNY| NYY NYN NNY NNN NYN NYN NNN NYN NNN NYN NNY NNN NNY NNN NNY NNY NYN NYN NNN NYN NNY NNN NNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartNone_PartsNewRead_Plain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'PartsNew Read', 'Plain');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Expect('FTrow', ' YYY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartNone_PartsNewRead_EdFlag()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'PartsNew Read', 'EdFlag');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Expect('FTrow', ' NYN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartNone_PartsNewReadFlagRead_EdFlag()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'PartsNew Read Flag Read', 'EdFlag');
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('TTrow', ' YYY| NYN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartNone_PartsNewRead_EnFlag()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'PartsNew Read', 'EnFlag');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Expect('FTrow', ' YNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartNone_PartsNewRead_GEdEdFlag()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'PartsNew Read', 'GEdEdFlag');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Expect('FTrow', ' NYN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartNone_PartsNewRead_LEdPlain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'PartsNew Read', 'LEdPlain');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Expect('FTrow', ' NYN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartNone_PartsNewRead_LEdEdFlag()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'PartsNew Read', 'LEdEdFlag');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Expect('FTrow', ' NYN|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartNone_PartsNewRead_LEnPlain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'PartsNew Read', 'LEnPlain');
        Observer.Observe('FTrow', OpenEditCard(false, true, true));
        Observer.Expect('FTrow', ' YNY|');
        Observer.Verify();
    end;

    [Test]
    procedure PartState_Card_OpenEdit_HostNone_PartOpen_PartsNewRead_Plain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'Open', 'PartsNew Read', 'Plain');
        Observer.Observe('TTrow', OpenEditCard(true, true, true));
        Observer.Expect('TTrow', ' NYN|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillCardHandler')]
    procedure OpenedByDrillDown_Card_ReadCount()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read Count', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillCard.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NNYY 0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupCardHandler')]
    procedure OpenedByLookup_Card_ReadCount()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read Count', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupCard.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YY NNYY 0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillCardHandler')]
    procedure OpenedByDrillDown_Card_SetRec()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'SetRec', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillCard.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupCardHandler')]
    procedure OpenedByLookup_Card_SetRec()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'SetRec', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupCard.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YY Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillCardHandler')]
    procedure OpenedByDrillDown_Card_SetFree()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'SetFree', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillCard.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N 3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupCardHandler')]
    procedure OpenedByLookup_Card_SetFree()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'SetFree', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupCard.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YY 3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillCardHandler')]
    procedure OpenedByDrillDown_Card_ActionsEditReadActions()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Actions Edit Read Actions', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillCard.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N YN YYYY NY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupCardHandler')]
    procedure OpenedByLookup_Card_ActionsEditReadActions()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Actions Edit Read Actions', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupCard.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YY YN YYYY NY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillCardHandler')]
    procedure OpenedByDrillDown_Card_NewRead()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'New Read', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillCard.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupCardHandler')]
    procedure OpenedByLookup_Card_NewRead()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'New Read', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupCard.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YY NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillCardHandler')]
    procedure OpenedByDrillDown_Card_NextRead()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Next Read', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillCard.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N N NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupCardHandler')]
    procedure OpenedByLookup_Card_NextRead()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Next Read', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupCard.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YY N NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillCardHandler')]
    procedure OpenedByDrillDown_Card_Read_NoRow()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillCard.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupCardHandler')]
    procedure OpenedByLookup_Card_Read_NoRow()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupCard.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YY NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillDocumentHandler')]
    procedure OpenedByDrillDown_Document_ReadCount()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read Count', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillDocument.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NNYY 0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupDocumentHandler')]
    procedure OpenedByLookup_Document_ReadCount()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read Count', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupDocument.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YY NNYY 0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillDocumentHandler')]
    procedure OpenedByDrillDown_Document_SetRec()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'SetRec', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillDocument.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupDocumentHandler')]
    procedure OpenedByLookup_Document_SetRec()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'SetRec', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupDocument.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YY Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillDocumentHandler')]
    procedure OpenedByDrillDown_Document_SetFree()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'SetFree', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillDocument.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N 3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupDocumentHandler')]
    procedure OpenedByLookup_Document_SetFree()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'SetFree', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupDocument.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YY 3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillDocumentHandler')]
    procedure OpenedByDrillDown_Document_ActionsEditReadActions()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Actions Edit Read Actions', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillDocument.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N YN YYYY NY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupDocumentHandler')]
    procedure OpenedByLookup_Document_ActionsEditReadActions()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Actions Edit Read Actions', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupDocument.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YY YN YYYY NY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillDocumentHandler')]
    procedure OpenedByDrillDown_Document_NewRead()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'New Read', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillDocument.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupDocumentHandler')]
    procedure OpenedByLookup_Document_NewRead()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'New Read', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupDocument.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YY NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillDocumentHandler')]
    procedure OpenedByDrillDown_Document_NextRead()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Next Read', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillDocument.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N N NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupDocumentHandler')]
    procedure OpenedByLookup_Document_NextRead()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Next Read', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupDocument.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YY N NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillDocumentHandler')]
    procedure OpenedByDrillDown_Document_Read_NoRow()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillDocument.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupDocumentHandler')]
    procedure OpenedByLookup_Document_Read_NoRow()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupDocument.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YY NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillListHandler')]
    procedure OpenedByDrillDown_List_ReadCount()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read Count', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillList.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NNYY 0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupListHandler')]
    procedure OpenedByLookup_List_ReadCount()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read Count', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupList.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YN NNNY 0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillListHandler')]
    procedure OpenedByDrillDown_List_SetRec()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'SetRec', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillList.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupListHandler')]
    procedure OpenedByLookup_List_SetRec()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'SetRec', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupList.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YN Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillListHandler')]
    procedure OpenedByDrillDown_List_Read_NoRow()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillList.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupListHandler')]
    procedure OpenedByLookup_List_Read_NoRow()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupList.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YN NNNY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillListPlusHandler')]
    procedure OpenedByDrillDown_ListPlus_ReadCount()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read Count', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillListPlus.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NNYY 0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupListPlusHandler')]
    procedure OpenedByLookup_ListPlus_ReadCount()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read Count', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupListPlus.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YY NNYY 0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillListPlusHandler')]
    procedure OpenedByDrillDown_ListPlus_SetRec()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'SetRec', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillListPlus.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupListPlusHandler')]
    procedure OpenedByLookup_ListPlus_SetRec()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'SetRec', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupListPlus.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YY Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillListPlusHandler')]
    procedure OpenedByDrillDown_ListPlus_Read_NoRow()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillListPlus.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'N NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupListPlusHandler')]
    procedure OpenedByLookup_ListPlus_Read_NoRow()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupListPlus.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YY NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillWorksheetHandler')]
    procedure OpenedByDrillDown_Worksheet_ReadCount()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read Count', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillWorksheet.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'Y YYYY 0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupWorksheetHandler')]
    procedure OpenedByLookup_Worksheet_ReadCount()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read Count', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupWorksheet.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YY NNYY 0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillWorksheetHandler')]
    procedure OpenedByDrillDown_Worksheet_SetRec()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'SetRec', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillWorksheet.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'Y Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupWorksheetHandler')]
    procedure OpenedByLookup_Worksheet_SetRec()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'SetRec', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        ModeHead."No." := 'H1';
        ModeHead.Insert(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupWorksheet.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YY Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DrillWorksheetHandler')]
    procedure OpenedByDrillDown_Worksheet_Read_NoRow()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillWorksheet.DrillDown();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'Y YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LookupWorksheetHandler')]
    procedure OpenedByLookup_Worksheet_Read_NoRow()
    var
        Head: Record "LT PEM Head";
        ModeHead: Record "LT PLN Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PLN Caller";
        Observer: Codeunit "Probe Observer";
    begin
        Mode.Start('None', 'None', 'Read', '');
        Initialize(Head, CallerLine, false);
        ModeHead.DeleteAll(false);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupWorksheet.Lookup();
        Caller.Close();
        Observer.Observe('reads', Mode.Take());
        Observer.Expect('reads', 'YY NNYY');
        Observer.Verify();
    end;
}
