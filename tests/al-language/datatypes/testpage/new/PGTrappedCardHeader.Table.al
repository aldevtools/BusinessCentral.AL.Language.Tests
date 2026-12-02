// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-new-method
// Scope: Cloud-compatible
// BC versions: 27.5+
// local object: the definition isolates a filter, relation, key assignment or page callback in the trapped Card edit cases.
table 50867 "PG Trapped Card Header"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Title; Text[30]) { }
        field(3; Note; Text[30]) { }
        field(4; Description; Text[30]) { }
        field(5; "Kind Filter"; Enum "PG Trapped Card Kind") { FieldClass = FlowFilter; }
        field(6; Target; Code[10])
        {
            TableRelation = "PG Trapped Card Target".Code where(Kind = field("Kind Filter"));
        }
        field(7; Choice; Code[10])
        {
            trigger OnValidate()
            begin
                Validate(Target, Choice);
            end;
        }
    }

    keys { key(PK; Id) { Clustered = true; } }

    trigger OnInsert()
    begin
        if Id = 0 then
            Id := 10;
    end;
}
