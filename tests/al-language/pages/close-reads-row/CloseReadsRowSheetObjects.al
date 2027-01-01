page 78424 "CRR Sheet Part Get"
{
    PageType = ListPart;
    SourceTable = "CRR Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "CRR Sheet Log";

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 9));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + ':' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;
}

page 78425 "CRR Sheet Get"
{
    PageType = Worksheet;
    SourceTable = "CRR Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Hosts)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "CRR Sheet Part Get")
            {
                ApplicationArea = All;
                SubPageLink = "Host No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "CRR Sheet Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('g' + Rec."No.");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('q' + Rec."No.");
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('x' + Rec."No.");
    end;
}

page 78426 "CRR Sheet Part Curr"
{
    PageType = ListPart;
    SourceTable = "CRR Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "CRR Sheet Log";

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 9));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + ':' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

page 78427 "CRR Sheet Curr"
{
    PageType = Worksheet;
    SourceTable = "CRR Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Hosts)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "CRR Sheet Part Curr")
            {
                ApplicationArea = All;
                SubPageLink = "Host No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "CRR Sheet Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c' + Rec."No.");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('q' + Rec."No.");
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('x' + Rec."No.");
    end;
}

page 78428 "CRR Sheet Part Both"
{
    PageType = ListPart;
    SourceTable = "CRR Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "CRR Sheet Log";

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 9));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + ':' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

page 78429 "CRR Sheet Both"
{
    PageType = Worksheet;
    SourceTable = "CRR Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Hosts)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "CRR Sheet Part Both")
            {
                ApplicationArea = All;
                SubPageLink = "Host No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "CRR Sheet Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('g' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c' + Rec."No.");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('q' + Rec."No.");
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('x' + Rec."No.");
    end;
}
