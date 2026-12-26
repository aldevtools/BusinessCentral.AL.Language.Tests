// Fixtures for SffTests.al (al-runner issues 12173 and 12174).
table 69998 "LT SFF Parent"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; SumAmount; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT SFF Child".Amount where(ParentId = field(Id)));
        }
        field(3; HasChild; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT SFF Child" where(ParentId = field(Id)));
        }
    }
    keys { key(PK; Id) { Clustered = true; } }

    procedure CountHere(): Text
    begin
        SetFilter(SumAmount, '>11');
        exit(Format(Count()));
    end;

    procedure FindSetHere(): Text
    begin
        SetFilter(SumAmount, '>11');
        exit(Format(FindSet()) + ' ' + Format(Id));
    end;
}

table 69999 "LT SFF Child"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; ParentId; Integer) { }
        field(3; Amount; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// Read on the holder only: none on the CalcFormula table.
permissionset 69998 "LT SFF Parent R"
{
    Assignable = true;
    Permissions = tabledata "LT SFF Parent" = R;
}

page 69995 "LT SFF Card"
{
    PageType = Card;
    SourceTable = "LT SFF Parent";

    layout
    {
        area(Content)
        {
            field(ShownCtl; Shown) { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ByCount)
            {
                trigger OnAction()
                var
                    Parent: Record "LT SFF Parent";
                begin
                    Parent.SetFilter(SumAmount, '>11');
                    Shown := Format(Parent.Count());
                end;
            }
            action(ByFindFirst)
            {
                trigger OnAction()
                var
                    Parent: Record "LT SFF Parent";
                begin
                    Parent.SetFilter(SumAmount, '>11');
                    Shown := Format(Parent.FindFirst()) + ' ' + Format(Parent.Id);
                end;
            }
        }
    }

    var
        Shown: Text;
}
