// Scope: in-scope
// Fixtures used: tests/al-language-xapp-a/PartRefreshReadsXaObjects.al (pages 78713 to 78716) and
//   PartRefreshWaitsXaObjects.al (table 77490, walker codeunit 77490)
// local object: the manual subscriber to another app's event, the switches the extensions read and the extensions of the read
//   cells' pages are what the cells measure.
// The subscriber, switches and extensions for the read cells of PartRefreshWaitsThenMoves.al (al-runner issue 10470); the tests
//   are in that file, because its test codeunit owns the walker's log. The subscriber logs M<day> and runs only while a test
//   has bound it. A switch is off unless a test turns it on: LockAgain and LockPeriodLen make that host control read-only,
//   ShowChart shows the added CardPart, RunState shows the added columns, hides Spare and lets the extensions' triggers work
//   (it calls the CardPart, so a test turns ShowChart on with it).
// BC versions: 27-29

codeunit 67586 "PAG RFR Manual Sub"
{
    EventSubscriberInstance = Manual;

    var
        Walker: Codeunit "XA RFW Walker";

    [EventSubscriber(ObjectType::Page, Page::"XA RFR Lines", 'OnAfterCalcDayRow', '', false, false)]
    local procedure AfterCalcDayRow(var Row: Record "XA RFW Day" temporary)
    begin
        Walker.Add('M' + Format(Row."Day No."));
    end;
}

codeunit 67587 "PAG RFR Switches"
{
    SingleInstance = true;

    var
        AgainLocked: Boolean;
        PeriodLenLocked: Boolean;
        ChartShown: Boolean;
        Running: Boolean;

    procedure Set(NewAgainLocked: Boolean; NewPeriodLenLocked: Boolean; NewChartShown: Boolean; NewRunning: Boolean)
    begin
        AgainLocked := NewAgainLocked;
        PeriodLenLocked := NewPeriodLenLocked;
        ChartShown := NewChartShown;
        Running := NewRunning;
    end;

    procedure LockAgain(): Boolean
    begin
        exit(AgainLocked);
    end;

    procedure LockPeriodLen(): Boolean
    begin
        exit(PeriodLenLocked);
    end;

    procedure ShowChart(): Boolean
    begin
        exit(ChartShown);
    end;

    procedure RunState(): Boolean
    begin
        exit(Running);
    end;
}

pageextension 67583 "PAG RFR Lines Ext" extends "XA RFR Lines"
{
    layout
    {
        modify(Spare)
        {
            Visible = not Flag;
        }
        addafter(Spare)
        {
            field(ExtQty; ExtQty)
            {
                ApplicationArea = All;
                Visible = Flag;
            }
            field(ExtDay; Rec."Day No.")
            {
                ApplicationArea = All;
                Visible = Flag;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Add('XRO');
        Flag := Switches.RunState();
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('XR' + Format(Rec."Day No."));
        if not Flag then
            exit;
        ExtQty := Rec.Capacity;
    end;

    var
        Walker: Codeunit "XA RFW Walker";
        Switches: Codeunit "PAG RFR Switches";
        Flag: Boolean;
        ExtQty: Decimal;
}

pageextension 67584 "PAG RFR Host Ext" extends "XA RFR Host"
{
    layout
    {
        modify(PeriodLen)
        {
            Editable = not LockPeriodLen;

            trigger OnAfterValidate()
            begin
                Walker.Add('XA');
                if Flag then
                    CurrPage.Chart.Page.SetData('A');
            end;
        }
        modify(Again)
        {
            Editable = not LockAgain;
        }
        addlast(Content)
        {
            part(Chart; "XA RFR Chart")
            {
                ApplicationArea = All;
                Visible = ShowChart;
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(PreviousSet)
            {
                ApplicationArea = All;
                Visible = Flag;
                Enabled = Flag;
            }
            action(NextSet)
            {
                ApplicationArea = All;
                Visible = Flag;
                Enabled = Flag;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Add('XO');
        LockAgain := Switches.LockAgain();
        LockPeriodLen := Switches.LockPeriodLen();
        ShowChart := Switches.ShowChart();
        Flag := Switches.RunState();
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('XG');
        if not Flag then
            exit;
        CurrPage.Chart.Page.SetData('G');
    end;

    trigger OnClosePage()
    begin
        Walker.Add('XC');
        if not Flag then
            exit;
    end;

    var
        Walker: Codeunit "XA RFW Walker";
        Switches: Codeunit "PAG RFR Switches";
        LockAgain: Boolean;
        LockPeriodLen: Boolean;
        ShowChart: Boolean;
        Flag: Boolean;
}

pageextension 67585 "PAG RFR Host S Ext" extends "XA RFR Host S"
{
    layout
    {
        modify(PeriodLen)
        {
            Editable = not LockPeriodLen;

            trigger OnAfterValidate()
            begin
                Walker.Add('XA');
                if Flag then
                    CurrPage.Chart.Page.SetData('A');
            end;
        }
        modify(Again)
        {
            Editable = not LockAgain;
        }
        addlast(Content)
        {
            part(Chart; "XA RFR Chart")
            {
                ApplicationArea = All;
                Visible = ShowChart;
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(PreviousSet)
            {
                ApplicationArea = All;
                Visible = Flag;
                Enabled = Flag;
            }
            action(NextSet)
            {
                ApplicationArea = All;
                Visible = Flag;
                Enabled = Flag;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Add('XO');
        LockAgain := Switches.LockAgain();
        LockPeriodLen := Switches.LockPeriodLen();
        ShowChart := Switches.ShowChart();
        Flag := Switches.RunState();
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('XG');
        if not Flag then
            exit;
        CurrPage.Chart.Page.SetData('G');
    end;

    trigger OnClosePage()
    begin
        Walker.Add('XC');
        if not Flag then
            exit;
    end;

    var
        Walker: Codeunit "XA RFW Walker";
        Switches: Codeunit "PAG RFR Switches";
        LockAgain: Boolean;
        LockPeriodLen: Boolean;
        ShowChart: Boolean;
        Flag: Boolean;
}
