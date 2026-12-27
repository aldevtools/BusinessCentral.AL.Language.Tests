// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: none (objects of this file only, and Base Application table "Grounds for Termination")
// Probe (al-runner issue 8238): tables, table extensions, in-memory log and subscribers for TiReadEventKindTests.al.
// BC versions: 27 - 29

// local object: written by the table triggers and table extension triggers
table 74741 "LT TI Trig Trace"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Entry; Guid) { }
    }

    keys
    {
        key(PK; Entry) { Clustered = true; }
    }
}

// local object: a table with OnInsert, OnModify, OnDelete and OnRename triggers that write another table
table 74740 "LT TI Trig Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Description; Text[50]) { }
        field(3; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
        key(ByDescription; Description) { }
    }

    trigger OnInsert()
    var
        Trace: Record "LT TI Trig Trace";
        Log: Codeunit "LT TI Kind Log";
    begin
        Log.Add('Trig.trigger.OnInsert');
        Trace.Init();
        Trace.Entry := CreateGuid();
        Trace.Insert();
    end;

    trigger OnModify()
    var
        Trace: Record "LT TI Trig Trace";
        Log: Codeunit "LT TI Kind Log";
    begin
        Log.Add('Trig.trigger.OnModify');
        Trace.Init();
        Trace.Entry := CreateGuid();
        Trace.Insert();
    end;

    trigger OnDelete()
    var
        Trace: Record "LT TI Trig Trace";
        Log: Codeunit "LT TI Kind Log";
    begin
        Log.Add('Trig.trigger.OnDelete');
        Trace.Init();
        Trace.Entry := CreateGuid();
        Trace.Insert();
    end;

    trigger OnRename()
    var
        Trace: Record "LT TI Trig Trace";
        Log: Codeunit "LT TI Kind Log";
    begin
        Log.Add('Trig.trigger.OnRename');
        Trace.Init();
        Trace.Entry := CreateGuid();
        Trace.Insert();
    end;
}

// local object: the host of a table extension with fields and triggers (same app)
table 74742 "LT TI Ext Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Description; Text[50]) { }
        field(3; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
        key(ByDescription; Description) { }
    }
}

// local object: table extension of the same app with fields, a field trigger and table triggers
tableextension 74743 "LT TI Ext Host Ext" extends "LT TI Ext Host"
{
    fields
    {
        field(74750; "LT TI Ref Rows"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT TI Ext Host" where(Code = field(Code)));
        }
        field(74751; "LT TI Ref Link"; Code[20])
        {
            TableRelation = "LT TI Ext Host".Code;
        }
        modify(Description)
        {
            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TI Kind Log";
            begin
                Log.Add('Ext.trigger.OnAfterValidate');
            end;
        }
    }

    trigger OnBeforeInsert()
    var
        Trace: Record "LT TI Trig Trace";
        Log: Codeunit "LT TI Kind Log";
    begin
        Log.Add('Ext.trigger.OnBeforeInsert');
        Trace.Init();
        Trace.Entry := CreateGuid();
        Trace.Insert();
    end;

    trigger OnAfterInsert()
    var
        Trace: Record "LT TI Trig Trace";
        Log: Codeunit "LT TI Kind Log";
    begin
        Log.Add('Ext.trigger.OnAfterInsert');
        Trace.Init();
        Trace.Entry := CreateGuid();
        Trace.Insert();
    end;

    trigger OnBeforeModify()
    var
        Trace: Record "LT TI Trig Trace";
        Log: Codeunit "LT TI Kind Log";
    begin
        Log.Add('Ext.trigger.OnBeforeModify');
        Trace.Init();
        Trace.Entry := CreateGuid();
        Trace.Insert();
    end;

    trigger OnAfterModify()
    var
        Trace: Record "LT TI Trig Trace";
        Log: Codeunit "LT TI Kind Log";
    begin
        Log.Add('Ext.trigger.OnAfterModify');
        Trace.Init();
        Trace.Entry := CreateGuid();
        Trace.Insert();
    end;

    trigger OnBeforeDelete()
    var
        Trace: Record "LT TI Trig Trace";
        Log: Codeunit "LT TI Kind Log";
    begin
        Log.Add('Ext.trigger.OnBeforeDelete');
        Trace.Init();
        Trace.Entry := CreateGuid();
        Trace.Insert();
    end;

    trigger OnAfterDelete()
    var
        Trace: Record "LT TI Trig Trace";
        Log: Codeunit "LT TI Kind Log";
    begin
        Log.Add('Ext.trigger.OnAfterDelete');
        Trace.Init();
        Trace.Entry := CreateGuid();
        Trace.Insert();
    end;

    trigger OnBeforeRename()
    var
        Trace: Record "LT TI Trig Trace";
        Log: Codeunit "LT TI Kind Log";
    begin
        Log.Add('Ext.trigger.OnBeforeRename');
        Trace.Init();
        Trace.Entry := CreateGuid();
        Trace.Insert();
    end;

    trigger OnAfterRename()
    var
        Trace: Record "LT TI Trig Trace";
        Log: Codeunit "LT TI Kind Log";
    begin
        Log.Add('Ext.trigger.OnAfterRename');
        Trace.Init();
        Trace.Entry := CreateGuid();
        Trace.Insert();
    end;
}

