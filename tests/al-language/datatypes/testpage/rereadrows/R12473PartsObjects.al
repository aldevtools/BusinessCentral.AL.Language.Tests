// Fixtures for R12473PartsTests.Codeunit.al: Lists with ListPart parts whose current row is gone at the next View or Edit.
// Parts 1 to 4 show RVQ P Line (another table than the List). Parts U and V show RVQ P Head (the List's own table).
// A List declares its parts in the order shown here; the part number is not the position.
codeunit 87531 "RVQ P Log"
{
    SingleInstance = true;

    var
        Trace: Text;

    procedure Add(Entry: Text)
    begin
        Trace += Entry + ' ';
    end;

    procedure Take() Result: Text
    begin
        Result := Trace.TrimEnd();
        Trace := '';
    end;
}

table 87531 "RVQ P Head"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Txt; Text[30]) { }
        field(3; Grp; Code[10]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

table 87532 "RVQ P Line"
{
    fields
    {
        field(1; "Head No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
    }
    keys
    {
        key(PK; "Head No.", "Line No.") { }
    }
}

page 87531 "RVQ P Line 1"
{
    PageType = ListPart;
    SourceTable = "RVQ P Line";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("Head No."; Rec."Head No.") { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "RVQ P Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('1G' + Rec."Head No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('1C' + Rec."Head No.");
    end;
}

page 87532 "RVQ P Line 2"
{
    PageType = ListPart;
    SourceTable = "RVQ P Line";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("Head No."; Rec."Head No.") { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "RVQ P Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('2G' + Rec."Head No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('2C' + Rec."Head No.");
    end;
}

page 87533 "RVQ P Line 3"
{
    PageType = ListPart;
    SourceTable = "RVQ P Line";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("Head No."; Rec."Head No.") { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "RVQ P Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('3G' + Rec."Head No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('3C' + Rec."Head No.");
    end;
}

page 87534 "RVQ P Line 4"
{
    PageType = ListPart;
    SourceTable = "RVQ P Line";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("Head No."; Rec."Head No.") { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "RVQ P Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('4G' + Rec."Head No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('4C' + Rec."Head No.");
    end;
}

page 87535 "RVQ P Own U"
{
    PageType = ListPart;
    SourceTable = "RVQ P Head";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "RVQ P Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('uG' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('uC' + Rec."No.");
    end;
}

page 87536 "RVQ P Own V"
{
    PageType = ListPart;
    SourceTable = "RVQ P Head";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "RVQ P Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('vG' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('vC' + Rec."No.");
    end;
}

page 87537 "RVQ P List 0"
{
    PageType = List;
    SourceTable = "RVQ P Head";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "RVQ P Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

page 87538 "RVQ P List 1"
{
    PageType = List;
    SourceTable = "RVQ P Head";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(A; "RVQ P Line 1") { ApplicationArea = All; SubPageLink = "Head No." = field("No."); }
        }
    }

    var
        Log: Codeunit "RVQ P Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

page 87539 "RVQ P List 2"
{
    PageType = List;
    SourceTable = "RVQ P Head";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(B; "RVQ P Line 2") { ApplicationArea = All; SubPageLink = "Head No." = field("No."); }
            part(A; "RVQ P Line 1") { ApplicationArea = All; SubPageLink = "Head No." = field("No."); }
        }
    }

    var
        Log: Codeunit "RVQ P Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

page 87540 "RVQ P List 3"
{
    PageType = List;
    SourceTable = "RVQ P Head";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(C; "RVQ P Line 3") { ApplicationArea = All; SubPageLink = "Head No." = field("No."); }
            part(A; "RVQ P Line 1") { ApplicationArea = All; SubPageLink = "Head No." = field("No."); }
            part(B; "RVQ P Line 2") { ApplicationArea = All; SubPageLink = "Head No." = field("No."); }
        }
    }

    var
        Log: Codeunit "RVQ P Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

page 87541 "RVQ P List 4"
{
    PageType = List;
    SourceTable = "RVQ P Head";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(C; "RVQ P Line 3") { ApplicationArea = All; SubPageLink = "Head No." = field("No."); }
            part(A; "RVQ P Line 1") { ApplicationArea = All; SubPageLink = "Head No." = field("No."); }
            part(D; "RVQ P Line 4") { ApplicationArea = All; SubPageLink = "Head No." = field("No."); }
            part(B; "RVQ P Line 2") { ApplicationArea = All; SubPageLink = "Head No." = field("No."); }
        }
    }

    var
        Log: Codeunit "RVQ P Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

page 87542 "RVQ P Own Link No"
{
    PageType = List;
    SourceTable = "RVQ P Head";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(U; "RVQ P Own U") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
        }
    }

    var
        Log: Codeunit "RVQ P Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

page 87543 "RVQ P Own Unlinked"
{
    PageType = List;
    SourceTable = "RVQ P Head";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(U; "RVQ P Own U") { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "RVQ P Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

page 87544 "RVQ P Own Link Grp"
{
    PageType = List;
    SourceTable = "RVQ P Head";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(U; "RVQ P Own U") { ApplicationArea = All; SubPageLink = Grp = field(Grp); }
        }
    }

    var
        Log: Codeunit "RVQ P Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

page 87545 "RVQ P Own Two"
{
    PageType = List;
    SourceTable = "RVQ P Head";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(V; "RVQ P Own V") { ApplicationArea = All; }
            part(U; "RVQ P Own U") { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "RVQ P Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

page 87546 "RVQ P Mix"
{
    PageType = List;
    SourceTable = "RVQ P Head";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(A; "RVQ P Line 1") { ApplicationArea = All; SubPageLink = "Head No." = field("No."); }
            part(U; "RVQ P Own U") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
        }
    }

    var
        Log: Codeunit "RVQ P Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

page 87547 "RVQ P Mix Reversed"
{
    PageType = List;
    SourceTable = "RVQ P Head";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(U; "RVQ P Own U") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
            part(A; "RVQ P Line 1") { ApplicationArea = All; SubPageLink = "Head No." = field("No."); }
        }
    }

    var
        Log: Codeunit "RVQ P Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

page 87548 "RVQ P Unlinked Lines"
{
    PageType = List;
    SourceTable = "RVQ P Head";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(A; "RVQ P Line 1") { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "RVQ P Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}
