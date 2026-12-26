// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-next-method
// Scope: in-scope
// Fixtures used: none
//
// Objects of HeldRowMovesReads.al: parts and pages whose reads after a host move, after a move on one row and on a
// filtered view differ (al-runner 11770). Tables and log format: HeldRowMovesObjects.al. Names: CP = a Card with one
// ListPart, DP = a Document, LD = a List, WD = a Worksheet; F = OnFindRecord, FN = F and OnNextRecord, FGC = F and both
// row triggers, GC = the row triggers, All = all of them and OnModifyRecord; bE, bR, bM, bI = the branch in OnFindRecord.

// local object: its page type, its source and the set of its triggers are under test.
page 68544 "TP HRM R PF"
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
        L: Codeunit "TP HRM Read Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68545 "TP HRM R CPF"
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
            part(Lines; "TP HRM R PF")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

// local object: its page type, its source and the set of its triggers are under test.
page 68546 "TP HRM R PFN"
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
        L: Codeunit "TP HRM Read Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68547 "TP HRM R CPFN"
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
            part(Lines; "TP HRM R PFN")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

// local object: its page type, its source and the set of its triggers are under test.
page 68548 "TP HRM R PFGC"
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
        L: Codeunit "TP HRM Read Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68549 "TP HRM R CPFGC"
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
            part(Lines; "TP HRM R PFGC")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

// local object: its page type, its source and the set of its triggers are under test.
page 68550 "TP HRM R PAll"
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
        L: Codeunit "TP HRM Read Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68551 "TP HRM R CPAll"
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
            part(Lines; "TP HRM R PAll")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

// local object: its page type, its source and the set of its triggers are under test.
page 68552 "TP HRM R PGC"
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
        L: Codeunit "TP HRM Read Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68553 "TP HRM R CPGC"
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
            part(Lines; "TP HRM R PGC")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

// local object: its page type, its source and the set of its triggers are under test.
page 68554 "TP HRM R DPFGC"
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
            part(Lines; "TP HRM R PFGC")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

// local object: its page type, its source and the set of its triggers are under test.
page 68555 "TP HRM R LDFGCbE"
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
        if Which = '=' then
            Found := Rec.FindLast()
        else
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
        L: Codeunit "TP HRM Read Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68556 "TP HRM R PFGCbE"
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
        if Which = '=' then
            Found := Rec.FindLast()
        else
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
        L: Codeunit "TP HRM Read Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68557 "TP HRM R CPFGCbE"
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
            part(Lines; "TP HRM R PFGCbE")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

// local object: its page type, its source and the set of its triggers are under test.
page 68558 "TP HRM R LDFGCbR"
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
        if Which = '=><' then
            Found := Rec.FindLast()
        else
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
        L: Codeunit "TP HRM Read Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68559 "TP HRM R PFGCbR"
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
        if Which = '=><' then
            Found := Rec.FindLast()
        else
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
        L: Codeunit "TP HRM Read Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68560 "TP HRM R CPFGCbR"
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
            part(Lines; "TP HRM R PFGCbR")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

// local object: its page type, its source and the set of its triggers are under test.
page 68561 "TP HRM R LDFGCbM"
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
        if Which = '-' then
            Found := Rec.FindLast()
        else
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
        L: Codeunit "TP HRM Read Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68562 "TP HRM R PFGCbM"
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
        if Which = '-' then
            Found := Rec.FindLast()
        else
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
        L: Codeunit "TP HRM Read Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68563 "TP HRM R CPFGCbM"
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
            part(Lines; "TP HRM R PFGCbM")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

// local object: its page type, its source and the set of its triggers are under test.
page 68564 "TP HRM R LDFGCbI"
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
        Found := Rec.FindFirst();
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
        L: Codeunit "TP HRM Read Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68565 "TP HRM R PFGCbI"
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
        Found := Rec.FindFirst();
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
        L: Codeunit "TP HRM Read Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68566 "TP HRM R CPFGCbI"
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
            part(Lines; "TP HRM R PFGCbI")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

// local object: its page type, its source and the set of its triggers are under test.
page 68567 "TP HRM R LDFGC"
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
        L: Codeunit "TP HRM Read Log";
}

// local object: its page type, its source and the set of its triggers are under test.
page 68568 "TP HRM R WDF"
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
        L: Codeunit "TP HRM Read Log";
}

// local object: the log of the triggers that ran; one owner test codeunit (68583).
codeunit 68584 "TP HRM Read Log"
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
