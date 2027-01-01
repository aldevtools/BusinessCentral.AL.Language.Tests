// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
//
// Objects of TestFilterAfterRecReset.al: page code changes the filters of Rec after the test filtered the page (al-runner 11805).

// local object: the rows the pages walk.
table 69810 "LT FSR Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Component No."; Code[20]) { DataClassification = CustomerContent; }
        field(2; Qty; Integer) { DataClassification = CustomerContent; }
    }

    keys
    {
        key(PK; "Component No.") { Clustered = true; }
    }
}

// local object: the source of the hosts that have one.
table 69811 "LT FSR Head"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = CustomerContent; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

// local object: holds which change the page code makes and what it saw of Rec before and after it.
codeunit 69860 "LT FSR Ctl"
{
    SingleInstance = true;

    var
        Op: Text;
        Place: Text;
        DoUpdate: Boolean;
        Armed: Boolean;
        ArmRefresh: Boolean;
        LogText: Text;
        HostUpdateMode: Integer;

    // 0: the host action does not call the host's CurrPage.Update; 1: Update(false); 2: Update(true).
    procedure SetHostUpdate(Mode: Integer)
    begin
        HostUpdateMode := Mode;
    end;

    procedure HostUpdate(): Integer
    begin
        exit(HostUpdateMode);
    end;

    procedure Setup(NewOp: Text; NewUpdate: Boolean; NewPlace: Text; NewArmRefresh: Boolean)
    begin
        ArmRefresh := NewArmRefresh;
        Op := NewOp;
        DoUpdate := NewUpdate;
        Place := NewPlace;
        Armed := false;
        HostUpdateMode := 0;
        LogText := '';
    end;

    procedure Update(): Boolean
    begin
        exit(DoUpdate);
    end;

    // Whether the action that arms a trigger also calls CurrPage.Update(false), so that the triggers run before the next walk.
    procedure Refresh(): Boolean
    begin
        exit(ArmRefresh);
    end;

    procedure Arm()
    begin
        Armed := true;
    end;

    // True once, for the trigger the cell names, after Arm.
    procedure Take(TriggerName: Text): Boolean
    begin
        if (not Armed) or (TriggerName <> Place) then
            exit(false);
        Armed := false;
        exit(true);
    end;

    procedure Apply(var Rec: Record "LT FSR Row")
    var
        Other: Record "LT FSR Row";
    begin
        LogText += 'before ' + State(Rec);
        case Op of
            'reset':
                Rec.Reset();
            'clear':
                Rec.SetRange("Component No.");
            'other':
                Rec.SetRange("Component No.", 'WHEEL');
            'group2':
                begin
                    Rec.FilterGroup(2);
                    Rec.SetFilter("Component No.", 'WHEEL|SADDLE');
                    Rec.FilterGroup(0);
                end;
            'qty':
                Rec.SetRange(Qty, 2, 3);
            'copy':
                Rec.Copy(Other);
            'copyfiltered':
                begin
                    Other.SetRange("Component No.", 'WHEEL');
                    Rec.Copy(Other);
                end;
        end;
        LogText += 'after ' + State(Rec);
    end;

    procedure Peek(var Rec: Record "LT FSR Row")
    begin
        LogText += 'peek ' + State(Rec);
    end;

    // Rec's filters in filter groups 0 and 2, and the rows Rec counts.
    local procedure State(var Rec: Record "LT FSR Row") Result: Text
    begin
        Result := '[' + Rec.GetFilter("Component No.") + ';' + Rec.GetFilter(Qty);
        Rec.FilterGroup(2);
        Result += ';g2=' + Rec.GetFilter("Component No.");
        Rec.FilterGroup(0);
        Result += ';n=' + Format(Rec.Count()) + '] ';
    end;

    procedure Log(): Text
    begin
        exit(LogText);
    end;

    procedure Fill(var Rec: Record "LT FSR Row")
    begin
        Add(Rec, 'WHEEL', 1);
        Add(Rec, 'SADDLE', 2);
        Add(Rec, 'BELL', 3);
        Add(Rec, 'CHAIN', 4);
        if Rec.FindFirst() then;
    end;

    local procedure Add(var Rec: Record "LT FSR Row"; ComponentNo: Code[20]; Quantity: Integer)
    begin
        Rec.Init();
        Rec."Component No." := ComponentNo;
        Rec.Qty := Quantity;
        Rec.Insert();
    end;
}

