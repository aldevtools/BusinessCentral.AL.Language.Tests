// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-property
// Scope: in-scope
// Fixtures used: "LT Y19 Row" (91900, record/Y19PermObjects.al), the Integer-key table without trigger or subscriber.
// local object: the key, the trigger and the subscriber of a table are what the cells of "LT IX Axes" vary.
// Probe (al-runner issue 8066, pull request 11117): objects of the codeunit "LT IX Axes".
// BC versions: 27, 28, 29

table 93370 "LT IX Code"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Code[10]) { }
        field(10; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 93371 "LT IX Comp"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Part; Code[10]) { }
        field(10; Value; Integer) { }
    }
    keys { key(PK; Id, Part) { Clustered = true; } }
}

table 93372 "LT IX Trig"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(10; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }

    trigger OnInsert()
    begin
    end;

    trigger OnModify()
    begin
    end;

    trigger OnDelete()
    begin
    end;
}

table 93373 "LT IX Sub"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(10; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 93374 "LT IX After"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(10; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 93375 "LT IX Manual"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(10; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 93376 "LT IX Ins Only"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(10; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }

    trigger OnInsert()
    begin
    end;
}

table 93377 "LT IX Parent"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(3; Op; Text[40]) { }
        field(10; Value; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }

    trigger OnDelete()
    var
        Ops: Codeunit "LT IX Ops";
        Res: Text;
    begin
        Res := Ops.Run_(Op);
        Error('ok:%1', Res);
    end;
}

codeunit 93370 "LT IX Subscriber sub"
{
    [EventSubscriber(ObjectType::Table, Database::"LT IX Sub", 'OnBeforeInsertEvent', '', false, false)]
    local procedure HInsert(var Rec: Record "LT IX Sub"; RunTrigger: Boolean)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT IX Sub", 'OnBeforeModifyEvent', '', false, false)]
    local procedure HModify(var Rec: Record "LT IX Sub"; var xRec: Record "LT IX Sub"; RunTrigger: Boolean)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT IX Sub", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure HDelete(var Rec: Record "LT IX Sub"; RunTrigger: Boolean)
    begin
    end;
}

codeunit 93371 "LT IX Subscriber after"
{
    [EventSubscriber(ObjectType::Table, Database::"LT IX After", 'OnAfterModifyEvent', '', false, false)]
    local procedure HModify(var Rec: Record "LT IX After"; var xRec: Record "LT IX After"; RunTrigger: Boolean)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT IX After", 'OnAfterDeleteEvent', '', false, false)]
    local procedure HDelete(var Rec: Record "LT IX After"; RunTrigger: Boolean)
    begin
    end;
}

codeunit 93372 "LT IX Subscriber manual"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"LT IX Manual", 'OnBeforeModifyEvent', '', false, false)]
    local procedure HModify(var Rec: Record "LT IX Manual"; var xRec: Record "LT IX Manual"; RunTrigger: Boolean)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT IX Manual", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure HDelete(var Rec: Record "LT IX Manual"; RunTrigger: Boolean)
    begin
    end;
}