// local object: table extension in another app than its table (a Base Application table)
tableextension 74748 "LT TI Dep Ext" extends "Grounds for Termination"
{
    fields
    {
        field(74750; "LT TI Dep Amount"; Decimal) { DataClassification = SystemMetadata; }
        field(74751; "LT TI Dep Rows"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("Grounds for Termination" where(Code = field(Code)));
        }
        field(74752; "LT TI Dep Link"; Code[10])
        {
            DataClassification = SystemMetadata;
            TableRelation = "Grounds for Termination".Code;
        }
    }

    trigger OnBeforeInsert()
    var
        Trace: Record "LT TI Trig Trace";
        Log: Codeunit "LT TI Kind Log";
    begin
        Log.Add('Dep.trigger.OnBeforeInsert');
        Trace.Init();
        Trace.Entry := CreateGuid();
        Trace.Insert();
    end;

    trigger OnAfterInsert()
    var
        Trace: Record "LT TI Trig Trace";
        Log: Codeunit "LT TI Kind Log";
    begin
        Log.Add('Dep.trigger.OnAfterInsert');
        Trace.Init();
        Trace.Entry := CreateGuid();
        Trace.Insert();
    end;

    trigger OnBeforeModify()
    var
        Trace: Record "LT TI Trig Trace";
        Log: Codeunit "LT TI Kind Log";
    begin
        Log.Add('Dep.trigger.OnBeforeModify');
        Trace.Init();
        Trace.Entry := CreateGuid();
        Trace.Insert();
    end;

    trigger OnAfterModify()
    var
        Trace: Record "LT TI Trig Trace";
        Log: Codeunit "LT TI Kind Log";
    begin
        Log.Add('Dep.trigger.OnAfterModify');
        Trace.Init();
        Trace.Entry := CreateGuid();
        Trace.Insert();
    end;

    trigger OnBeforeDelete()
    var
        Trace: Record "LT TI Trig Trace";
        Log: Codeunit "LT TI Kind Log";
    begin
        Log.Add('Dep.trigger.OnBeforeDelete');
        Trace.Init();
        Trace.Entry := CreateGuid();
        Trace.Insert();
    end;

    trigger OnAfterDelete()
    var
        Trace: Record "LT TI Trig Trace";
        Log: Codeunit "LT TI Kind Log";
    begin
        Log.Add('Dep.trigger.OnAfterDelete');
        Trace.Init();
        Trace.Entry := CreateGuid();
        Trace.Insert();
    end;

    trigger OnBeforeRename()
    var
        Trace: Record "LT TI Trig Trace";
        Log: Codeunit "LT TI Kind Log";
    begin
        Log.Add('Dep.trigger.OnBeforeRename');
        Trace.Init();
        Trace.Entry := CreateGuid();
        Trace.Insert();
    end;

    trigger OnAfterRename()
    var
        Trace: Record "LT TI Trig Trace";
        Log: Codeunit "LT TI Kind Log";
    begin
        Log.Add('Dep.trigger.OnAfterRename');
        Trace.Init();
        Trace.Entry := CreateGuid();
        Trace.Insert();
    end;
}

// local object: the rows the FlowField of "LT TI Flow Row" sums
table 74745 "LT TI Flow Child"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; "Posting Date"; Date) { }
        field(3; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Code, "Posting Date") { Clustered = true; SumIndexFields = Amount; }
    }
}

// local object: a table with a FlowField, a FlowFilter, a Blob and a Media field
table 74744 "LT TI Flow Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Description; Text[50]) { }
        field(3; Amount; Decimal) { }
        field(4; "Date Filter"; Date) { FieldClass = FlowFilter; }
        field(5; Content; Blob) { }
        field(6; Picture; Media) { }
        field(7; "Child Sum"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT TI Flow Child".Amount where(Code = field(Code), "Posting Date" = field("Date Filter")));
        }
        field(8; Link; Code[20]) { TableRelation = "LT TI Flow Child".Code; }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
        key(ByDescription; Description) { }
    }
}

