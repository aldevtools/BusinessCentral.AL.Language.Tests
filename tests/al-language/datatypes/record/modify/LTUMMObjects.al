// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Objects of "LT UMM Unchanged Modify Tests": own tables, because the cells commit.

table 93280 "LT UMM Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Code[10]) { }
        field(2; N; Integer) { }
        field(3; M; Integer) { }
    }
    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

table 93281 "LT UMM After"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Code[10]) { }
        field(2; N; Integer) { }
    }
    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

// Changes the row through another variable, once, after the Modify that armed it.
codeunit 93282 "LT UMM Subscriber"
{
    SingleInstance = true;

    var
        Armed: Boolean;

    procedure Arm()
    begin
        Armed := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT UMM After", OnAfterModifyEvent, '', false, false)]
    local procedure OnAfterModify()
    var
        A: Record "LT UMM After";
    begin
        if not Armed then
            exit;
        Armed := false;
        A.Get('K');
        A.N += 1;
        A.Modify();
    end;
}
