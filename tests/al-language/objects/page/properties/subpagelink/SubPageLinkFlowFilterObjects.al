// Objects of "XA FFL Tests" (SubPageLinkFlowFilterTests.al): a part linked to its host with field(F), F a FlowFilter.
// Entries of line 1 (Code, D, N, Kind, Amount): D1 01/10/24 1 A 1; D2 02/10/24 2 B 10; blank 03/10/24 0 blank 100;
// blank 0D 0 blank 1000. So the sum with no filter is 1111, and a filter on the blank value of the type gives 1100 (Code,
// Integer, Enum) or 1000 (Date). Every FlowField Amount sums the entries with every FlowFilter of its own table.
// The part shows its FlowField and Rec.GetFilters() of filter group 4 (the SubPageLink group) and of group 0.

enum 70400 "XA FFL Kind"
{
    Extensible = false;

    value(0; " ") { }
    value(1; A) { }
    value(2; B) { }
}

table 70602 "XA FFL Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "Code Filter"; Code[10]) { FieldClass = FlowFilter; }
        field(3; "Date Filter"; Date) { FieldClass = FlowFilter; }
        field(4; "Int Filter"; Integer) { FieldClass = FlowFilter; }
        field(5; "Kind Filter"; Enum "XA FFL Kind") { FieldClass = FlowFilter; }
        field(6; Amount; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("XA FFL Entry".Amount where("Line Id" = field(Id), Code = field("Code Filter"), D = field("Date Filter"), N = field("Int Filter"), Kind = field("Kind Filter")));
        }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 70603 "XA FFL Entry"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Line Id"; Integer) { }
        field(3; Code; Code[20]) { }
        field(4; D; Date) { }
        field(5; N; Integer) { }
        field(6; Kind; Enum "XA FFL Kind") { }
        field(7; Amount; Decimal) { }
    }

    keys { key(PK; "Entry No.") { Clustered = true; } }
}

// The part's "Code Filter" is longer than the host's.
table 70604 "XA FFL Wide"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "Code Filter"; Code[20]) { FieldClass = FlowFilter; }
        field(3; Amount; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("XA FFL Entry".Amount where("Line Id" = field(Id), Code = field("Code Filter")));
        }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

// The part's "Code Filter" is shorter than the host's.
table 70605 "XA FFL Narrow"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "Code Filter"; Code[5]) { FieldClass = FlowFilter; }
        field(3; Amount; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("XA FFL Entry".Amount where("Line Id" = field(Id), Code = field("Code Filter")));
        }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

page 70700 "XA FFL Part"
{
    PageType = CardPart;
    SourceTable = "XA FFL Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            field(AmountCtl; Rec.Amount) { ApplicationArea = All; }
            field(FiltersCtl; Filters) { ApplicationArea = All; }
        }
    }

    var
        Filters: Text;

    trigger OnAfterGetRecord()
    var
        InGroup4: Text;
    begin
        Rec.FilterGroup(4);
        InGroup4 := Rec.GetFilters();
        Rec.FilterGroup(0);
        Filters := 'g4=[' + InGroup4 + '] g0=[' + Rec.GetFilters() + ']';
    end;
}

page 70701 "XA FFL Wide Part"
{
    PageType = CardPart;
    SourceTable = "XA FFL Wide";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            field(AmountCtl; Rec.Amount) { ApplicationArea = All; }
            field(FiltersCtl; Filters) { ApplicationArea = All; }
        }
    }

    var
        Filters: Text;

    trigger OnAfterGetRecord()
    var
        InGroup4: Text;
    begin
        Rec.FilterGroup(4);
        InGroup4 := Rec.GetFilters();
        Rec.FilterGroup(0);
        Filters := 'g4=[' + InGroup4 + '] g0=[' + Rec.GetFilters() + ']';
    end;
}

page 70702 "XA FFL Narrow Part"
{
    PageType = CardPart;
    SourceTable = "XA FFL Narrow";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            field(AmountCtl; Rec.Amount) { ApplicationArea = All; }
            field(FiltersCtl; Filters) { ApplicationArea = All; }
        }
    }

    var
        Filters: Text;

    trigger OnAfterGetRecord()
    var
        InGroup4: Text;
    begin
        Rec.FilterGroup(4);
        InGroup4 := Rec.GetFilters();
        Rec.FilterGroup(0);
        Filters := 'g4=[' + InGroup4 + '] g0=[' + Rec.GetFilters() + ']';
    end;
}