// local object: TableType = Temporary
table 74746 "LT TI Temp Row"
{
    TableType = Temporary;
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Description; Text[50]) { }
        field(3; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
        key(ByDescription; Description) { }
    }
}

// local object: TableType = CRM, served by the '@@test@@' table connection
table 74747 "LT TI Crm Row"
{
    TableType = CRM;
    ExternalName = 'lt_tikind';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; EntityId; Guid)
        {
            ExternalName = 'lt_tikindid';
            ExternalType = 'Uniqueidentifier';
            ExternalAccess = Insert;
        }
        field(2; Name; Text[100])
        {
            ExternalName = 'lt_name';
            ExternalType = 'String';
        }
        field(3; Amount; Decimal)
        {
            ExternalName = 'lt_amount';
            ExternalType = 'Decimal';
        }
    }

    keys
    {
        key(PK; EntityId) { Clustered = true; }
    }
}

// local object: TableType = CDS, served by the '@@test@@' CRM table connection
table 74771 "LT TI Cds Row"
{
    TableType = CDS;
    ExternalName = 'lt_tikindcds';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; EntityId; Guid)
        {
            ExternalName = 'lt_tikindcdsid';
            ExternalType = 'Uniqueidentifier';
        }
        field(2; Name; Text[100])
        {
            ExternalName = 'lt_name';
            ExternalType = 'String';
        }
        field(3; Amount; Decimal)
        {
            ExternalName = 'lt_amount';
            ExternalType = 'Decimal';
        }
    }

    keys
    {
        key(PK; EntityId) { Clustered = true; }
    }
}

// local object: the in-memory log of the subscribers and triggers of the table-kind cells
// singleinstance-shared-on-purpose: written by codeunit 74797 and the triggers, read by test codeunits 74798 and 74762;
// every test there empties it before it asserts
codeunit 74794 "LT TI Kind Log"
{
    SingleInstance = true;

    var
        Names: List of [Text];

    procedure Add(EventName: Text)
    begin
        Names.Add(EventName);
    end;

    // The names added since the last call, then empties the log.
    procedure Take(): Text
    var
        Name: Text;
        Result: Text;
    begin
        foreach Name in Names do begin
            if Result <> '' then
                Result += ',';
            Result += Name;
        end;
        Clear(Names);
        exit('[' + Result + ']');
    end;
}