// local object: a List over a stored table is the shape under test.
page 69740 "LT FSR List"
{
    PageType = List;
    SourceTable = "LT FSR Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ComponentNo; Rec."Component No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Change)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    DoChange();
                end;
            }
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Ctl.Peek(Rec);
                end;
            }
        }
    }

    var
        Ctl: Codeunit "LT FSR Ctl";

    procedure PeekRec()
    begin
        Ctl.Peek(Rec);
    end;

    procedure DoChange()
    begin
        Ctl.Apply(Rec);
        if Ctl.Update() then
            CurrPage.Update(false);
    end;
}

// local object: a List over a temporary table is the shape under test.
page 69741 "LT FSR Temp List"
{
    PageType = List;
    SourceTable = "LT FSR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ComponentNo; Rec."Component No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Change)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    DoChange();
                end;
            }
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Ctl.Peek(Rec);
                end;
            }
        }
    }

    var
        Ctl: Codeunit "LT FSR Ctl";

    trigger OnOpenPage()
    begin
        Ctl.Fill(Rec);
    end;

    procedure PeekRec()
    begin
        Ctl.Peek(Rec);
    end;

    procedure DoChange()
    begin
        Ctl.Apply(Rec);
        if Ctl.Update() then
            CurrPage.Update(false);
    end;
}

// local object: a ListPart over a stored table is the shape under test.
page 69742 "LT FSR Part"
{
    PageType = ListPart;
    SourceTable = "LT FSR Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ComponentNo; Rec."Component No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Change)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    DoChange();
                end;
            }
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Ctl.Peek(Rec);
                end;
            }
        }
    }

    var
        Ctl: Codeunit "LT FSR Ctl";

    procedure PeekRec()
    begin
        Ctl.Peek(Rec);
    end;

    procedure DoChange()
    begin
        Ctl.Apply(Rec);
        if Ctl.Update() then
            CurrPage.Update(false);
    end;
}

// local object: a ListPart over a temporary table is the shape under test.
page 69743 "LT FSR Temp Part"
{
    PageType = ListPart;
    SourceTable = "LT FSR Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ComponentNo; Rec."Component No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Change)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    DoChange();
                end;
            }
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Ctl.Peek(Rec);
                end;
            }
        }
    }

    var
        Ctl: Codeunit "LT FSR Ctl";

    trigger OnOpenPage()
    begin
        Ctl.Fill(Rec);
    end;

    procedure PeekRec()
    begin
        Ctl.Peek(Rec);
    end;

    procedure DoChange()
    begin
        Ctl.Apply(Rec);
        if Ctl.Update() then
            CurrPage.Update(false);
    end;
}

// local object: a host with a source table over "LT FSR Part" is the shape under test.
page 69744 "LT FSR Src Host"
{
    PageType = Card;
    SourceTable = "LT FSR Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "LT FSR Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostChange)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.DoChange();
                    if Ctl.HostUpdate() = 1 then
                        CurrPage.Update(false);
                    if Ctl.HostUpdate() = 2 then
                        CurrPage.Update(true);
                end;
            }
            action(HostPeek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.PeekRec();
                end;
            }
        }
    }

    var
        Ctl: Codeunit "LT FSR Ctl";
}

