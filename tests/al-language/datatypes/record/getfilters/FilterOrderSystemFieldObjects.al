// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-getfilters-method
// Scope: in-scope
// Fixtures of FilterOrderSystemFieldTests.al.
// local object: the field classes, the field numbers and the place of each field in the declaration are what is under test.

table 87470 "GFS Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "Stored Code"; Code[10]) { }
        field(3; "Day Filter"; Integer) { FieldClass = FlowFilter; }
        field(4; Total; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("GFS Line" where(Id = field(Id), Day = field("Day Filter")));
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

tableextension 87470 "GFS Row Ext" extends "GFS Row"
{
    fields
    {
        field(87470; "Ext Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(87471; "Ext Filter"; Integer) { FieldClass = FlowFilter; }
        field(87472; "Ext Total"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("GFS Line" where(Id = field(Id), Day = field("Ext Filter")));
        }
    }
}

table 87471 "GFS Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Day; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// FlowFields without a CalcFormula, declared before and after the stored field, the FlowFilter and the FlowField with a formula.
table 87472 "GFS Bare"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "Early Bare"; Integer) { FieldClass = FlowField; }
        field(3; "Day Filter"; Integer) { FieldClass = FlowFilter; }
        field(4; "Stored Code"; Code[10]) { }
        field(5; Total; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("GFS Line" where(Id = field(Id), Day = field("Day Filter")));
        }
        field(6; "Late Bare"; Integer) { FieldClass = FlowField; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
