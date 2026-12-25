// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-next-method
// Scope: in-scope
// Fixtures used: none
//
// Objects of the HeldRowMoves*.al tests: which triggers a page runs when a test moves on it (al-runner 11770).
// Every page is one page type over one source with one set of record triggers. Each trigger writes one entry to the log:
//   F<Which>:<row> OnFindRecord, N<Steps>=<answer>:<row> OnNextRecord, G:<row> OnAfterGetRecord, C:<row> OnAfterGetCurrRecord,
//   M:<row> OnModifyRecord. <row> is "Line No." of Rec when the trigger ends. The entries of the details part start with 'd'.
// Sets: Find = F; FindNext = F, N; FindGetCurr = F, G, C; AllTriggers = F, N, G, C, M; GetCurr = G, C.
// Sheet = Worksheet, TSheet = Worksheet over a temporary table that OnOpenPage fills, TList = the same as a List,
// Card and Doc = a Card or Document whose only part is the ListPart of that set.

// local object: the rows the pages walk; the test pages write them.
table 68515 "TP HRM Head"
{
    fields
    {
        field(1; "No."; Code[10]) { DataClassification = CustomerContent; }
        field(2; Name; Text[30]) { DataClassification = CustomerContent; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

// local object: the rows the pages walk; the test pages write them.
table 68516 "TP HRM Line"
{
    fields
    {
        field(1; "Head No."; Code[10]) { DataClassification = CustomerContent; }
        field(2; "Line No."; Integer) { DataClassification = CustomerContent; }
        field(3; Name; Text[30]) { DataClassification = CustomerContent; }
    }
    keys { key(PK; "Head No.", "Line No.") { Clustered = true; } }
}

// local object: its page type, its source and the set of its triggers are under test.
page 68515 "TP HRM Sheet Find"
{
    PageType = Worksheet;
    SourceTable = "TP HRM Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        L.Add('F' + Which + ':' + Format(Rec."Line No."));
        exit(Found);
    end;

    var
        L: Codeunit "TP HRM Sheet Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68516 "TP HRM Sheet FindNext"
{
    PageType = Worksheet;
    SourceTable = "TP HRM Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        L.Add('F' + Which + ':' + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Done: Integer;
    begin
        Done := Rec.Next(Steps);
        L.Add('N' + Format(Steps) + '=' + Format(Done) + ':' + Format(Rec."Line No."));
        exit(Done);
    end;

    var
        L: Codeunit "TP HRM Sheet Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68517 "TP HRM TSheet FindNext"
{
    PageType = Worksheet;
    SourceTable = "TP HRM Line";
    ApplicationArea = All;
    SourceTableTemporary = true;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Db: Record "TP HRM Line";
    begin
        if Db.FindSet() then
            repeat
                Rec := Db;
                Rec.Insert();
            until Db.Next() = 0;
        if Rec.FindFirst() then;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        L.Add('F' + Which + ':' + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Done: Integer;
    begin
        Done := Rec.Next(Steps);
        L.Add('N' + Format(Steps) + '=' + Format(Done) + ':' + Format(Rec."Line No."));
        exit(Done);
    end;

    var
        L: Codeunit "TP HRM Sheet Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68518 "TP HRM Sheet FindGetCurr"
{
    PageType = Worksheet;
    SourceTable = "TP HRM Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        L.Add('F' + Which + ':' + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnAfterGetRecord()
    begin
        L.Add('G:' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        L.Add('C:' + Format(Rec."Line No."));
    end;

    var
        L: Codeunit "TP HRM Sheet Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68519 "TP HRM Sheet AllTriggers"
{
    PageType = Worksheet;
    SourceTable = "TP HRM Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        L.Add('F' + Which + ':' + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Done: Integer;
    begin
        Done := Rec.Next(Steps);
        L.Add('N' + Format(Steps) + '=' + Format(Done) + ':' + Format(Rec."Line No."));
        exit(Done);
    end;

    trigger OnAfterGetRecord()
    begin
        L.Add('G:' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        L.Add('C:' + Format(Rec."Line No."));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        L.Add('M:' + Format(Rec."Line No."));
        exit(true);
    end;

    var
        L: Codeunit "TP HRM Sheet Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68520 "TP HRM TSheet AllTriggers"
{
    PageType = Worksheet;
    SourceTable = "TP HRM Line";
    ApplicationArea = All;
    SourceTableTemporary = true;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Db: Record "TP HRM Line";
    begin
        if Db.FindSet() then
            repeat
                Rec := Db;
                Rec.Insert();
            until Db.Next() = 0;
        if Rec.FindFirst() then;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        L.Add('F' + Which + ':' + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Done: Integer;
    begin
        Done := Rec.Next(Steps);
        L.Add('N' + Format(Steps) + '=' + Format(Done) + ':' + Format(Rec."Line No."));
        exit(Done);
    end;

    trigger OnAfterGetRecord()
    begin
        L.Add('G:' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        L.Add('C:' + Format(Rec."Line No."));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        L.Add('M:' + Format(Rec."Line No."));
        exit(true);
    end;

    var
        L: Codeunit "TP HRM Sheet Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68521 "TP HRM Sheet GetCurr"
{
    PageType = Worksheet;
    SourceTable = "TP HRM Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        L.Add('G:' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        L.Add('C:' + Format(Rec."Line No."));
    end;

    var
        L: Codeunit "TP HRM Sheet Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68522 "TP HRM TSheet GetCurr"
{
    PageType = Worksheet;
    SourceTable = "TP HRM Line";
    ApplicationArea = All;
    SourceTableTemporary = true;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Db: Record "TP HRM Line";
    begin
        if Db.FindSet() then
            repeat
                Rec := Db;
                Rec.Insert();
            until Db.Next() = 0;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        L.Add('G:' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        L.Add('C:' + Format(Rec."Line No."));
    end;

    var
        L: Codeunit "TP HRM Sheet Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68523 "TP HRM List Find"
{
    PageType = List;
    SourceTable = "TP HRM Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        L.Add('F' + Which + ':' + Format(Rec."Line No."));
        exit(Found);
    end;

    var
        L: Codeunit "TP HRM List Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68524 "TP HRM List FindNext"
{
    PageType = List;
    SourceTable = "TP HRM Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        L.Add('F' + Which + ':' + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Done: Integer;
    begin
        Done := Rec.Next(Steps);
        L.Add('N' + Format(Steps) + '=' + Format(Done) + ':' + Format(Rec."Line No."));
        exit(Done);
    end;

    var
        L: Codeunit "TP HRM List Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68525 "TP HRM List FindGetCurr"
{
    PageType = List;
    SourceTable = "TP HRM Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        L.Add('F' + Which + ':' + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnAfterGetRecord()
    begin
        L.Add('G:' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        L.Add('C:' + Format(Rec."Line No."));
    end;

    var
        L: Codeunit "TP HRM List Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68526 "TP HRM List AllTriggers"
{
    PageType = List;
    SourceTable = "TP HRM Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        L.Add('F' + Which + ':' + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Done: Integer;
    begin
        Done := Rec.Next(Steps);
        L.Add('N' + Format(Steps) + '=' + Format(Done) + ':' + Format(Rec."Line No."));
        exit(Done);
    end;

    trigger OnAfterGetRecord()
    begin
        L.Add('G:' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        L.Add('C:' + Format(Rec."Line No."));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        L.Add('M:' + Format(Rec."Line No."));
        exit(true);
    end;

    var
        L: Codeunit "TP HRM List Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68527 "TP HRM TList AllTriggers"
{
    PageType = List;
    SourceTable = "TP HRM Line";
    ApplicationArea = All;
    SourceTableTemporary = true;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Db: Record "TP HRM Line";
    begin
        if Db.FindSet() then
            repeat
                Rec := Db;
                Rec.Insert();
            until Db.Next() = 0;
        if Rec.FindFirst() then;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        L.Add('F' + Which + ':' + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Done: Integer;
    begin
        Done := Rec.Next(Steps);
        L.Add('N' + Format(Steps) + '=' + Format(Done) + ':' + Format(Rec."Line No."));
        exit(Done);
    end;

    trigger OnAfterGetRecord()
    begin
        L.Add('G:' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        L.Add('C:' + Format(Rec."Line No."));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        L.Add('M:' + Format(Rec."Line No."));
        exit(true);
    end;

    var
        L: Codeunit "TP HRM List Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68528 "TP HRM List GetCurr"
{
    PageType = List;
    SourceTable = "TP HRM Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        L.Add('G:' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        L.Add('C:' + Format(Rec."Line No."));
    end;

    var
        L: Codeunit "TP HRM List Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68529 "TP HRM Part Find"
{
    PageType = ListPart;
    SourceTable = "TP HRM Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        L.Add('F' + Which + ':' + Format(Rec."Line No."));
        exit(Found);
    end;

    var
        L: Codeunit "TP HRM Part Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68530 "TP HRM Card Find"
{
    PageType = Card;
    SourceTable = "TP HRM Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "TP HRM Part Find")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

// local object: its page type, its source and the set of its triggers are under test.
page 68531 "TP HRM Part FindNext"
{
    PageType = ListPart;
    SourceTable = "TP HRM Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        L.Add('F' + Which + ':' + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Done: Integer;
    begin
        Done := Rec.Next(Steps);
        L.Add('N' + Format(Steps) + '=' + Format(Done) + ':' + Format(Rec."Line No."));
        exit(Done);
    end;

    var
        L: Codeunit "TP HRM Part Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68532 "TP HRM Card FindNext"
{
    PageType = Card;
    SourceTable = "TP HRM Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "TP HRM Part FindNext")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

// local object: its page type, its source and the set of its triggers are under test.
page 68533 "TP HRM Part FindGetCurr"
{
    PageType = ListPart;
    SourceTable = "TP HRM Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        L.Add('F' + Which + ':' + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnAfterGetRecord()
    begin
        L.Add('G:' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        L.Add('C:' + Format(Rec."Line No."));
    end;

    var
        L: Codeunit "TP HRM Part Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68534 "TP HRM Card FindGetCurr"
{
    PageType = Card;
    SourceTable = "TP HRM Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "TP HRM Part FindGetCurr")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

// local object: its page type, its source and the set of its triggers are under test.
page 68535 "TP HRM Doc FindGetCurr"
{
    PageType = Document;
    SourceTable = "TP HRM Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "TP HRM Part FindGetCurr")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

// local object: its page type, its source and the set of its triggers are under test.
page 68536 "TP HRM Part AllTriggers"
{
    PageType = ListPart;
    SourceTable = "TP HRM Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        L.Add('F' + Which + ':' + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Done: Integer;
    begin
        Done := Rec.Next(Steps);
        L.Add('N' + Format(Steps) + '=' + Format(Done) + ':' + Format(Rec."Line No."));
        exit(Done);
    end;

    trigger OnAfterGetRecord()
    begin
        L.Add('G:' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        L.Add('C:' + Format(Rec."Line No."));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        L.Add('M:' + Format(Rec."Line No."));
        exit(true);
    end;

    var
        L: Codeunit "TP HRM Part Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68537 "TP HRM Card AllTriggers"
{
    PageType = Card;
    SourceTable = "TP HRM Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "TP HRM Part AllTriggers")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

// local object: its page type, its source and the set of its triggers are under test.
page 68538 "TP HRM Doc AllTriggers"
{
    PageType = Document;
    SourceTable = "TP HRM Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "TP HRM Part AllTriggers")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

// local object: its page type, its source and the set of its triggers are under test.
page 68539 "TP HRM Part GetCurr"
{
    PageType = ListPart;
    SourceTable = "TP HRM Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        L.Add('G:' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        L.Add('C:' + Format(Rec."Line No."));
    end;

    var
        L: Codeunit "TP HRM Part Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68540 "TP HRM Card GetCurr"
{
    PageType = Card;
    SourceTable = "TP HRM Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "TP HRM Part GetCurr")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

// local object: its page type, its source and the set of its triggers are under test.
page 68541 "TP HRM Doc GetCurr"
{
    PageType = Document;
    SourceTable = "TP HRM Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "TP HRM Part GetCurr")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

// local object: its page type, its source and the set of its triggers are under test.
page 68542 "TP HRM Details Part"
{
    PageType = ListPart;
    SourceTable = "TP HRM Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        L.Add('dF' + Which + ':' + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Done: Integer;
    begin
        Done := Rec.Next(Steps);
        L.Add('dN' + Format(Steps) + '=' + Format(Done) + ':' + Format(Rec."Line No."));
        exit(Done);
    end;

    trigger OnAfterGetRecord()
    begin
        L.Add('dG:' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        L.Add('dC:' + Format(Rec."Line No."));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        L.Add('dM:' + Format(Rec."Line No."));
        exit(true);
    end;

    var
        L: Codeunit "TP HRM Part Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68543 "TP HRM Provider Card"
{
    PageType = Card;
    SourceTable = "TP HRM Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "TP HRM Part AllTriggers")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
            part(Details; "TP HRM Details Part")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Head No." = field("Head No."), "Line No." = field("Line No.");
            }
        }
    }
}

// local object: the rows every test starts from, or the log of the triggers that ran (one per test codeunit).
codeunit 68500 "TP HRM Rows"
{
    procedure Seed(Parts: Boolean)
    var
        Head: Record "TP HRM Head";
        Line: Record "TP HRM Line";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        AddHead('A', 3);
        if not Parts then
            exit;
        AddHead('B', 0);
        AddHead('C', 1);
        AddHead('D', 2);
    end;

    local procedure AddHead(No: Code[10]; Lines: Integer)
    var
        Head: Record "TP HRM Head";
        Line: Record "TP HRM Line";
        i: Integer;
    begin
        Head."No." := No;
        Head.Insert();
        for i := 1 to Lines do begin
            Line."Head No." := No;
            Line."Line No." := i;
            Line.Name := No + Format(i);
            Line.Insert();
        end;
    end;

    procedure Stored() R: Text
    var
        Line: Record "TP HRM Line";
    begin
        Line.SetFilter("Head No.", '%1|%2', '', 'A');
        if Line.FindSet() then
            repeat
                R += Line.Name + ',';
            until Line.Next() = 0;
    end;
}

// local object: the rows every test starts from, or the log of the triggers that ran (one per test codeunit).
codeunit 68504 "TP HRM Sheet Log"
{
    SingleInstance = true;

    var
        Text: Text;

    procedure Add(T: Text)
    begin
        Text += T + ';';
    end;

    procedure Take() R: Text
    begin
        R := Text;
        Text := '';
    end;
}

// local object: the rows every test starts from, or the log of the triggers that ran (one per test codeunit).
codeunit 68505 "TP HRM List Log"
{
    SingleInstance = true;

    var
        Text: Text;

    procedure Add(T: Text)
    begin
        Text += T + ';';
    end;

    procedure Take() R: Text
    begin
        R := Text;
        Text := '';
    end;
}

// local object: the rows every test starts from, or the log of the triggers that ran (one per test codeunit).
codeunit 68514 "TP HRM Part Log"
{
    SingleInstance = true;

    var
        Text: Text;

    procedure Add(T: Text)
    begin
        Text += T + ';';
    end;

    procedure Take() R: Text
    begin
        R := Text;
        Text := '';
    end;
}
