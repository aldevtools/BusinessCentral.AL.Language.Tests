// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-designing-parts
// Scope: in-scope. Fixtures of the two-part host cells: two tables, three ListParts, fifteen host pages.
// Fixtures used: Probe Observer (codeunit 69160); SH Trace (codeunit 53001); own objects 99852 to 99887 (LT PRT *)
// local object: two head and part tables with OnValidate writes, three ListParts and the host pages; each host page is one measured shape.
// Probe: al-runner issue 11049 (hosts with two parts; part of 11038). Rows: heads H1 and H2 (Group Code OLD1, OLD2). Part table A (LT PRT Line):
//   H1/B OLD1, H2/B OLD2 qty 2, H2/D OLD2 qty 3. Part table B (LT PRT Line B): the same keys with TWO1, TWO2, TWO2. Each cell opens the host filtered to H2,
//   optionally shows part 2 by a drilldown (CurrPage.Update(false)), reads parts, sets one host field, reads both parts. Trace: o<n> OnOpenPage, r<n> OnAfterGetRecord,
//   c<n> OnAfterGetCurrRecord of part n; the log is taken after the open (and drilldown), after the reads before the edit, after the SetValue, and after the first read of each part.
// Fields of the host table: "Group Code" writes the rows of table A, "Code B" the rows of table B, "Code AB" both (each in the table field OnValidate).
// Cell name: <host>_<S same table | T two tables>_<V both visible | H part 2 hidden, never shown | S part 2 hidden, then shown by the drilldown>_R<reads before>_W<A|B|AB written table>.
// BC versions: 27, 28, 29 by CI

table 99852 "LT PRT Head"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Group Code"; Code[20])
        {
            trigger OnValidate()
            var
                Line: Record "LT PRT Line";
            begin
                Line.SetRange("Head No.", "No.");
                Line.ModifyAll("Group Code", "Group Code");
            end;
        }
        field(3; "Code B"; Code[20])
        {
            trigger OnValidate()
            var
                Line: Record "LT PRT Line B";
            begin
                Line.SetRange("Head No.", "No.");
                Line.ModifyAll("Group Code", "Code B");
            end;
        }
        field(4; "Code AB"; Code[20])
        {
            trigger OnValidate()
            var
                Line: Record "LT PRT Line";
                LineB: Record "LT PRT Line B";
            begin
                Line.SetRange("Head No.", "No.");
                Line.ModifyAll("Group Code", "Code AB");
                LineB.SetRange("Head No.", "No.");
                LineB.ModifyAll("Group Code", "Code AB");
            end;
        }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}


table 99853 "LT PRT Line"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Head No."; Code[20]) { }
        field(2; Book; Code[10]) { }
        field(3; "Group Code"; Code[20]) { }
        field(4; Qty; Integer) { }
    }
    keys { key(PK; "Head No.", Book) { Clustered = true; } }
}


table 99854 "LT PRT Line B"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Head No."; Code[20]) { }
        field(2; Book; Code[10]) { }
        field(3; "Group Code"; Code[20]) { }
        field(4; Qty; Integer) { }
    }
    keys { key(PK; "Head No.", Book) { Clustered = true; } }
}


page 99855 "LT PRT Lines 1"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRT Line";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Book; Rec.Book) { }
                field("Group Code"; Rec."Group Code") { }
                field(Qty; Rec.Qty) { }
            }
        }
    }
    trigger OnOpenPage()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('o1');
    end;
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('r1 ' + Rec.Book);
    end;
    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('c1 ' + Rec.Book);
    end;
}


page 99856 "LT PRT Lines 2"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRT Line";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Book; Rec.Book) { }
                field("Group Code"; Rec."Group Code") { }
                field(Qty; Rec.Qty) { }
            }
        }
    }
    trigger OnOpenPage()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('o2');
    end;
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('r2 ' + Rec.Book);
    end;
    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('c2 ' + Rec.Book);
    end;
}


page 99857 "LT PRT Lines 2B"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRT Line B";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Book; Rec.Book) { }
                field("Group Code"; Rec."Group Code") { }
                field(Qty; Rec.Qty) { }
            }
        }
    }
    trigger OnOpenPage()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('o2');
    end;
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('r2 ' + Rec.Book);
    end;
    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('c2 ' + Rec.Book);
    end;
}