codeunit 93373 "LT IX Ops"
{
    procedure Run_(Call: Text): Text
    begin
        case Call of
            'trigger_int_read_01':
                exit(trigger_int_read_01());
            'trigger_int_calcsums_01':
                exit(trigger_int_calcsums_01());
            'trigger_int_modifyall_01':
                exit(trigger_int_modifyall_01());
            'trigger_int_deleteall_01':
                exit(trigger_int_deleteall_01());
        end;
        Error('unknown call %1', Call);
    end;

    procedure cu_code_read_01() Res: Text
    var
        Row: Record "LT IX Code";
    begin
        Row.SetRange(Value, 99);
        Res := Format(Row.FindSet());
    end;

    procedure cu_code_calcsums_01() Res: Text
    var
        Row: Record "LT IX Code";
    begin
        Row.SetRange(Value, 99);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure cu_code_modifyall_01() Res: Text
    var
        Row: Record "LT IX Code";
    begin
        Row.SetRange(Value, 99);
        Row.ModifyAll(Value, 7, true);
    end;

    procedure cu_code_deleteall_01() Res: Text
    var
        Row: Record "LT IX Code";
    begin
        Row.SetRange(Value, 99);
        Row.DeleteAll(true);
    end;

    procedure cu_comp_read_01() Res: Text
    var
        Row: Record "LT IX Comp";
    begin
        Row.SetRange(Value, 99);
        Res := Format(Row.FindSet());
    end;

    procedure cu_comp_calcsums_01() Res: Text
    var
        Row: Record "LT IX Comp";
    begin
        Row.SetRange(Value, 99);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure cu_comp_modifyall_01() Res: Text
    var
        Row: Record "LT IX Comp";
    begin
        Row.SetRange(Value, 99);
        Row.ModifyAll(Value, 7, true);
    end;

    procedure cu_comp_deleteall_01() Res: Text
    var
        Row: Record "LT IX Comp";
    begin
        Row.SetRange(Value, 99);
        Row.DeleteAll(true);
    end;

    procedure cu_int_calcsums_01() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.SetRange(Value, 99);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure cu_int_modifyall_01() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.SetRange(Value, 99);
        Row.ModifyAll(Value, 7, true);
    end;

    procedure cu_int_deleteall_01() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.SetRange(Value, 99);
        Row.DeleteAll(true);
    end;

    procedure cu_int_read_01() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.SetRange(Value, 99);
        Res := Format(Row.FindSet());
    end;

    procedure trigger_int_read_01() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.SetRange(Value, 99);
        Res := Format(Row.FindSet());
    end;

    procedure trigger_int_calcsums_01() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.SetRange(Value, 99);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure trigger_int_modifyall_01() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.SetRange(Value, 99);
        Row.ModifyAll(Value, 7, true);
    end;

    procedure trigger_int_deleteall_01() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.SetRange(Value, 99);
        Row.DeleteAll(true);
    end;

    procedure cu_after_modifyall_00() Res: Text
    var
        Row: Record "LT IX After";
    begin
        Row.SetRange(Value, 99);
        Row.ModifyAll(Value, 7);
    end;

    procedure cu_after_deleteall_00() Res: Text
    var
        Row: Record "LT IX After";
    begin
        Row.SetRange(Value, 99);
        Row.DeleteAll();
    end;

    procedure cu_after_modifyall_01() Res: Text
    var
        Row: Record "LT IX After";
    begin
        Row.SetRange(Value, 99);
        Row.ModifyAll(Value, 7, true);
    end;

    procedure cu_after_deleteall_01() Res: Text
    var
        Row: Record "LT IX After";
    begin
        Row.SetRange(Value, 99);
        Row.DeleteAll(true);
    end;

    procedure cu_manual_modifyall_00() Res: Text
    var
        Row: Record "LT IX Manual";
    begin
        Row.SetRange(Value, 99);
        Row.ModifyAll(Value, 7);
    end;

    procedure cu_manual_deleteall_00() Res: Text
    var
        Row: Record "LT IX Manual";
    begin
        Row.SetRange(Value, 99);
        Row.DeleteAll();
    end;

    procedure cu_manual_modifyall_01() Res: Text
    var
        Row: Record "LT IX Manual";
    begin
        Row.SetRange(Value, 99);
        Row.ModifyAll(Value, 7, true);
    end;

    procedure cu_manual_deleteall_01() Res: Text
    var
        Row: Record "LT IX Manual";
    begin
        Row.SetRange(Value, 99);
        Row.DeleteAll(true);
    end;

    procedure cu_insonly_modifyall_00() Res: Text
    var
        Row: Record "LT IX Ins Only";
    begin
        Row.SetRange(Value, 99);
        Row.ModifyAll(Value, 7);
    end;

    procedure cu_insonly_deleteall_00() Res: Text
    var
        Row: Record "LT IX Ins Only";
    begin
        Row.SetRange(Value, 99);
        Row.DeleteAll();
    end;

    procedure cu_insonly_modifyall_01() Res: Text
    var
        Row: Record "LT IX Ins Only";
    begin
        Row.SetRange(Value, 99);
        Row.ModifyAll(Value, 7, true);
    end;

    procedure cu_insonly_deleteall_01() Res: Text
    var
        Row: Record "LT IX Ins Only";
    begin
        Row.SetRange(Value, 99);
        Row.DeleteAll(true);
    end;

    procedure cu_sub_modifyall_01() Res: Text
    var
        Row: Record "LT IX Sub";
    begin
        Row.SetRange(Value, 99);
        Row.ModifyAll(Value, 7, true);
    end;

    procedure cu_sub_deleteall_01() Res: Text
    var
        Row: Record "LT IX Sub";
    begin
        Row.SetRange(Value, 99);
        Row.DeleteAll(true);
    end;

    procedure cu_sub_modifyall_00() Res: Text
    var
        Row: Record "LT IX Sub";
    begin
        Row.SetRange(Value, 99);
        Row.ModifyAll(Value, 7);
    end;

    procedure cu_sub_deleteall_00() Res: Text
    var
        Row: Record "LT IX Sub";
    begin
        Row.SetRange(Value, 99);
        Row.DeleteAll();
    end;

    procedure cu_sub_modifyall_11() Res: Text
    var
        Row: Record "LT IX Sub";
    begin
        Row.ModifyAll(Value, 7, true);
    end;

    procedure cu_sub_deleteall_11() Res: Text
    var
        Row: Record "LT IX Sub";
    begin
        Row.DeleteAll(true);
    end;

    procedure cu_sub_modify_01() Res: Text
    var
        Row: Record "LT IX Sub";
    begin
        Row.Id := 99;
        Row.Value := 7;
        Row.Modify(true);
    end;

    procedure cu_sub_delete_01() Res: Text
    var
        Row: Record "LT IX Sub";
    begin
        Row.Id := 99;
        Row.Delete(true);
    end;

    procedure cu_sub_read_01() Res: Text
    var
        Row: Record "LT IX Sub";
    begin
        Row.SetRange(Value, 99);
        Res := Format(Row.FindSet());
    end;

    procedure cu_sub_calcsums_01() Res: Text
    var
        Row: Record "LT IX Sub";
    begin
        Row.SetRange(Value, 99);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure cu_trig_modifyall_01() Res: Text
    var
        Row: Record "LT IX Trig";
    begin
        Row.SetRange(Value, 99);
        Row.ModifyAll(Value, 7, true);
    end;

    procedure cu_trig_deleteall_01() Res: Text
    var
        Row: Record "LT IX Trig";
    begin
        Row.SetRange(Value, 99);
        Row.DeleteAll(true);
    end;

    procedure cu_trig_modifyall_00() Res: Text
    var
        Row: Record "LT IX Trig";
    begin
        Row.SetRange(Value, 99);
        Row.ModifyAll(Value, 7);
    end;

    procedure cu_trig_deleteall_00() Res: Text
    var
        Row: Record "LT IX Trig";
    begin
        Row.SetRange(Value, 99);
        Row.DeleteAll();
    end;

    procedure cu_trig_modifyall_11() Res: Text
    var
        Row: Record "LT IX Trig";
    begin
        Row.ModifyAll(Value, 7, true);
    end;

    procedure cu_trig_deleteall_11() Res: Text
    var
        Row: Record "LT IX Trig";
    begin
        Row.DeleteAll(true);
    end;

    procedure cu_trig_modify_01() Res: Text
    var
        Row: Record "LT IX Trig";
    begin
        Row.Id := 99;
        Row.Value := 7;
        Row.Modify(true);
    end;

    procedure cu_trig_delete_01() Res: Text
    var
        Row: Record "LT IX Trig";
    begin
        Row.Id := 99;
        Row.Delete(true);
    end;

    procedure cu_trig_read_01() Res: Text
    var
        Row: Record "LT IX Trig";
    begin
        Row.SetRange(Value, 99);
        Res := Format(Row.FindSet());
    end;

    procedure cu_trig_calcsums_01() Res: Text
    var
        Row: Record "LT IX Trig";
    begin
        Row.SetRange(Value, 99);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;
}

