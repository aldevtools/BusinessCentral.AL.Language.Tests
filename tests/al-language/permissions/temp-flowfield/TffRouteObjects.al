// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-property
// Scope: in-scope
// Fixtures used: TffObjects.al ("LT TFF Child").
// Objects for the probe of al-runner issue 11796: FieldRef.CalcField and filtered reads of a FlowField run by table and page code.
// local object: code in the table and page under test, over a table no set under test grants.

table 69310 "LT TFF Route"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; SumAmount; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT TFF Child".Amount where(ParentId = field(Id)));
        }
    }
    keys { key(PK; Id) { Clustered = true; } }

    procedure FieldRefHere(): Text
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        SumAmount := 99;
        RecRef.GetTable(Rec);
        FldRef := RecRef.Field(FieldNo(SumAmount));
        FldRef.CalcField();
        exit(Format(FldRef.Value));
    end;

    procedure CountHere(): Text
    var
        Found: Integer;
    begin
        SetFilter(SumAmount, '>11');
        Found := Count();
        SetRange(SumAmount);
        exit(Format(Found));
    end;

    procedure FindFirstHere(): Text
    var
        Found: Boolean;
        FoundId: Integer;
    begin
        SetFilter(SumAmount, '>11');
        Found := FindFirst();
        FoundId := Id;
        SetRange(SumAmount);
        exit(Format(Found) + ' ' + Format(FoundId));
    end;
}

// Read on the holder table only, so the stored controls get as far as the FlowField.
permissionset 69310 "LT TFF Route R"
{
    Assignable = true;
    Permissions = tabledata "LT TFF Route" = R;
}

// The same three reads written in page triggers, on a temporary source record.
page 69310 "LT TFF Route Card"
{
    PageType = Card;
    SourceTable = "LT TFF Route";
    SourceTableTemporary = true;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(ShownCtl; Shown) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ByFieldRef)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    RecRef: RecordRef;
                    FldRef: FieldRef;
                begin
                    Rec.SumAmount := 99;
                    RecRef.GetTable(Rec);
                    FldRef := RecRef.Field(Rec.FieldNo(SumAmount));
                    FldRef.CalcField();
                    Shown := Format(FldRef.Value);
                end;
            }
            action(ByCount)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetFilter(SumAmount, '>11');
                    Shown := Format(Rec.Count());
                    Rec.SetRange(SumAmount);
                end;
            }
            action(ByFindFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Found: Boolean;
                begin
                    Rec.SetFilter(SumAmount, '>11');
                    Found := Rec.FindFirst();
                    Shown := Format(Found) + ' ' + Format(Rec.Id);
                    Rec.SetRange(SumAmount);
                end;
            }
        }
    }

    var
        Shown: Text;

    trigger OnOpenPage()
    begin
        // A row with no children first, so a filter that does nothing shows.
        Rec.Id := 0;
        Rec.Insert();
        Rec.Id := 1;
        Rec.Insert();
    end;
}