page 99858 "LT PRT Card S V"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRT Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Group Code"; Rec."Group Code") { }
                field("Code B"; Rec."Code B") { }
                field("Code AB"; Rec."Code AB") { }
                field(ShowBooks; ShowBooksTxt)
                {
                    Editable = false;
                    trigger OnDrillDown()
                    begin
                        Multi := true;
                        CurrPage.Update(false);
                    end;
                }
            }
            part(P1; "LT PRT Lines 1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRT Lines 2")
            {
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
    var
        Multi: Boolean;
        ShowBooksTxt: Label 'More books';
}


page 99859 "LT PRT Card S H"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRT Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Group Code"; Rec."Group Code") { }
                field("Code B"; Rec."Code B") { }
                field("Code AB"; Rec."Code AB") { }
                field(ShowBooks; ShowBooksTxt)
                {
                    Editable = false;
                    trigger OnDrillDown()
                    begin
                        Multi := true;
                        CurrPage.Update(false);
                    end;
                }
            }
            part(P1; "LT PRT Lines 1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRT Lines 2")
            {
                SubPageLink = "Head No." = field("No.");
                Visible = Multi;
            }
        }
    }
    var
        Multi: Boolean;
        ShowBooksTxt: Label 'More books';
}


page 99860 "LT PRT Card T V"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRT Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Group Code"; Rec."Group Code") { }
                field("Code B"; Rec."Code B") { }
                field("Code AB"; Rec."Code AB") { }
                field(ShowBooks; ShowBooksTxt)
                {
                    Editable = false;
                    trigger OnDrillDown()
                    begin
                        Multi := true;
                        CurrPage.Update(false);
                    end;
                }
            }
            part(P1; "LT PRT Lines 1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRT Lines 2B")
            {
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
    var
        Multi: Boolean;
        ShowBooksTxt: Label 'More books';
}


page 99861 "LT PRT Card T H"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRT Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Group Code"; Rec."Group Code") { }
                field("Code B"; Rec."Code B") { }
                field("Code AB"; Rec."Code AB") { }
                field(ShowBooks; ShowBooksTxt)
                {
                    Editable = false;
                    trigger OnDrillDown()
                    begin
                        Multi := true;
                        CurrPage.Update(false);
                    end;
                }
            }
            part(P1; "LT PRT Lines 1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRT Lines 2B")
            {
                SubPageLink = "Head No." = field("No.");
                Visible = Multi;
            }
        }
    }
    var
        Multi: Boolean;
        ShowBooksTxt: Label 'More books';
}


page 99862 "LT PRT Doc S V"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRT Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Group Code"; Rec."Group Code") { }
                field("Code B"; Rec."Code B") { }
                field("Code AB"; Rec."Code AB") { }
                field(ShowBooks; ShowBooksTxt)
                {
                    Editable = false;
                    trigger OnDrillDown()
                    begin
                        Multi := true;
                        CurrPage.Update(false);
                    end;
                }
            }
            part(P1; "LT PRT Lines 1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRT Lines 2")
            {
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
    var
        Multi: Boolean;
        ShowBooksTxt: Label 'More books';
}


page 99863 "LT PRT Doc S H"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRT Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Group Code"; Rec."Group Code") { }
                field("Code B"; Rec."Code B") { }
                field("Code AB"; Rec."Code AB") { }
                field(ShowBooks; ShowBooksTxt)
                {
                    Editable = false;
                    trigger OnDrillDown()
                    begin
                        Multi := true;
                        CurrPage.Update(false);
                    end;
                }
            }
            part(P1; "LT PRT Lines 1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRT Lines 2")
            {
                SubPageLink = "Head No." = field("No.");
                Visible = Multi;
            }
        }
    }
    var
        Multi: Boolean;
        ShowBooksTxt: Label 'More books';
}


page 99864 "LT PRT Doc T V"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRT Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Group Code"; Rec."Group Code") { }
                field("Code B"; Rec."Code B") { }
                field("Code AB"; Rec."Code AB") { }
                field(ShowBooks; ShowBooksTxt)
                {
                    Editable = false;
                    trigger OnDrillDown()
                    begin
                        Multi := true;
                        CurrPage.Update(false);
                    end;
                }
            }
            part(P1; "LT PRT Lines 1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRT Lines 2B")
            {
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
    var
        Multi: Boolean;
        ShowBooksTxt: Label 'More books';
}


