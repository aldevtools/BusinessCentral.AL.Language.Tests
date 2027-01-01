// Scope: in-scope
// Cross-app fixture for the read cells of pages/parts/PartRefreshWaitsThenMoves.al (al-runner issue 10470): the lines part and
// the host of PartRefreshSubscriberXaObjects.al again, with a Spare column for the test app's extension to hide and another
// integration event that only a manual subscriber takes; the same host with SaveValues; and a CardPart for the host's
// extension to add. Separate pages, so no older cell changes. Object ids: pages 78713 to 78716.
// local object: the event, the Spare column, SaveValues on the host and the CardPart a host extension adds are what the cells
//   measure.
// BC versions: 27-29

page 78713 "XA RFR Lines"
{
    PageType = ListPart;
    SourceTable = "XA RFW Day";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    LinksAllowed = false;
    SaveValues = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                ShowCaption = false;
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
                field(Capacity; Rec.Capacity) { ApplicationArea = All; }
                field(Allocated; Rec.Allocated) { ApplicationArea = All; }
                field(Spare; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Add('O');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Walker.Find(Rec, Pos, Length, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Length, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Pos := Rec."Day No.";
        Walker.Add('R' + Format(Rec."Day No."));
        OnAfterCalcDayRow(Rec);
    end;

    var
        Walker: Codeunit "XA RFW Walker";
        Pos: Integer;
        Length: Integer;

    [IntegrationEvent(false, false)]
    local procedure OnAfterCalcDayRow(var Row: Record "XA RFW Day" temporary)
    begin
    end;

    // The shape of the load lines' SetLines: empty the temporary table, take the new period length, ask for the update.
    procedure SetLength(Who: Text; NewLength: Integer)
    begin
        Walker.Add('U(' + Who + '/' + Format(NewLength) + '):' + Format(Pos));
        Rec.DeleteAll();
        Length := NewLength;
        CurrPage.Update(false);
    end;

    // The update alone: the rows and the length stay.
    procedure AskUpdate(Who: Text)
    begin
        Walker.Add('A(' + Who + '):' + Format(Pos));
        CurrPage.Update(false);
    end;
}

page 78714 "XA RFR Host"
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

page 78715 "XA RFR Host S"
{
    PageType = ListPlus;
    SourceTable = "XA RFW Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;
    SaveValues = true;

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

page 78716 "XA RFR Chart"
{
    PageType = CardPart;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(StatusText; StatusText) { ApplicationArea = All; }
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
