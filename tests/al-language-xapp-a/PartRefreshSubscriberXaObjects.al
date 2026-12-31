// Scope: in-scope
// Cross-app fixture for the subscriber cells of pages/parts/PartRefreshWaitsThenMoves.al (al-runner issue 10470): the lines
// part and the hosts of PartRefreshWaitsXaObjects.al (pages 77491, 77494, 77495) again, with one difference: the lines'
// OnAfterGetRecord raises an integration event that the test app subscribes to. Separate pages, so the subscriber reaches
// none of the older cells. Object ids: pages 78710 to 78712.
// local object: the event raised from the lines' OnAfterGetRecord, on the triggers of the older pages, is what the cells
//   measure.
// BC versions: 27-29

page 78710 "XA RFS Lines"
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
        OnAfterGetDayRow(Rec);
    end;

    var
        Walker: Codeunit "XA RFW Walker";
        Pos: Integer;
        Length: Integer;

    [IntegrationEvent(false, false)]
    local procedure OnAfterGetDayRow(var Row: Record "XA RFW Day" temporary)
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

page 78711 "XA RFS Host L"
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
            part(Lines; "XA RFS Lines")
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

page 78712 "XA RFS Host B"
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
            part(Lines; "XA RFS Lines")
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