page 70703 "XA FFL List Part"
{
    PageType = ListPart;
    SourceTable = "XA FFL Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(AmountCtl; Rec.Amount) { ApplicationArea = All; }
                field(FiltersCtl; Filters) { ApplicationArea = All; }
            }
        }
    }

    var
        Filters: Text;

    trigger OnAfterGetRecord()
    var
        InGroup4: Text;
    begin
        Rec.FilterGroup(4);
        InGroup4 := Rec.GetFilters();
        Rec.FilterGroup(0);
        Filters := 'g4=[' + InGroup4 + '] g0=[' + Rec.GetFilters() + ']';
    end;
}

page 70704 "XA FFL Card"
{
    PageType = Card;
    SourceTable = "XA FFL Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            field(AmountCtl; Rec.Amount) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(CodePart; "XA FFL Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id), "Code Filter" = field("Code Filter");
            }
            part(DatePart; "XA FFL Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id), "Date Filter" = field("Date Filter");
            }
        }
    }
}

page 70705 "XA FFL Card IntKind"
{
    PageType = Card;
    SourceTable = "XA FFL Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            field(AmountCtl; Rec.Amount) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(IntPart; "XA FFL Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id), "Int Filter" = field("Int Filter");
            }
            part(KindPart; "XA FFL Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id), "Kind Filter" = field("Kind Filter");
            }
        }
    }
}

// The parts link the FlowFilter only, so they show line 1 whatever the host shows.
page 70706 "XA FFL Card Free"
{
    PageType = Card;
    SourceTable = "XA FFL Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            field(AmountCtl; Rec.Amount) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(CodePart; "XA FFL Part")
            {
                ApplicationArea = All;
                SubPageLink = "Code Filter" = field("Code Filter");
            }
            part(DatePart; "XA FFL Part")
            {
                ApplicationArea = All;
                SubPageLink = "Date Filter" = field("Date Filter");
            }
            part(IntPart; "XA FFL Part")
            {
                ApplicationArea = All;
                SubPageLink = "Int Filter" = field("Int Filter");
            }
            part(KindPart; "XA FFL Part")
            {
                ApplicationArea = All;
                SubPageLink = "Kind Filter" = field("Kind Filter");
            }
        }
    }
}

// B takes its link from the part A, and A takes the host's filter.
page 70707 "XA FFL Card Prov"
{
    PageType = Card;
    SourceTable = "XA FFL Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(APart; "XA FFL Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id), "Code Filter" = field("Code Filter");
            }
            part(BPart; "XA FFL Part")
            {
                ApplicationArea = All;
                Provider = APart;
                SubPageLink = Id = field(Id), "Code Filter" = field("Code Filter");
            }
        }
    }
}

// A has a filter of its own (D2), B takes its link from A.
page 70708 "XA FFL Card ProvOwn"
{
    PageType = Card;
    SourceTable = "XA FFL Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(APart; "XA FFL Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id), "Code Filter" = filter('D2');
            }
            part(BPart; "XA FFL Part")
            {
                ApplicationArea = All;
                Provider = APart;
                SubPageLink = Id = field(Id), "Code Filter" = field("Code Filter");
            }
        }
    }
}

// A does not link the FlowFilter, B takes its link from A.
page 70709 "XA FFL Card ProvBare"
{
    PageType = Card;
    SourceTable = "XA FFL Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(APart; "XA FFL Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
            part(BPart; "XA FFL Part")
            {
                ApplicationArea = All;
                Provider = APart;
                SubPageLink = Id = field(Id), "Code Filter" = field("Code Filter");
            }
        }
    }
}

page 70710 "XA FFL Card Length"
{
    PageType = Card;
    SourceTable = "XA FFL Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(WidePart; "XA FFL Wide Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id), "Code Filter" = field("Code Filter");
            }
            part(NarrowPart; "XA FFL Narrow Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id), "Code Filter" = field("Code Filter");
            }
        }
    }
}

// A ListPart in the content area (no Id link: it lists every line) and one in the FactBox area.
page 70711 "XA FFL Card Lists"
{
    PageType = Card;
    SourceTable = "XA FFL Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(ContentList; "XA FFL List Part")
            {
                ApplicationArea = All;
                SubPageLink = "Code Filter" = field("Code Filter");
            }
        }
        area(FactBoxes)
        {
            part(BoxList; "XA FFL List Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id), "Code Filter" = field("Code Filter");
            }
        }
    }
}

// Controls: a part that links only Id, and one that passes the filter with field(filter(F)) (pinned by "LT Y37 LF Tests").
page 70712 "XA FFL Card Control"
{
    PageType = Card;
    SourceTable = "XA FFL Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            field(AmountCtl; Rec.Amount) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(IdPart; "XA FFL Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
            part(TextPart; "XA FFL Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id), "Code Filter" = field(filter("Code Filter"));
            }
        }
    }
}
