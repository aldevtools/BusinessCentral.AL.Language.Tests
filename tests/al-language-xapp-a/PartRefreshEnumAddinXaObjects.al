// Scope: in-scope
// Cross-app fixture for the Enum variable and control add-in read cells of pages/parts/PartRefreshWaitsThenMoves.al (al-runner
// issue 10470): the host of PartRefreshReadsXaObjects.al again with Enum variable controls (78717), its CardPart again with a
// control add-in (78718), that host again for the add-in cells (78719) and the Enum host again for the cell with
// both (78720). Separate pages, so no older cell changes. Object ids: pages 78717 to 78720, enums 78713 and 78714.
// local object: the Enum variable controls and the control add-in on the added CardPart are what the cells measure.
// BC versions: 27-29

controladdin "XA RFR Addin"
{
    RequestedHeight = 50;
    RequestedWidth = 50;

    event Ready();
}

enum 78713 "XA RFR Len"
{
    value(0; Zero) { Caption = 'Zero days'; }
    value(2; Two) { Caption = 'Two days'; }
    value(3; Three) { Caption = 'Three days'; }
}

enum 78714 "XA RFR Flag"
{
    value(0; Unset) { Caption = 'Not asked'; }
    value(1; Asked) { Caption = 'Asked again'; }
}

page 78717 "XA RFR Host E"
{
    PageType = ListPlus;
    SourceTable = "XA RFW Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(PeriodLen; PeriodLen)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.SetLength('V', PeriodLen.AsInteger());
                    end;
                }
                field(Again; Again)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.AskUpdate('V');
                    end;
                }
            }
            part(Lines; "XA RFR Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AskUpdateAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.AskUpdate('C');
                end;
            }
            action(RefillAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.SetLength('C', 2);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.SetLength('G', PeriodLen.AsInteger());
    end;

    var
        PeriodLen: Enum "XA RFR Len";
        Again: Enum "XA RFR Flag";
}

page 78718 "XA RFR Chart A"
{
    PageType = CardPart;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(StatusText; StatusText) { ApplicationArea = All; }
            usercontrol(Graph; "XA RFR Addin")
            {
                ApplicationArea = All;

                trigger Ready()
                begin
                    Walker.Add('AR');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Add('CO');
    end;

    var
        Walker: Codeunit "XA RFW Walker";
        StatusText: Text;

    // The shape of a chart part's setters that a host calls from its triggers.
    procedure SetData(Who: Text)
    begin
        Walker.Add('CH(' + Who + ')');
        StatusText := Who;
    end;
}

page 78719 "XA RFR Host A"
{
    PageType = ListPlus;
    SourceTable = "XA RFW Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(PeriodLen; PeriodLen)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.SetLength('V', PeriodLen);
                    end;
                }
                field(Again; Again)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.AskUpdate('V');
                    end;
                }
            }
            part(Lines; "XA RFR Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AskUpdateAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.AskUpdate('C');
                end;
            }
            action(RefillAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.SetLength('C', 2);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.SetLength('G', PeriodLen);
    end;

    var
        PeriodLen: Integer;
        Again: Boolean;
}

page 78720 "XA RFR Host EA"
{
    PageType = ListPlus;
    SourceTable = "XA RFW Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(PeriodLen; PeriodLen)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.SetLength('V', PeriodLen.AsInteger());
                    end;
                }
                field(Again; Again)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.AskUpdate('V');
                    end;
                }
            }
            part(Lines; "XA RFR Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AskUpdateAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.AskUpdate('C');
                end;
            }
            action(RefillAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.SetLength('C', 2);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.SetLength('G', PeriodLen.AsInteger());
    end;

    var
        PeriodLen: Enum "XA RFR Len";
        Again: Enum "XA RFR Flag";
}
