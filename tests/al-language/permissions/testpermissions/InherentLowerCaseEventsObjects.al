// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-inherentpermissions-attribute
// Scope: in-scope
// Fixtures used: none; these are the objects of the LT IX Database Events, LT IX Company Data and LT IX Row By Row codeunits.
// Probe (al-runner issue 8066). The "Global Triggers" subscriber switches database triggers on for "LT IX G On" only.
// BC versions: 27, 28, 29

table 93378 "LT IX G Off"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(10; Value; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 93379 "LT IX G On"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(10; Value; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 93380 "LT IX G Sub"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(10; Value; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 93381 "LT IX G Trg"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(10; Value; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnModify()
    begin
    end;

    trigger OnDelete()
    begin
    end;
}

table 93382 "LT IX DC Per"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(10; Value; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 93383 "LT IX DC All"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; Id; Integer) { }
        field(10; Value; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 93384 "LT IX DC Host Per"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(10; Value; Integer) { }
        field(20; SumPer; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT IX DC Per".Value);
        }
        field(21; SumAll; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT IX DC All".Value);
        }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 93385 "LT IX DC Host All"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; Id; Integer) { }
        field(10; Value; Integer) { }
        field(20; SumPer; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT IX DC Per".Value);
        }
        field(21; SumAll; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT IX DC All".Value);
        }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

permissionset 93378 "LT IX None"
{
    Assignable = true;
    Permissions =
        table "LT IX G Off" = X;
}

permissionset 93379 "LT IX Ind All"
{
    Assignable = true;
    Permissions =
        tabledata "LT IX G Off" = rimd,
        tabledata "LT IX G On" = rimd,
        tabledata "LT IX G Sub" = rimd,
        tabledata "LT IX G Trg" = rimd,
        tabledata "LT IX DC Per" = rimd,
        tabledata "LT IX DC All" = rimd,
        tabledata "LT IX DC Host Per" = rimd,
        tabledata "LT IX DC Host All" = rimd;
}

permissionset 93380 "LT IX Dir R"
{
    Assignable = true;
    Permissions =
        tabledata "LT IX G Off" = R,
        tabledata "LT IX G On" = R,
        tabledata "LT IX G Sub" = R,
        tabledata "LT IX G Trg" = R;
}

permissionset 93381 "LT IX Ind R"
{
    Assignable = true;
    Permissions =
        tabledata "LT IX G Off" = r,
        tabledata "LT IX G On" = r,
        tabledata "LT IX G Sub" = r,
        tabledata "LT IX G Trg" = r;
}

permissionset 93382 "LT IX Dir MD"
{
    Assignable = true;
    Permissions =
        tabledata "LT IX G Off" = MD,
        tabledata "LT IX G On" = MD,
        tabledata "LT IX G Sub" = MD,
        tabledata "LT IX G Trg" = MD;
}

permissionset 93383 "LT IX Ind MD"
{
    Assignable = true;
    Permissions =
        tabledata "LT IX G Off" = md,
        tabledata "LT IX G On" = md,
        tabledata "LT IX G Sub" = md,
        tabledata "LT IX G Trg" = md;
}

permissionset 93384 "LT IX RMD"
{
    Assignable = true;
    Permissions =
        tabledata "LT IX G Off" = RMD,
        tabledata "LT IX G On" = RMD,
        tabledata "LT IX G Sub" = RMD,
        tabledata "LT IX G Trg" = RMD;
}

codeunit 93378 "LT IX G Log"
{
    SingleInstance = true;

    var
        Txt: Text;

    procedure Add(T: Text)
    begin
        Txt += T + ';';
    end;

    procedure Clear_()
    begin
        Txt := '';
    end;

    procedure Get_(): Text
    begin
        exit(Txt);
    end;
}

codeunit 93379 "LT IX G Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId <> Database::"LT IX G On" then
            exit;
        OnDatabaseInsert := true;
        OnDatabaseModify := true;
        OnDatabaseDelete := true;
        OnDatabaseRename := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseInsert', '', false, false)]
    local procedure OnDatabaseInsert(RecRef: RecordRef)
    var
        Log: Codeunit "LT IX G Log";
    begin
        if RecRef.Number = Database::"LT IX G On" then
            Log.Add('dI');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseModify', '', false, false)]
    local procedure OnDatabaseModify(RecRef: RecordRef)
    var
        Log: Codeunit "LT IX G Log";
    begin
        if RecRef.Number = Database::"LT IX G On" then
            Log.Add('dM');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseDelete', '', false, false)]
    local procedure OnDatabaseDelete(RecRef: RecordRef)
    var
        Log: Codeunit "LT IX G Log";
    begin
        if RecRef.Number = Database::"LT IX G On" then
            Log.Add('dD');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseRename', '', false, false)]
    local procedure OnDatabaseRename(RecRef: RecordRef; xRecRef: RecordRef)
    var
        Log: Codeunit "LT IX G Log";
    begin
        if RecRef.Number = Database::"LT IX G On" then
            Log.Add('dR');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT IX G Sub", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BeforeModify(var Rec: Record "LT IX G Sub")
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT IX G Sub", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BeforeDelete(var Rec: Record "LT IX G Sub")
    begin
    end;
}
