// Facts: what BC reads when a page closes whose list part was filled before the part's first read.
// Fixtures: PartHostFilledOpenObjects.al (tables "PHF Host", "PHF Row", codeunit "PHF Log", page "PHF Card").
// local object: its triggers and properties are what the tests check (a second part that logs with its own tag)
page 65066 "PHF B Lines"
{
    PageType = ListPart;
    SourceTable = "PHF Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add(Tag + 'O');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "PHF Log";
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add(Tag + 'F' + Which + ':' + Format(Found, 0, 2) + '>' + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "PHF Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add(Tag + 'N' + Format(Steps) + ':' + Format(Moved) + '>' + Format(Rec."Line No."));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add(Tag + 'R' + Format(Rec."Line No."));
    end;

    procedure Fill()
    var
        Log: Codeunit "PHF Log";
        LineNo: Integer;
    begin
        Rec.DeleteAll();
        for LineNo := 1 to Log.RowCount() do begin
            Rec."Line No." := LineNo;
            Rec."Host No." := 'H1';
            Rec.Insert();
        end;
        Rec.Get(Log.Position());
        Log.Add(Tag + 'filled@' + Format(Rec."Line No."));
    end;

    procedure MoveLast()
    var
        Log: Codeunit "PHF Log";
    begin
        Rec.FindLast();
        Log.Add(Tag + 'moved@' + Format(Rec."Line No."));
    end;

    var
        Tag: Label 'b.', Locked = true;
}

// local object: its triggers and properties are what the tests check (a part with close triggers)
page 65067 "PHF Close Lines"
{
    PageType = ListPart;
    SourceTable = "PHF Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add(Tag + 'O');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "PHF Log";
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add(Tag + 'F' + Which + ':' + Format(Found, 0, 2) + '>' + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "PHF Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add(Tag + 'N' + Format(Steps) + ':' + Format(Moved) + '>' + Format(Rec."Line No."));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add(Tag + 'R' + Format(Rec."Line No."));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add(Tag + 'Q');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add(Tag + 'C');
    end;

    procedure Fill()
    var
        Log: Codeunit "PHF Log";
        LineNo: Integer;
    begin
        Rec.DeleteAll();
        for LineNo := 1 to Log.RowCount() do begin
            Rec."Line No." := LineNo;
            Rec."Host No." := 'H1';
            Rec.Insert();
        end;
        Rec.Get(Log.Position());
        Log.Add(Tag + 'filled@' + Format(Rec."Line No."));
    end;

    var
        Tag: Label 'p.', Locked = true;
}

// local object: its triggers and properties are what the tests check (a host with two filled parts)
page 65068 "PHF Two Card"
{
    PageType = Card;
    SourceTable = "PHF Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "PHF Lines") { ApplicationArea = All; }
            part(Second; "PHF B Lines") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('H.R');
        if Log.FillsAt('HostGetRecord') then begin
            CurrPage.Lines.Page.Fill();
            CurrPage.Second.Page.Fill();
        end;
    end;
}

// local object: its triggers and properties are what the tests check (a host and a part with close triggers)
page 65069 "PHF Close Card"
{
    PageType = Card;
    SourceTable = "PHF Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "PHF Close Lines") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('H.R');
        if Log.FillsAt('HostGetRecord') then begin
            CurrPage.Lines.Page.Fill();
        end;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('H.Q');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('H.C');
    end;
}

// local object: its triggers and properties are what the tests check (a host whose actions move, hide or close)
page 65070 "PHF Act Card"
{
    PageType = Card;
    SourceTable = "PHF Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "PHF B Lines") { ApplicationArea = All; Visible = ShowLines; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MoveLast)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.MoveLast();
                end;
            }
            action(Hide)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ShowLines := false;
                end;
            }
            action(HideUpdate)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ShowLines := false;
                    CurrPage.Update(false);
                end;
            }
            action(Shut)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Close();
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('H.R');
        if Log.FillsAt('HostGetRecord') then begin
            CurrPage.Lines.Page.Fill();
        end;
    end;

    trigger OnInit()
    begin
        ShowLines := true;
    end;

    var
        ShowLines: Boolean;
}

// local object: its triggers and properties are what the tests check (a third part that logs with its own tag)
page 65071 "PHF C Lines"
{
    PageType = ListPart;
    SourceTable = "PHF Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add(Tag + 'O');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "PHF Log";
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add(Tag + 'F' + Which + ':' + Format(Found, 0, 2) + '>' + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "PHF Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add(Tag + 'N' + Format(Steps) + ':' + Format(Moved) + '>' + Format(Rec."Line No."));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add(Tag + 'R' + Format(Rec."Line No."));
    end;

    procedure Fill()
    var
        Log: Codeunit "PHF Log";
        LineNo: Integer;
    begin
        Rec.DeleteAll();
        for LineNo := 1 to Log.RowCount() do begin
            Rec."Line No." := LineNo;
            Rec."Host No." := 'H1';
            Rec.Insert();
        end;
        Rec.Get(Log.Position());
        Log.Add(Tag + 'filled@' + Format(Rec."Line No."));
    end;

    procedure MoveLast()
    var
        Log: Codeunit "PHF Log";
    begin
        Rec.FindLast();
        Log.Add(Tag + 'moved@' + Format(Rec."Line No."));
    end;

    var
        Tag: Label 'c.', Locked = true;
}

// local object: its triggers and properties are what the tests check (a part nothing fills, with no triggers)
page 65072 "PHF Plain Lines"
{
    PageType = ListPart;
    SourceTable = "PHF Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
        }
    }
}

// local object: its triggers and properties are what the tests check (a host with three filled parts and one unfilled between)
page 65073 "PHF Three Card"
{
    PageType = Card;
    SourceTable = "PHF Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "PHF Lines") { ApplicationArea = All; }
            part(Plain; "PHF Plain Lines") { ApplicationArea = All; }
            part(Second; "PHF B Lines") { ApplicationArea = All; }
            part(Third; "PHF C Lines") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('H.R');
        if Log.FillsAt('HostGetRecord') then begin
            CurrPage.Lines.Page.Fill();
            CurrPage.Second.Page.Fill();
            CurrPage.Third.Page.Fill();
        end;
    end;
}
