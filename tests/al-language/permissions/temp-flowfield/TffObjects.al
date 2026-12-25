// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-property
// Scope: in-scope
// Fixtures used: none (own objects).
// Objects for the probe of al-runner issue 11796: FlowFields of a temporary record under permission sets that give no read on the
// CalcFormula table.
// local object: tables and FlowFields over tables no other set grants, pages with a temporary source and the sets under test.

table 95500 "LT TFF Parent"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; LookupAmount; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT TFF Child".Amount where(ParentId = field(Id)));
        }
        field(3; HasChild; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT TFF Child" where(ParentId = field(Id)));
        }
        field(4; SumAmount; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT TFF Child".Amount where(ParentId = field(Id)));
        }
        field(5; CountChild; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT TFF Child" where(ParentId = field(Id)));
        }
        field(6; AvgAmount; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = average("LT TFF Child".Amount where(ParentId = field(Id)));
        }
        field(7; MinAmount; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = min("LT TFF Child".Amount where(ParentId = field(Id)));
        }
        field(8; MaxAmount; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = max("LT TFF Child".Amount where(ParentId = field(Id)));
        }
        // The condition is itself a FlowField of the CalcFormula table's row, over a third table.
        field(9; SumWithGrand; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT TFF Child".Amount where(ParentId = field(Id), HasGrand = const(true)));
        }
        // A system table as the CalcFormula table.
        field(10; UserCount; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count(User);
        }
        field(11; AvgDecimal; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = average("LT TFF Child".DecAmount where(ParentId = field(Id)));
        }
        // What CalcFields returned inside OnInsert; Insert does not keep the FlowField itself.
        field(12; Seen; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }

    trigger OnInsert()
    begin
        CalcFields(SumAmount);
        Seen := SumAmount;
    end;

    procedure CalcSumHere(): Integer
    begin
        CalcFields(SumAmount);
        exit(SumAmount);
    end;
}

tableextension 95501 "LT TFF Parent Ext" extends "LT TFF Parent"
{
    fields
    {
        field(95501; ExtCount; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT TFF Child" where(ParentId = field(Id)));
        }
    }
}

table 95502 "LT TFF Child"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; ParentId; Integer) { }
        field(3; Amount; Integer) { }
        field(4; HasGrand; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT TFF Grand" where(ChildId = field(Id)));
        }
        field(5; DecAmount; Decimal) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 95503 "LT TFF Grand"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; ChildId; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// A control bound to the FlowField of a temporary source record.
page 95504 "LT TFF Temp Card"
{
    PageType = Card;
    SourceTable = "LT TFF Parent";
    SourceTableTemporary = true;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            field(SumCtl; Rec.SumAmount) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Id := 1;
        Rec.Insert();
    end;
}

// A page that fills a temporary buffer and calls CalcFields itself, then shows a variable.
page 95505 "LT TFF Buffer Card"
{
    PageType = Card;
    SourceTable = "LT TFF Parent";
    SourceTableTemporary = true;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            field(ShownCtl; Shown) { ApplicationArea = All; }
        }
    }

    var
        Shown: Integer;

    trigger OnOpenPage()
    begin
        Rec.Id := 1;
        Rec.Insert();
    end;

    trigger OnAfterGetRecord()
    begin
        Rec.CalcFields(SumAmount);
        Shown := Rec.SumAmount;
    end;
}

// Read on the holder table, nothing on the CalcFormula tables.
permissionset 95500 "LT TFF Parent R"
{
    Assignable = true;
    Permissions = tabledata "LT TFF Parent" = R;
}

// Nothing on the holder table or the CalcFormula tables.
permissionset 95501 "LT TFF Other"
{
    Assignable = true;
    Permissions = tabledata "LT TFF Grand" = I;
}

permissionset 95502 "LT TFF Child R"
{
    Assignable = true;
    Permissions = tabledata "LT TFF Child" = R;
}

// The read on the CalcFormula table is granted by an included set and excluded again.
permissionset 95503 "LT TFF Excluded"
{
    Assignable = true;
    IncludedPermissionSets = "LT TFF Both R";
    ExcludedPermissionSets = "LT TFF Child R";
}

permissionset 95504 "LT TFF Both R"
{
    Assignable = true;
    IncludedPermissionSets = "LT TFF Parent R", "LT TFF Child R";
}

table 95506 "LT TFF Temp Type"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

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
}

// Read on the third table, nothing on the CalcFormula table.
permissionset 95505 "LT TFF Grand R"
{
    Assignable = true;
    Permissions = tabledata "LT TFF Grand" = R;
}

// CalcFields in a page's OnOpenPage and in an action trigger.
page 95507 "LT TFF Open Card"
{
    PageType = Card;
    SourceTable = "LT TFF Parent";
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
            action(Recalc)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.CalcFields(CountChild);
                    Shown := Rec.CountChild;
                end;
            }
        }
    }

    var
        Shown: Integer;

    trigger OnOpenPage()
    begin
        Rec.Id := 1;
        Rec.Insert();
        Rec.CalcFields(SumAmount);
        Shown := Rec.SumAmount;
    end;
}

codeunit 95501 "LT TFF Events"
{
    procedure Raise(var Parent: Record "LT TFF Parent")
    begin
        OnCalculate(Parent);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnCalculate(var Parent: Record "LT TFF Parent")
    begin
    end;
}

codeunit 95502 "LT TFF Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT TFF Events", 'OnCalculate', '', false, false)]
    local procedure CalculateOnCalculate(var Parent: Record "LT TFF Parent")
    begin
        Parent.CalcFields(SumAmount);
    end;
}