// local object: subscribers to all ten table events of each table kind
codeunit 74797 "LT TI Kind Event Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT TI Trig Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure TrigBeforeInsert()
    begin
        Add('Trig.OnBeforeInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Trig Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure TrigAfterInsert()
    begin
        Add('Trig.OnAfterInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Trig Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure TrigBeforeModify()
    begin
        Add('Trig.OnBeforeModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Trig Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure TrigAfterModify()
    begin
        Add('Trig.OnAfterModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Trig Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure TrigBeforeDelete()
    begin
        Add('Trig.OnBeforeDelete');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Trig Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure TrigAfterDelete()
    begin
        Add('Trig.OnAfterDelete');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Trig Row", 'OnBeforeRenameEvent', '', false, false)]
    local procedure TrigBeforeRename()
    begin
        Add('Trig.OnBeforeRename');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Trig Row", 'OnAfterRenameEvent', '', false, false)]
    local procedure TrigAfterRename()
    begin
        Add('Trig.OnAfterRename');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Trig Row", 'OnBeforeValidateEvent', 'Description', false, false)]
    local procedure TrigBeforeValidate()
    begin
        Add('Trig.OnBeforeValidate');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Trig Row", 'OnAfterValidateEvent', 'Description', false, false)]
    local procedure TrigAfterValidate()
    begin
        Add('Trig.OnAfterValidate');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Ext Host", 'OnBeforeInsertEvent', '', false, false)]
    local procedure ExtBeforeInsert()
    begin
        Add('Ext.OnBeforeInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Ext Host", 'OnAfterInsertEvent', '', false, false)]
    local procedure ExtAfterInsert()
    begin
        Add('Ext.OnAfterInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Ext Host", 'OnBeforeModifyEvent', '', false, false)]
    local procedure ExtBeforeModify()
    begin
        Add('Ext.OnBeforeModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Ext Host", 'OnAfterModifyEvent', '', false, false)]
    local procedure ExtAfterModify()
    begin
        Add('Ext.OnAfterModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Ext Host", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure ExtBeforeDelete()
    begin
        Add('Ext.OnBeforeDelete');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Ext Host", 'OnAfterDeleteEvent', '', false, false)]
    local procedure ExtAfterDelete()
    begin
        Add('Ext.OnAfterDelete');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Ext Host", 'OnBeforeRenameEvent', '', false, false)]
    local procedure ExtBeforeRename()
    begin
        Add('Ext.OnBeforeRename');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Ext Host", 'OnAfterRenameEvent', '', false, false)]
    local procedure ExtAfterRename()
    begin
        Add('Ext.OnAfterRename');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Ext Host", 'OnBeforeValidateEvent', 'Description', false, false)]
    local procedure ExtBeforeValidate()
    begin
        Add('Ext.OnBeforeValidate');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Ext Host", 'OnAfterValidateEvent', 'Description', false, false)]
    local procedure ExtAfterValidate()
    begin
        Add('Ext.OnAfterValidate');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Grounds for Termination", 'OnBeforeInsertEvent', '', false, false)]
    local procedure DepBeforeInsert()
    begin
        Add('Dep.OnBeforeInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Grounds for Termination", 'OnAfterInsertEvent', '', false, false)]
    local procedure DepAfterInsert()
    begin
        Add('Dep.OnAfterInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Grounds for Termination", 'OnBeforeModifyEvent', '', false, false)]
    local procedure DepBeforeModify()
    begin
        Add('Dep.OnBeforeModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Grounds for Termination", 'OnAfterModifyEvent', '', false, false)]
    local procedure DepAfterModify()
    begin
        Add('Dep.OnAfterModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Grounds for Termination", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure DepBeforeDelete()
    begin
        Add('Dep.OnBeforeDelete');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Grounds for Termination", 'OnAfterDeleteEvent', '', false, false)]
    local procedure DepAfterDelete()
    begin
        Add('Dep.OnAfterDelete');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Grounds for Termination", 'OnBeforeRenameEvent', '', false, false)]
    local procedure DepBeforeRename()
    begin
        Add('Dep.OnBeforeRename');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Grounds for Termination", 'OnAfterRenameEvent', '', false, false)]
    local procedure DepAfterRename()
    begin
        Add('Dep.OnAfterRename');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Grounds for Termination", 'OnBeforeValidateEvent', 'Description', false, false)]
    local procedure DepBeforeValidate()
    begin
        Add('Dep.OnBeforeValidate');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Grounds for Termination", 'OnAfterValidateEvent', 'Description', false, false)]
    local procedure DepAfterValidate()
    begin
        Add('Dep.OnAfterValidate');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Flow Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure FlowBeforeInsert()
    begin
        Add('Flow.OnBeforeInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Flow Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure FlowAfterInsert()
    begin
        Add('Flow.OnAfterInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Flow Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure FlowBeforeModify()
    begin
        Add('Flow.OnBeforeModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Flow Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure FlowAfterModify()
    begin
        Add('Flow.OnAfterModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Flow Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure FlowBeforeDelete()
    begin
        Add('Flow.OnBeforeDelete');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Flow Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure FlowAfterDelete()
    begin
        Add('Flow.OnAfterDelete');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Flow Row", 'OnBeforeRenameEvent', '', false, false)]
    local procedure FlowBeforeRename()
    begin
        Add('Flow.OnBeforeRename');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Flow Row", 'OnAfterRenameEvent', '', false, false)]
    local procedure FlowAfterRename()
    begin
        Add('Flow.OnAfterRename');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Flow Row", 'OnBeforeValidateEvent', 'Description', false, false)]
    local procedure FlowBeforeValidate()
    begin
        Add('Flow.OnBeforeValidate');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Flow Row", 'OnAfterValidateEvent', 'Description', false, false)]
    local procedure FlowAfterValidate()
    begin
        Add('Flow.OnAfterValidate');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Temp Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure TempTypeBeforeInsert()
    begin
        Add('TempType.OnBeforeInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Temp Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure TempTypeAfterInsert()
    begin
        Add('TempType.OnAfterInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Temp Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure TempTypeBeforeModify()
    begin
        Add('TempType.OnBeforeModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Temp Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure TempTypeAfterModify()
    begin
        Add('TempType.OnAfterModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Temp Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure TempTypeBeforeDelete()
    begin
        Add('TempType.OnBeforeDelete');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Temp Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure TempTypeAfterDelete()
    begin
        Add('TempType.OnAfterDelete');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Temp Row", 'OnBeforeRenameEvent', '', false, false)]
    local procedure TempTypeBeforeRename()
    begin
        Add('TempType.OnBeforeRename');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Temp Row", 'OnAfterRenameEvent', '', false, false)]
    local procedure TempTypeAfterRename()
    begin
        Add('TempType.OnAfterRename');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Temp Row", 'OnBeforeValidateEvent', 'Description', false, false)]
    local procedure TempTypeBeforeValidate()
    begin
        Add('TempType.OnBeforeValidate');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Temp Row", 'OnAfterValidateEvent', 'Description', false, false)]
    local procedure TempTypeAfterValidate()
    begin
        Add('TempType.OnAfterValidate');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Crm Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure CrmBeforeInsert()
    begin
        Add('Crm.OnBeforeInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Crm Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure CrmAfterInsert()
    begin
        Add('Crm.OnAfterInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Crm Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure CrmBeforeModify()
    begin
        Add('Crm.OnBeforeModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Crm Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure CrmAfterModify()
    begin
        Add('Crm.OnAfterModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Crm Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure CrmBeforeDelete()
    begin
        Add('Crm.OnBeforeDelete');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Crm Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure CrmAfterDelete()
    begin
        Add('Crm.OnAfterDelete');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Crm Row", 'OnBeforeRenameEvent', '', false, false)]
    local procedure CrmBeforeRename()
    begin
        Add('Crm.OnBeforeRename');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Crm Row", 'OnAfterRenameEvent', '', false, false)]
    local procedure CrmAfterRename()
    begin
        Add('Crm.OnAfterRename');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Crm Row", 'OnBeforeValidateEvent', 'Name', false, false)]
    local procedure CrmBeforeValidate()
    begin
        Add('Crm.OnBeforeValidate');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Crm Row", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure CrmAfterValidate()
    begin
        Add('Crm.OnAfterValidate');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Cds Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure CdsBeforeInsert()
    begin
        Add('Cds.OnBeforeInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Cds Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure CdsAfterInsert()
    begin
        Add('Cds.OnAfterInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Cds Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure CdsBeforeModify()
    begin
        Add('Cds.OnBeforeModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Cds Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure CdsAfterModify()
    begin
        Add('Cds.OnAfterModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Cds Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure CdsBeforeDelete()
    begin
        Add('Cds.OnBeforeDelete');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Cds Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure CdsAfterDelete()
    begin
        Add('Cds.OnAfterDelete');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Cds Row", 'OnBeforeRenameEvent', '', false, false)]
    local procedure CdsBeforeRename()
    begin
        Add('Cds.OnBeforeRename');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Cds Row", 'OnAfterRenameEvent', '', false, false)]
    local procedure CdsAfterRename()
    begin
        Add('Cds.OnAfterRename');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Cds Row", 'OnBeforeValidateEvent', 'Name', false, false)]
    local procedure CdsBeforeValidate()
    begin
        Add('Cds.OnBeforeValidate');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TI Cds Row", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure CdsAfterValidate()
    begin
        Add('Cds.OnAfterValidate');
    end;

    [EventSubscriber(ObjectType::Table, Database::User, 'OnBeforeInsertEvent', '', false, false)]
    local procedure UserBeforeInsert()
    begin
        Add('User.OnBeforeInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::User, 'OnAfterInsertEvent', '', false, false)]
    local procedure UserAfterInsert()
    begin
        Add('User.OnAfterInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::User, 'OnBeforeModifyEvent', '', false, false)]
    local procedure UserBeforeModify()
    begin
        Add('User.OnBeforeModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::User, 'OnAfterModifyEvent', '', false, false)]
    local procedure UserAfterModify()
    begin
        Add('User.OnAfterModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::User, 'OnBeforeDeleteEvent', '', false, false)]
    local procedure UserBeforeDelete()
    begin
        Add('User.OnBeforeDelete');
    end;

    [EventSubscriber(ObjectType::Table, Database::User, 'OnAfterDeleteEvent', '', false, false)]
    local procedure UserAfterDelete()
    begin
        Add('User.OnAfterDelete');
    end;

    [EventSubscriber(ObjectType::Table, Database::User, 'OnBeforeRenameEvent', '', false, false)]
    local procedure UserBeforeRename()
    begin
        Add('User.OnBeforeRename');
    end;

    [EventSubscriber(ObjectType::Table, Database::User, 'OnAfterRenameEvent', '', false, false)]
    local procedure UserAfterRename()
    begin
        Add('User.OnAfterRename');
    end;

    [EventSubscriber(ObjectType::Table, Database::User, 'OnBeforeValidateEvent', 'Full Name', false, false)]
    local procedure UserBeforeValidate()
    begin
        Add('User.OnBeforeValidate');
    end;

    [EventSubscriber(ObjectType::Table, Database::User, 'OnAfterValidateEvent', 'Full Name', false, false)]
    local procedure UserAfterValidate()
    begin
        Add('User.OnAfterValidate');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Active Session", 'OnBeforeInsertEvent', '', false, false)]
    local procedure SessionBeforeInsert()
    begin
        Add('Session.OnBeforeInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Active Session", 'OnAfterInsertEvent', '', false, false)]
    local procedure SessionAfterInsert()
    begin
        Add('Session.OnAfterInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Active Session", 'OnBeforeModifyEvent', '', false, false)]
    local procedure SessionBeforeModify()
    begin
        Add('Session.OnBeforeModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Active Session", 'OnAfterModifyEvent', '', false, false)]
    local procedure SessionAfterModify()
    begin
        Add('Session.OnAfterModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Active Session", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure SessionBeforeDelete()
    begin
        Add('Session.OnBeforeDelete');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Active Session", 'OnAfterDeleteEvent', '', false, false)]
    local procedure SessionAfterDelete()
    begin
        Add('Session.OnAfterDelete');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Active Session", 'OnBeforeRenameEvent', '', false, false)]
    local procedure SessionBeforeRename()
    begin
        Add('Session.OnBeforeRename');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Active Session", 'OnAfterRenameEvent', '', false, false)]
    local procedure SessionAfterRename()
    begin
        Add('Session.OnAfterRename');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Active Session", 'OnBeforeValidateEvent', 'Client Computer Name', false, false)]
    local procedure SessionBeforeValidate()
    begin
        Add('Session.OnBeforeValidate');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Active Session", 'OnAfterValidateEvent', 'Client Computer Name', false, false)]
    local procedure SessionAfterValidate()
    begin
        Add('Session.OnAfterValidate');
    end;

    [EventSubscriber(ObjectType::Table, Database::AllObj, 'OnBeforeInsertEvent', '', false, false)]
    local procedure AllObjBeforeInsert()
    begin
        Add('AllObj.OnBeforeInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::AllObj, 'OnAfterInsertEvent', '', false, false)]
    local procedure AllObjAfterInsert()
    begin
        Add('AllObj.OnAfterInsert');
    end;

    [EventSubscriber(ObjectType::Table, Database::AllObj, 'OnBeforeModifyEvent', '', false, false)]
    local procedure AllObjBeforeModify()
    begin
        Add('AllObj.OnBeforeModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::AllObj, 'OnAfterModifyEvent', '', false, false)]
    local procedure AllObjAfterModify()
    begin
        Add('AllObj.OnAfterModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::AllObj, 'OnBeforeDeleteEvent', '', false, false)]
    local procedure AllObjBeforeDelete()
    begin
        Add('AllObj.OnBeforeDelete');
    end;

    [EventSubscriber(ObjectType::Table, Database::AllObj, 'OnAfterDeleteEvent', '', false, false)]
    local procedure AllObjAfterDelete()
    begin
        Add('AllObj.OnAfterDelete');
    end;

    [EventSubscriber(ObjectType::Table, Database::AllObj, 'OnBeforeRenameEvent', '', false, false)]
    local procedure AllObjBeforeRename()
    begin
        Add('AllObj.OnBeforeRename');
    end;

    [EventSubscriber(ObjectType::Table, Database::AllObj, 'OnAfterRenameEvent', '', false, false)]
    local procedure AllObjAfterRename()
    begin
        Add('AllObj.OnAfterRename');
    end;

    [EventSubscriber(ObjectType::Table, Database::AllObj, 'OnBeforeValidateEvent', 'Object Name', false, false)]
    local procedure AllObjBeforeValidate()
    begin
        Add('AllObj.OnBeforeValidate');
    end;

    [EventSubscriber(ObjectType::Table, Database::AllObj, 'OnAfterValidateEvent', 'Object Name', false, false)]
    local procedure AllObjAfterValidate()
    begin
        Add('AllObj.OnAfterValidate');
    end;

    local procedure Add(EventName: Text)
    var
        Log: Codeunit "LT TI Kind Log";
    begin
        Log.Add(EventName);
    end;
}