page 99865 "LT PRT Doc T H"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRT Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Group Code"; Rec."Group Code") { }
                field("Code B"; Rec."Code B") { }
                field("Code AB"; Rec."Code AB") { }
                field(ShowBooks; ShowBooksTxt)
                {
                    Editable = false;
                    trigger OnDrillDown()
                    begin
                        Multi := true;
                        CurrPage.Update(false);
                    end;
                }
            }
            part(P1; "LT PRT Lines 1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRT Lines 2B")
            {
                SubPageLink = "Head No." = field("No.");
                Visible = Multi;
            }
        }
    }
    var
        Multi: Boolean;
        ShowBooksTxt: Label 'More books';
}


page 99866 "LT PRT LP S V"
{
    PageType = ListPlus;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRT Head";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { }
                field("Group Code"; Rec."Group Code") { }
                field("Code B"; Rec."Code B") { }
                field("Code AB"; Rec."Code AB") { }
            }
            part(P1; "LT PRT Lines 1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRT Lines 2")
            {
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
    var
        Multi: Boolean;
        ShowBooksTxt: Label 'More books';
}


page 99867 "LT PRT LP T V"
{
    PageType = ListPlus;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRT Head";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { }
                field("Group Code"; Rec."Group Code") { }
                field("Code B"; Rec."Code B") { }
                field("Code AB"; Rec."Code AB") { }
            }
            part(P1; "LT PRT Lines 1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRT Lines 2B")
            {
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
    var
        Multi: Boolean;
        ShowBooksTxt: Label 'More books';
}


page 99868 "LT PRT WS S V"
{
    PageType = Worksheet;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRT Head";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { }
                field("Group Code"; Rec."Group Code") { }
                field("Code B"; Rec."Code B") { }
                field("Code AB"; Rec."Code AB") { }
            }
            part(P1; "LT PRT Lines 1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRT Lines 2")
            {
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
    var
        Multi: Boolean;
        ShowBooksTxt: Label 'More books';
}


page 99869 "LT PRT WS T V"
{
    PageType = Worksheet;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRT Head";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { }
                field("Group Code"; Rec."Group Code") { }
                field("Code B"; Rec."Code B") { }
                field("Code AB"; Rec."Code AB") { }
            }
            part(P1; "LT PRT Lines 1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRT Lines 2B")
            {
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
    var
        Multi: Boolean;
        ShowBooksTxt: Label 'More books';
}


page 99870 "LT PRT Card Plain"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRT Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Group Code"; Rec."Group Code") { }
            }
            part(P1; "LT PRT Lines 1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRT Lines 2")
            {
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
    var
        Multi: Boolean;
        ShowBooksTxt: Label 'More books';
}


page 99871 "LT PRT Doc Plain"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRT Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Group Code"; Rec."Group Code") { }
            }
            part(P1; "LT PRT Lines 1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRT Lines 2")
            {
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
    var
        Multi: Boolean;
        ShowBooksTxt: Label 'More books';
}


page 99872 "LT PRT Doc Same"
{
    PageType = Document;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRT Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Group Code"; Rec."Group Code") { }
            }
            part(P1; "LT PRT Lines 1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(P2; "LT PRT Lines 1")
            {
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
    var
        Multi: Boolean;
        ShowBooksTxt: Label 'More books';
}


page 99873 "LT PRT Reporter Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRT Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Group Code"; Rec."Group Code") { }
                field("Code B"; Rec."Code B") { }
                field("Code AB"; Rec."Code AB") { }
                field(ShowBooks; ShowBooksTxt)
                {
                    Editable = false;
                    trigger OnDrillDown()
                    begin
                        Multi := true;
                        CurrPage.Update(false);
                    end;
                }
            }
            part(Always; "LT PRT Lines 1")
            {
                SubPageLink = "Head No." = field("No.");
            }
            part(Shown; "LT PRT Lines 1")
            {
                SubPageLink = "Head No." = field("No.");
                Visible = Multi;
            }
        }
    }
    var
        Multi: Boolean;
        ShowBooksTxt: Label 'More books';
}

