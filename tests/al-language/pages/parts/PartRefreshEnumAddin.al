// Scope: in-scope
// Fixtures used: tests/al-language-xapp-a/PartRefreshEnumAddinXaObjects.al (pages 78717 to 78720) and
//   PartRefreshReads.al (switches codeunit 67587)
// local object: the extensions of the Enum and control add-in read cells' pages are what the cells measure.
// The extensions for those cells of PartRefreshWaitsThenMoves.al (al-runner issue 10470), each a copy of pageextension 67584;
//   they differ in the page extended and the CardPart added. The tests are in that file, because its test codeunit owns the
//   walker's log.
// BC versions: 27-29

pageextension 67588 "PAG RFR Host E Ext" extends "XA RFR Host E"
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

pageextension 67589 "PAG RFR Host A Ext" extends "XA RFR Host A"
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
            part(Chart; "XA RFR Chart A")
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

pageextension 67590 "PAG RFR Host EA Ext" extends "XA RFR Host EA"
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
            part(Chart; "XA RFR Chart A")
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