codeunit 93374 "LT IX Ref"
{
    procedure ref_int_read_01() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        F := R.Field(2);
        F.SetRange(99);
        Res := Format(R.FindSet());
    end;

    procedure ref_int_calcsums_01() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        F := R.Field(2);
        F.SetRange(99);
        F := R.Field(2);
        F.CalcSum();
        Res := Format(F.Value);
    end;

    procedure ref_int_deleteall_01() Res: Text
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.Open(Database::"LT Y19 Row");
        F := R.Field(2);
        F.SetRange(99);
        R.DeleteAll(true);
    end;
}

codeunit 93375 "LT IX Try"
{
    [TryFunction]
    procedure try_int_insert_11()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 5;
        Row.Insert(true);
    end;

    [TryFunction]
    procedure try_int_insertdup_11()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Insert(true);
    end;

    [TryFunction]
    procedure try_int_modify_11()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Value := 7;
        Row.Modify(true);
    end;

    [TryFunction]
    procedure try_int_rename_10()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Get(1);
        Row.Rename(6);
    end;

    [TryFunction]
    procedure try_int_deleteall_11()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.DeleteAll(true);
    end;

    [TryFunction]
    procedure try_int_modifyall_01()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.SetRange(Value, 99);
        Row.ModifyAll(Value, 7, true);
    end;

    [TryFunction]
    procedure try_int_truncate_10()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Truncate();
    end;

    [TryFunction]
    procedure try_int_modify_00()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 99;
        Row.Value := 7;
        Row.Modify();
    end;

    [TryFunction]
    procedure try_int_delete_10()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 1;
        Row.Delete();
    end;

    [TryFunction]
    procedure try_int_delete_00()
    var
        Row: Record "LT Y19 Row";
    begin
        Row.Id := 99;
        Row.Delete();
    end;

    [TryFunction]
    procedure try_trig_modifyall_01()
    var
        Row: Record "LT IX Trig";
    begin
        Row.SetRange(Value, 99);
        Row.ModifyAll(Value, 7, true);
    end;
}