// local object: a host with a source table over "LT FSR Temp Part" is the shape under test.
page 69745 "LT FSR Src Temp Host"
{
    PageType = Card;
    SourceTable = "LT FSR Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "LT FSR Temp Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostChange)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.DoChange();
                    if Ctl.HostUpdate() = 1 then
                        CurrPage.Update(false);
                    if Ctl.HostUpdate() = 2 then
                        CurrPage.Update(true);
                end;
            }
            action(HostPeek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.PeekRec();
                end;
            }
        }
    }

    var
        Ctl: Codeunit "LT FSR Ctl";
}

// local object: a host without a source table over "LT FSR Part" is the shape under test.
page 69746 "LT FSR Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "LT FSR Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostChange)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.DoChange();
                    if Ctl.HostUpdate() = 1 then
                        CurrPage.Update(false);
                    if Ctl.HostUpdate() = 2 then
                        CurrPage.Update(true);
                end;
            }
            action(HostPeek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.PeekRec();
                end;
            }
        }
    }

    var
        Ctl: Codeunit "LT FSR Ctl";
}

// local object: a host without a source table over "LT FSR Temp Part" is the shape under test.
page 69747 "LT FSR Temp Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "LT FSR Temp Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostChange)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.DoChange();
                    if Ctl.HostUpdate() = 1 then
                        CurrPage.Update(false);
                    if Ctl.HostUpdate() = 2 then
                        CurrPage.Update(true);
                end;
            }
            action(HostPeek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.PeekRec();
                end;
            }
        }
    }

    var
        Ctl: Codeunit "LT FSR Ctl";
}

// local object: a List over a stored table whose triggers change Rec is the shape under test.
page 69748 "LT FSR Trg List"
{
    PageType = List;
    SourceTable = "LT FSR Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ComponentNo; Rec."Component No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Change)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    DoChange();
                end;
            }
            action(Arm)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Ctl.Arm();
                    if Ctl.Refresh() then
                        CurrPage.Update(false);
                end;
            }
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Ctl.Peek(Rec);
                end;
            }
        }
    }

    var
        Ctl: Codeunit "LT FSR Ctl";

    trigger OnAfterGetRecord()
    begin
        if Ctl.Take('AGR') then
            DoChange();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        if Ctl.Take('FIND') then
            DoChange();
        exit(Rec.Find(Which));
    end;

    procedure PeekRec()
    begin
        Ctl.Peek(Rec);
    end;

    procedure DoChange()
    begin
        Ctl.Apply(Rec);
        if Ctl.Update() then
            CurrPage.Update(false);
    end;
}

// local object: a ListPart over a stored table whose triggers change Rec is the shape under test.
page 69749 "LT FSR Trg Part"
{
    PageType = ListPart;
    SourceTable = "LT FSR Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ComponentNo; Rec."Component No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Change)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    DoChange();
                end;
            }
            action(Arm)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Ctl.Arm();
                    if Ctl.Refresh() then
                        CurrPage.Update(false);
                end;
            }
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Ctl.Peek(Rec);
                end;
            }
        }
    }

    var
        Ctl: Codeunit "LT FSR Ctl";

    trigger OnAfterGetRecord()
    begin
        if Ctl.Take('AGR') then
            DoChange();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        if Ctl.Take('FIND') then
            DoChange();
        exit(Rec.Find(Which));
    end;

    procedure PeekRec()
    begin
        Ctl.Peek(Rec);
    end;

    procedure DoChange()
    begin
        Ctl.Apply(Rec);
        if Ctl.Update() then
            CurrPage.Update(false);
    end;
}

// local object: a host without a source table over "LT FSR Trg Part" is the shape under test.
page 69750 "LT FSR Trg Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "LT FSR Trg Part") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostChange)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.DoChange();
                    if Ctl.HostUpdate() = 1 then
                        CurrPage.Update(false);
                    if Ctl.HostUpdate() = 2 then
                        CurrPage.Update(true);
                end;
            }
            action(HostPeek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.PeekRec();
                end;
            }
        }
    }

    var
        Ctl: Codeunit "LT FSR Ctl";
}
