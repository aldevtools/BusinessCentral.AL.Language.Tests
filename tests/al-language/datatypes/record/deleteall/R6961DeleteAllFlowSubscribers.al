// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-deleteall-method
// Scope: in-scope
// Fixtures used: SH Trace (codeunit 53001); own tables 68108 and 68109, static subscriber codeunit 68110 (events of the own tables only).
// Objects of the delete-event-subscriber tests at the end of codeunit 95623 "LT R6961 DeleteAll FlowFilter" (al-runner issue 8258).
// local object: delete event subscribers on the deleted table change how DeleteAll runs, so each table needs its own static subscribers.
// BC versions: 27, 28, 29

table 68108 "REC DelAll Sub Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Parent; Integer) { }
        field(3; ParentExists; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("REC DelAll Sub Head" where(Id = field(Parent)));
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnDelete()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('T' + Format(Id));
    end;
}

// local object: a table with an after-delete subscriber and no OnDelete trigger is the form under test.
table 68109 "REC DelAll Sub After"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Parent; Integer) { }
        field(3; Kind; Code[10]) { }
        field(4; ParentExists; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("REC DelAll Sub After" where(Id = field(Parent)));
        }
        field(5; ParentKind; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("REC DelAll Sub After".Kind where(Id = field(Parent)));
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: static delete event subscribers of the two own tables are the thing under test.
codeunit 68110 "REC DelAll Subscribers"
{
    [EventSubscriber(ObjectType::Table, Database::"REC DelAll Sub Head", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDeleteHead(var Rec: Record "REC DelAll Sub Head"; RunTrigger: Boolean)
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('B' + Format(Rec.Id) + Format(RunTrigger, 0, 2));
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC DelAll Sub Head", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteHead(var Rec: Record "REC DelAll Sub Head"; RunTrigger: Boolean)
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('A' + Format(Rec.Id) + Format(RunTrigger, 0, 2));
    end;

    [EventSubscriber(ObjectType::Table, Database::"REC DelAll Sub After", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteAfterOnly(var Rec: Record "REC DelAll Sub After"; RunTrigger: Boolean)
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('A' + Format(Rec.Id) + Format(RunTrigger, 0, 2));
    end;
}
