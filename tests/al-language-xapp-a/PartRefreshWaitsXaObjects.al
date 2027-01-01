// Scope: in-scope
// Cross-app fixture for pages/parts/PartRefreshWaitsThenMoves.al (al-runner issue 10470): the pages another app extends there.
// Base Application's page 99000887 "Work Center Load" is a ListPlus host of the ListPart "Work Center Load Lines", page 99000888,
// which serves period rows from OnFindRecord and OnNextRecord; other apps extend both. Object ids: tables 77490 and 77491,
// codeunit 77490, pages 77490 to 77497.
// BC versions: 27-29

table 77490 "XA RFW Day"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Day No."; Integer) { }
        field(2; Capacity; Integer) { }
        field(3; Allocated; Integer) { }
    }

    keys
    {
        key(PK; "Day No.") { Clustered = true; }
    }
}

table 77491 "XA RFW Host Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

// Serves one row per period of Length days over days 1 to LastDayNo (a period starts on day 1, 1 + Length, ...; Length 0 or 1
// is a day per row), the first read on StartDayNo. '=' finds only the start of a period, '>' the next start, '<' the one before.
// Log: F(<which>)=<Y|N>:<day> for OnFindRecord, N(<steps>)=<moved>:<day> for OnNextRecord, R<day> for OnAfterGetRecord.
codeunit 77490 "XA RFW Walker"
{
    SingleInstance = true;

    var
        Entries: Text;
        LastDayNo: Integer;
        StartDayNo: Integer;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit(Result);
    end;

    procedure SetDays(NewLastDayNo: Integer; NewStartDayNo: Integer)
    begin
        LastDayNo := NewLastDayNo;
        StartDayNo := NewStartDayNo;
        Entries := '';
    end;

    local procedure Len(Length: Integer): Integer
    begin
        if Length < 1 then
            exit(1);
        exit(Length);
    end;

    local procedure IsStart(No: Integer; Length: Integer): Boolean
    begin
        exit((No >= 1) and (No <= LastDayNo) and ((No - 1) mod Len(Length) = 0));
    end;

    local procedure StartOf(No: Integer; Length: Integer): Integer
    begin
        exit(No - ((No - 1) mod Len(Length)));
    end;

    local procedure Fill(var Row: Record "XA RFW Day" temporary; No: Integer)
    begin
        if not Row.Get(No) then begin
            Row.Init();
            Row."Day No." := No;
            Row.Capacity := No * 10;
            Row.Allocated := No * 3;
            Row.Insert();
        end;
    end;

    procedure Find(var Row: Record "XA RFW Day" temporary; var Pos: Integer; Length: Integer; Which: Text): Boolean
    var
        i: Integer;
        No: Integer;
        Found: Boolean;
        YesNo: Text;
    begin
        if Pos = 0 then
            Pos := StartDayNo;
        No := Pos;
        for i := 1 to StrLen(Which) do
            if not Found then
                case Which[i] of
                    '=':
                        Found := IsStart(No, Length);
                    '>':
                        if StartOf(No, Length) + Len(Length) <= StartOf(LastDayNo, Length) then begin
                            No := StartOf(No, Length) + Len(Length);
                            Found := true;
                        end;
                    '<':
                        if IsStart(No, Length) and (No > 1) then begin
                            No := No - Len(Length);
                            Found := true;
                        end else
                            if (not IsStart(No, Length)) and (StartOf(No, Length) >= 1) then begin
                                No := StartOf(No, Length);
                                Found := true;
                            end;
                    '-':
                        begin
                            No := 1;
                            Found := true;
                        end;
                    '+':
                        begin
                            No := StartOf(LastDayNo, Length);
                            Found := true;
                        end;
                end;
        YesNo := 'N';
        if Found then begin
            Pos := No;
            Fill(Row, Pos);
            YesNo := 'Y';
        end;
        Add('F(' + Which + ')=' + YesNo + ':' + Format(Pos));
        exit(Found);
    end;

    procedure Next(var Row: Record "XA RFW Day" temporary; var Pos: Integer; Length: Integer; Steps: Integer): Integer
    var
        Target: Integer;
        Result: Integer;
    begin
        if Row."Day No." <> Pos then
            Pos := Row."Day No.";
        Target := Pos + Steps * Len(Length);
        if Target < 1 then
            Target := 1;
        if Target > StartOf(LastDayNo, Length) then
            Target := StartOf(LastDayNo, Length);
        Result := (Target - Pos) div Len(Length);
        if Result <> 0 then begin
            Pos := Target;
            Fill(Row, Pos);
        end;
        Add('N(' + Format(Steps) + ')=' + Format(Result) + ':' + Format(Pos));
        exit(Result);
    end;
}

page 77490 "XA RFW Lines"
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

// The same part, which pages/parts/PartRefreshWaitsThenMoves.al extends.
page 77491 "XA RFW Lines X"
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

page 77492 "XA RFW Host"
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

page 77493 "XA RFW Host E"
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

page 77494 "XA RFW Host L"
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
            part(Lines; "XA RFW Lines X")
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

page 77495 "XA RFW Host B"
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
            part(Lines; "XA RFW Lines X")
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

// A top-level list with the triggers of the part and its own actions that ask for the update.
page 77496 "XA RFW List"
{
    PageType = List;
    SourceTable = "XA RFW Day";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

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

    actions
    {
        area(Processing)
        {
            action(AskUpdateAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    AskUpdate('L');
                end;
            }
            action(RefillAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    SetLength('L', 2);
                end;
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

// The part a page extension adds, hidden, to the extended hosts.
page 77497 "XA RFW Side"
{
    PageType = ListPart;
    SourceTable = "XA RFW Host Row";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}
