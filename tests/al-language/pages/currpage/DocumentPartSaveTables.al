// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5+
// local object: the committing worker stores a header and writes the linked value its extension FlowField reads.

table 69910 "PAG Doc Action Header"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Description; Text[50]) { }
        field(3; Saves; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }

    trigger OnModify()
    begin
        Saves += 1;
    end;
}

tableextension 69911 "PAG Doc Action Link Ext" extends "PAG Doc Action Header"
{
    fields
    {
        field(4; "Related Code"; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("PAG Doc Action Detail"."Related Code" where(Id = field(Id)));
        }
        field(5; "Detail Label"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("PAG Doc Action Detail".LabelText where(Id = field(Id)));
        }
        field(6; "By Sequence"; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("PAG Doc Action Detail".LabelText where(SequenceNo = field(Id)));
        }
        field(7; "Total Sequence"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("PAG Doc Action Detail".SequenceNo where(Id = field(Id)));
        }
        field(8; "Detail Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("PAG Doc Action Detail" where(Id = field(Id)));
        }
        field(9; "Has Detail"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("PAG Doc Action Detail" where(Id = field(Id)));
        }
        field(10; "Negative Sequence"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = -sum("PAG Doc Action Detail".SequenceNo where(Id = field(Id)));
        }
    }
}

table 69912 "PAG Doc Action Detail"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "Related Code"; Code[20]) { }
        field(3; LabelText; Text[30]) { }
        field(4; SequenceNo; Integer) { }
        field(5; LinkText; Text[50]) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}
