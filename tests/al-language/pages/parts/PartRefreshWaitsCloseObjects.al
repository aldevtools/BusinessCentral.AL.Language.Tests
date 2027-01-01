// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onclosepage-page-trigger
// Scope: in-scope
// Fixtures used: tests/al-language-xapp-a/PartRefreshWaitsXaObjects.al (table 77490, table 77491, walker codeunit 77490, part page 77490)
// local object: the host and the ListPart of pages/parts/PartRefreshWaitsThenMoves.al with close triggers, which the tests measure:
//   page 77694 is "XA RFW Host" with OnQueryClosePage (HQ(<action>) in the log) and OnClosePage (HC); page 77695 is "XA RFW Lines"
//   with OnClosePage (LC), hosted by page 77696, which has no close trigger. The hosts leave out the actions.
// BC versions: 27-29

page 77694 "PAG RFW Close Host"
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
            part(Lines; "XA RFW Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.SetLength('G', PeriodLen);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Walker.Add('HQ(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Walker.Add('HC');
    end;

    var
        Walker: Codeunit "XA RFW Walker";
        PeriodLen: Integer;
        Again: Boolean;
}

page 77695 "PAG RFW Close Lines"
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
    end;

    trigger OnClosePage()
    begin
        Walker.Add('LC');
    end;

    var
        Walker: Codeunit "XA RFW Walker";
        Pos: Integer;
        Length: Integer;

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

page 77696 "PAG RFW Close Lines Host"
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
            part(Lines; "PAG RFW Close Lines")
            {
                ApplicationArea = All;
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