report 93370 "LT IX Report"
{
    ProcessingOnly = true;

    procedure rep_int_read_01() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.SetRange(Value, 99);
        Res := Format(Row.FindSet());
    end;

    procedure rep_int_calcsums_01() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.SetRange(Value, 99);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure rep_int_modifyall_01() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.SetRange(Value, 99);
        Row.ModifyAll(Value, 7, true);
    end;

    procedure rep_int_deleteall_01() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.SetRange(Value, 99);
        Row.DeleteAll(true);
    end;
}

page 93370 "LT IX Page"
{
    procedure page_int_read_01() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.SetRange(Value, 99);
        Res := Format(Row.FindSet());
    end;

    procedure page_int_calcsums_01() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.SetRange(Value, 99);
        Row.CalcSums(Value);
        Res := Format(Row.Value);
    end;

    procedure page_int_modifyall_01() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.SetRange(Value, 99);
        Row.ModifyAll(Value, 7, true);
    end;

    procedure page_int_deleteall_01() Res: Text
    var
        Row: Record "LT Y19 Row";
    begin
        Row.SetRange(Value, 99);
        Row.DeleteAll(true);
    end;
}

permissionset 93370 "LT IX Deny Read"
{
    Assignable = true;
    Permissions = tabledata "LT IX Parent" = RIMD;
}

permissionset 93371 "LT IX Deny Write"
{
    Assignable = true;
    Permissions = tabledata "LT IX Parent" = RIMD,
        tabledata "LT IX Code" = R,
        tabledata "LT IX Comp" = R,
        tabledata "LT IX Trig" = R,
        tabledata "LT IX Sub" = R,
        tabledata "LT IX After" = R,
        tabledata "LT IX Manual" = R,
        tabledata "LT IX Ins Only" = R,
        tabledata "LT Y19 Row" = R;
}
